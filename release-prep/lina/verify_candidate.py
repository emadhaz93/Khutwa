"""Fail closed on mismatched identity, SDK, debug signature, or 64-bit ELF alignment."""
import sys
import struct
from zipfile import ZipFile
from xml.etree import ElementTree as ET
from pathlib import Path

bundle, manifest, package_id, version_code = sys.argv[1:]
ns = '{http://schemas.android.com/apk/res/android}'
root = ET.parse(manifest).getroot()
assert root.attrib['package'] == package_id
assert root.attrib[ns+'versionCode'] == version_code
assert root.attrib[ns+'versionName'] == '1.0.0'
sdk = root.find('uses-sdk')
assert sdk is not None
assert int(sdk.attrib[ns+'targetSdkVersion']) >= 36
assert int(sdk.attrib[ns+'minSdkVersion']) >= 24
app = root.find('application')
assert app is not None and app.attrib.get(ns+'debuggable') != 'true'
assert app.attrib.get(ns+'allowBackup') == 'false'
with ZipFile(bundle) as z:
    assert z.testzip() is None
    assert not any(n.startswith('META-INF/') and n.upper().endswith(('.RSA','.DSA','.EC','.SF')) for n in z.namelist()), 'Expected unsigned bundle'
    count = 0
    for name in z.namelist():
        if not (name.endswith('.so') and ('/lib/arm64-v8a/' in name or '/lib/x86_64/' in name)):
            continue
        data = z.read(name)
        assert data[:6] == b'\x7fELF\x02\x01', name
        off = struct.unpack_from('<Q',data,32)[0]
        entsize,num = struct.unpack_from('<HH',data,54)
        loads = 0
        for i in range(num):
            kind,flags,offset,vaddr,paddr,filesz,memsz,align = struct.unpack_from('<IIQQQQQQ',data,off+i*entsize)
            if kind==1:
                loads += 1
                assert align >= 16384 and (vaddr-offset)%16384==0, (name,align)
        assert loads, name
        count+=1
        print('16KB ELF alignment verified:',name)
    assert count > 0, 'No 64-bit native libraries found'
print('Candidate structural checks passed. Runtime and owner signing remain required.')
