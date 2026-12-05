"""Build a separate, hash-verified CC0 human-audio pack from a fixed original dataset revision."""
from pathlib import Path
import csv, hashlib, json, re, subprocess, sys, tempfile, urllib.request, zipfile
import pyarrow.parquet as pq
root=Path(sys.argv[1]).resolve()
out=Path(sys.argv[2]).resolve()
data=root/'Shared/data'
repo='Thorsten-Voice/TV-44kHz-Full'; rev='ff427ec'; config='TV-2022.10-Neutral'
base='https://huggingface.co/datasets/'+repo
def fetch(url):
 return urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'Khutwa-Academy/8.0'}),timeout=90)
def small(url):
 with fetch(url) as r:return r.read(2_000_000)
card=small(base+'/resolve/'+rev+'/README.md').decode('utf-8')
assert re.search(r'(?mi)^license:\s*cc0-1\.0\s*$',card), 'Expected CC0 metadata'
tree=json.loads(small('https://huggingface.co/api/datasets/'+repo+'/tree/'+rev+'/'+config))
paths=sorted(x['path'] for x in tree if x.get('type')=='file' and x['path'].endswith('.parquet'))
assert paths
target=200
with tempfile.TemporaryDirectory() as tmp:
 d=Path(tmp);rows=[];seen=set();ids=set()
 for path in paths[:2]:
  f=d/'shard.parquet'
  with fetch(base+'/resolve/'+rev+'/'+path) as r,f.open('wb') as w:
   size=0
   while True:
    b=r.read(1024*1024)
    if not b:break
    size+=len(b);assert size<850_000_000;w.write(b)
  print('Downloaded verified-revision parquet shard',path,size,flush=True)
  table=pq.read_table(f,columns=['id','text','audio','subset','style','durationSeconds'],use_threads=False)
  print('Read',table.num_rows,'source rows',flush=True)
  for batch in table.to_batches(max_chunksize=16):
   for row in batch.to_pylist():
    if len(rows)==target:break
    ident=str(row['id']);text=str(row['text']).strip();audio=row['audio']['bytes']
    if row['subset']!=config or row['style']!='neutral' or ident in ids or text.casefold() in seen:continue
    if not 2<=float(row['durationSeconds'])<=12 or not 4<=len(text.split())<=18 or re.search(r'[\t\r\n<>]',text) or not audio:continue
    # Keep neutral, complete sentences; selection is technical, not a human curriculum review.
    if text[-1] not in '.?!' or not text[0].isupper():continue
    name='tv8-'+str(len(rows)+1).zfill(4)+'.mp3';dest=d/name
    subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-i','pipe:0','-vn','-ac','1','-ar','24000','-c:a','libmp3lame','-b:a','48k',str(dest)],input=audio,check=True)
    h=hashlib.sha256(dest.read_bytes()).hexdigest()
    rows.append([name,text,h,ident,hashlib.sha256(audio).hexdigest(),path])
    ids.add(ident);seen.add(text.casefold())
   if len(rows)==target:break
  del table
  f.unlink()
  if len(rows)==target:break
 assert len(rows)==target
 manifest='file\ttext\tsha256\tsource_id\tsource_sha256\tsource_path\n'+'\n'.join('\t'.join(x) for x in rows)+'\n'
 license_text='Thorsten Müller / Thorsten-Voice; CC0 1.0\n'+base+'\nRevision: '+rev+'\nSubset: '+config+'\nTranscoded to mono MP3; original and output SHA-256 in manifest.\nhttps://creativecommons.org/publicdomain/zero/1.0/\n'
 with zipfile.ZipFile(out,'w',compression=zipfile.ZIP_STORED) as z:
  for row in rows:z.write(d/row[0],row[0])
  z.writestr('LICENSE.txt',license_text);z.writestr('manifest.tsv',manifest)
 (data/'academy-pack-index.tsv').write_text('\n'.join('\t'.join(x[:3]+['','','','']) for x in rows)+'\n',encoding='utf-8')
 (data/'academy-pack-hash.tsv').write_text(hashlib.sha256(out.read_bytes()).hexdigest()+'\t\t\t\t\t\t\n',encoding='utf-8')
 (data/'legal/Academy-pack-source.txt').write_text(license_text+'\n'+card,encoding='utf-8')
 print('PASS:',target,'human CC0 clips in optional pack; archive and individual file digests recorded.')
