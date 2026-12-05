from pathlib import Path
import hashlib, urllib.request, urllib.parse, io, json, sys
from PIL import Image, ImageOps, ImageEnhance
root=Path(sys.argv[1]).resolve(); data=root/'Shared/data'; legal=data/'legal'; font=data/'fonts';font.mkdir(exist_ok=True)
def fetch(url,limit=15_000_000):
 req=urllib.request.Request(url,headers={'User-Agent':'Khutwa educational app resource importer/8.3'})
 with urllib.request.urlopen(req,timeout=45) as r:b=r.read(limit+1)
 assert len(b)<=limit
 return b
records=[]
for family,filename,name in [('cairo','Cairo[slnt,wght].ttf','Cairo'),('inter','Inter[opsz,wght].ttf','Inter')]:
 base='https://raw.githubusercontent.com/google/fonts/main/ofl/'+family+'/'
 license=fetch(base+'OFL.txt')
 assert b'SIL OPEN FONT LICENSE' in license.upper() and b'Version 1.1' in license
 url=base+urllib.parse.quote(filename)
 b=fetch(url);assert b[:4] in (b'\x00\x01\x00\x00',b'OTTO')
 (font/(name+'-Variable.ttf')).write_bytes(b)
 (legal/(name+'-OFL.txt')).write_bytes(license)
 records.append({'path':'fonts/'+name+'-Variable.ttf','source':url,'license':'OFL-1.1','sha256':hashlib.sha256(b).hexdigest()})
name='Berlin_Skyline.jpg';md5=hashlib.md5(name.encode()).hexdigest()
url='https://upload.wikimedia.org/wikipedia/commons/'+md5[0]+'/'+md5[:2]+'/'+name
b=fetch(url);assert hashlib.sha1(b).hexdigest()=='331cb850153a4d4a9c3c5399c42fe0ca69fc74f5'
im=Image.open(io.BytesIO(b)).convert('RGB');assert im.width==2048 and im.height==1536
# Crop towards the actual TV tower; blend the image into the dark teal header.
im=im.crop((590,70,2048,1200))
im=ImageOps.fit(im,(1000,430),centering=(.50,.55));im=ImageEnhance.Color(im).enhance(.86)
im.save(data/'art/brand-berlin.webp','WEBP',quality=88)
records.append({'path':'art/brand-berlin.webp','source':url,'license':'Public domain dedication by Tobi85','source_sha1':hashlib.sha1(b).hexdigest(),'sha256':hashlib.sha256((data/'art/brand-berlin.webp').read_bytes()).hexdigest(),'license_page':'https://commons.wikimedia.org/wiki/File:Berlin_Skyline.jpg','changes':'cropped, resized and color adjusted'})
(legal/'brand-83-sources.json').write_text(json.dumps(records,ensure_ascii=False,indent=2))
print('PASS: Cairo and Inter OFL licenses retained; public-domain Berlin photograph verified.')
