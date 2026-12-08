"""Import owned, pinned learning assets into the new experience without legacy UI."""
import argparse, hashlib, json, pathlib, re, shutil, zipfile
p=argparse.ArgumentParser()
p.add_argument("source",type=pathlib.Path)
p.add_argument("output",type=pathlib.Path)
a=p.parse_args()
source=a.source; out=a.output
raw=(source/"academy/texts.json").read_bytes()
assert hashlib.sha256(raw).hexdigest()=="40d9f6134ad0435bfb50982c9fcdab685d5f9a5a84e7a8750e71af5753900907"
texts=json.loads(raw)
assert len(texts)==94 and len({t["id"] for t in texts})==94
levels=["A1","A2","B1","B2","C1","C2"]
modules=[]
for t in texts:
    assert t["level"] in levels and t["kind"] in ("lesson","story","article")
    assert t["pairs"] and t["words"] and t["questions"]
    qs=[]
    for q in t["questions"]:
        assert 0<=q["answer"]<len(q["options"]) and len(set(q["options"]))==len(q["options"])
        qs.append(dict(kind="choose",q=q["text"],opts=q["options"],answer=q["options"][q["answer"]],why=q["why"]))
    words=t["words"]
    choices=list(dict.fromkeys(w[1] for w in words))
    if len(choices)>=3:
        qs.append(dict(kind="choose",q="ما معنى "+words[0][0]+"؟",opts=choices[:3],answer=words[0][1],why=words[0][0]+" = "+words[0][1]))
    pairs=t["pairs"]
    if t["kind"]=="lesson" and len(set(w[1] for w in pairs))>=3:
        qs.insert(0,dict(kind="listen",q="استمع واختر المعنى الصحيح",de=pairs[0][0],opts=[pairs[1][1],pairs[0][1],pairs[2][1]],answer=pairs[0][1],why=pairs[0][0]+" = "+pairs[0][1]))
    modules.append(dict(id="academy-"+t["id"],kind=t["kind"],level=t["level"],title=t["title"],subtitle=t["subtitle"],goal={"lesson":"افهم الأمثلة والقاعدة ثم طبّق","story":"اقرأ النص ثم اختبر فهمك","article":"اقرأ المقال ثم اختبر فهمك"}[t["kind"]],grammar=t.get("explain",""),pairs=pairs,words=words,steps=qs))
assert sum(x["kind"]=="lesson" for x in modules)==60
media=out/"media"
media.mkdir(parents=True,exist_ok=True)
art=media/"art"
art.mkdir(exist_ok=True)
for item in sorted((source/"art").glob("*.webp")):
    shutil.copy2(item,art/item.name)
sound=media/"sound"
sound.mkdir(exist_ok=True)
listening=[]
for t in sorted(source.glob("hear-fsi-*.tsv")):
    rows=[r.split("\t") for r in t.read_text().splitlines() if r.strip()]
    title=next(r for r in rows if r[0]=="title")
    clip=next((r[1] for r in rows if r[0]=="audio"),None)
    pairs=[dict(de=r[1],ar=r[2],audio=r[3] if len(r)>3 and r[3] else None) for r in rows if r[0]=="pair"]
    if not clip or not pairs: continue
    files=[clip]+[r["audio"] for r in pairs if r["audio"]]
    for file in files:
        assert re.fullmatch(r"sound/fsi-[0-9-]+\.mp3",file),file
        src=source/file
        assert src.is_file() and src.stat().st_size>1000,file
        shutil.copy2(src,sound/src.name)
    questions=[r[1] for r in rows if r[0]=="text"]
    reveal=next((r[2] for r in rows if r[0]=="reveal" and len(r)>2),"")
    listening.append(dict(id=t.stem,title=title[1],subtitle=title[2],art=title[3],level=title[4],audio=clip,pairs=pairs,prompt=questions[0] if questions else "",reveal=reveal))
assert listening,"No verified audio sessions"
# Include existing attribution alongside the reused audio and artwork.
for name in ("credits.tsv",):
    shutil.copy2(source/name,media/name)
payload={"modules":modules,"listening":listening,"credits":(source/"credits.tsv").read_text(encoding="utf-8")}
(out/"academy-pack.js").write_text("(function(g){const pack="+json.dumps(payload,ensure_ascii=False,separators=(",",":"))+";if(typeof module!=='undefined'&&module.exports)module.exports=pack;else g.KhutwaPack=pack;})(globalThis);\n",encoding="utf-8")
print("PASS:",len(modules),"source-backed modules,",sum(len(m["steps"]) for m in modules),"exercises,",len(listening),"offline audio sessions,",len(list(art.glob("*.webp"))),"illustrations")
