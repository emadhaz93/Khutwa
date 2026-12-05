"""Import exactly the 60 human recordings from the source's CC0 mini corpus.
No synthesis; never accept a changed license or partially imported data."""
import csv, hashlib, io, json, pathlib, re, shutil, subprocess, sys, tempfile, urllib.request
root=pathlib.Path(sys.argv[1]).resolve()
data=root/'Shared/data'
repo='Thorsten-Voice/TV-24kHz-2025.12-Neutral-FT-Mini'
revision='afacb9d'
base='https://huggingface.co/datasets/'+repo
def get(url,limit):
 req=urllib.request.Request(url,headers={'User-Agent':'Khutwa-CC0-import/7.0'})
 with urllib.request.urlopen(req,timeout=90) as r:
  b=r.read(limit+1)
 if len(b)>limit:raise ValueError('Source too large')
 return b
import pyarrow.parquet as pq
card=get(base+'/resolve/'+revision+'/README.md',100000).decode('utf-8')
assert re.search(r'(?m)^license:\s*cc0-1\.0\s*$',card)
tree=json.loads(get('https://huggingface.co/api/datasets/'+repo+'/tree/'+revision+'/data',1000000))
paths=[x['path'] for x in tree if x.get('type')=='file' and x['path'].endswith('.parquet')]
assert len(paths)==1,paths
raw=get(base+'/resolve/'+revision+'/'+paths[0],25_000_000)
rows=pq.read_table(io.BytesIO(raw)).to_pylist()
assert len(rows)==60
manifest=data/'legal/audio-manifest.csv'
with manifest.open(newline='',encoding='utf-8') as f:
 original=list(csv.DictReader(f));fields=list(original[0])
assert len(original)==39
with tempfile.TemporaryDirectory() as temp:
 t=pathlib.Path(temp); records=[]; index=[]; ids=set()
 for row in rows:
  ident=str(row['id']);text=str(row['text']).strip();audio=row['audio']['bytes']
  assert re.fullmatch(r'[0-9]{2}',ident) and ident not in ids and text and not re.search(r'[\r\n\t]',text)
  ids.add(ident); assert audio and len(audio)<2_000_000
  dest=t/('tv25-'+ident+'.mp3')
  subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-i','pipe:0','-vn','-c:a','libmp3lame','-q:a','3',str(dest)],input=audio,check=True)
  rel='sound/'+dest.name
  records.append(dict(path=rel,sha256=hashlib.sha256(dest.read_bytes()).hexdigest(),license='CC0-1.0',creator='Thorsten-Voice / Thorsten Müller',license_source=base+'/blob/'+revision+'/README.md',origin_from_project='Dataset '+repo+' revision '+revision+' row '+ident+'; original audio SHA256 '+hashlib.sha256(audio).hexdigest()))
  index.append('\t'.join([rel,text,ident,'','','','']))
 assert ids=={f'{i:02d}' for i in range(1,61)}
 assert len(set(x['sha256'] for x in records))==60
 for f in t.glob('*.mp3'):
  dest=data/'sound'/f.name
  assert not dest.exists()
  shutil.copyfile(f,dest)
 with manifest.open('w',encoding='utf-8',newline='') as f:
  w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(original+records)
 (data/'v7-human.tsv').write_text('\n'.join(sorted(index))+'\n',encoding='utf-8')
 (data/'legal/Thorsten-2025-CC0-source.txt').write_text(base+'\nRevision: '+revision+'\nSource parquet SHA256: '+hashlib.sha256(raw).hexdigest()+'\n\n'+card,encoding='utf-8')
 for rel,old,new in [
 ('Tests/audio_licenses.py','assert len(entries)==len(rows)==39','assert len(entries)==len(rows)==99'),
 ('Tests/check.py','len(list(D.rglob("*.mp3")))==39','len(list(D.rglob("*.mp3")))==99'),
 ('Tests/check.py','PASS: 39 human MP3 files','PASS: 99 human MP3 files')]:
  f=root/rel;s=f.read_text();assert old in s;f.write_text(s.replace(old,new,1))
print('PASS: 60 newly recorded CC0 human clips, with original and transcoded SHA256 hashes.')
