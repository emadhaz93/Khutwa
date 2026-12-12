#!/usr/bin/env python3
"""Inventory shipped assets and relevant source files. Strict mode fails closed."""
import argparse, hashlib, json, pathlib, sys

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def classify(name):
    if name.startswith("studio/assets/art/"):
        return "Imported archive artwork; individual provenance unverified"
    if name.startswith("studio/assets/sound/"):
        return "Imported recordings; verify actual recording and license"
    if name.startswith("studio/assets/fonts/"):
        return "Bundled typeface/icon font; verify license and notices"
    if name in ("studio/assets/curriculum.json", "studio/assets/listening.json", "studio/assets/credits.tsv"):
        return "Generated from mixed legacy and project inputs; audit source chain"
    if name.endswith(".mp4"):
        return "Locally generated film; verify script, font and encoding obligations"
    if name.startswith("studio/lib/"):
        return "Application source, possibly embedded art or learning material"
    return "Project input or generated dependency metadata; review required"

def inventory(root, registry, build):
    files=set()
    for folder in ("studio/assets","studio/lib"):
        files.update(p for p in (root/folder).rglob("*") if p.is_file())
    for name in ("studio/academy-extension.json","studio/grammar-course.json",
                 "studio/method-course.json","studio/export.cjs","studio/welcome_film.py",
                 "studio/lesson_films.py","studio/pubspec.yaml","next/import_academy.py",
                 "next/engine.js","next/academy-pack.js"):
        p=root/name
        if p.is_file(): files.add(p)
    entries={}
    for item in registry["entries"]:
        name=item["path"]
        if name in entries: raise ValueError("duplicate register path: "+name)
        entries[name]=item
    required=("source","rights_holder","license","evidence","reviewer","review_date","commercial_scope","attribution")
    records=[]
    def add(name,p):
        h=digest(p)
        item=entries.get(name,{})
        status=item.get("status","unregistered")
        if status=="approved" and (item.get("sha256")!=h or not all(isinstance(item.get(k),str) and item[k].strip() for k in required)):
            status="review_invalid_or_changed"
        if status not in ("approved","pending","rejected","unregistered","review_invalid_or_changed"):
            status="review_invalid_or_changed"
        records.append(dict(path=name,sha256=h,size=p.stat().st_size,status=status,review_note=classify(name)))
    for p in sorted(files):
        add(p.relative_to(root).as_posix(),p)
    lock=build/"pubspec.lock"
    if lock.is_file(): add("resolved/pubspec.lock",lock)
    package_config=build/".dart_tool/package_config.json"
    dependencies=[]
    if package_config.is_file():
        from urllib.parse import urlparse,unquote
        for pkg in json.loads(package_config.read_text())["packages"]:
            uri=pkg["rootUri"]
            parsed=urlparse(uri)
            if parsed.scheme not in ("","file"): continue
            loc=pathlib.Path(unquote(parsed.path)) if parsed.scheme=="file" else (package_config.parent/unquote(uri)).resolve()
            if pkg["name"]=="studio": continue
            notices=[]
            for pattern in ("LICENSE*","COPYING*","NOTICE*"):
                for p in sorted(loc.glob(pattern)):
                    if p.is_file():
                        label="dependency/"+pkg["name"]+"/"+p.name
                        if not any(n["path"]==label for n in notices):
                            add(label,p)
                            notices.append(dict(path=label,sha256=digest(p)))
            dependencies.append(dict(name=pkg["name"],notices=notices))
    blockers=[r["path"]+": "+r["status"] for r in records if r["status"]!="approved"]
    for gate in ("brand_clearance","code_ownership","dependency_and_native_license_review","attribution_packaging","curriculum_and_media_review","social_content_policy","legal_signoff"):
        v=registry.get("manual_gates",{}).get(gate,{})
        if v.get("status")!="approved" or not v.get("reviewer") or not v.get("evidence"):
            blockers.append("manual gate: "+gate)
    for name in ("studio/assets/curriculum.json","studio/assets/listening.json","studio/assets/credits.tsv"):
        if not (root/name).is_file(): blockers.append("missing generated asset: "+name)
    if not lock.is_file() or not package_config.is_file(): blockers.append("resolved dependencies missing")
    blockers.extend("dependency notice missing: "+d["name"] for d in dependencies if not d["notices"])
    return dict(schema_version=1,records=records,dependencies=dependencies,blockers=blockers,commercial_gate_passed=not blockers)

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--root",type=pathlib.Path,default=pathlib.Path("."))
    p.add_argument("--build",type=pathlib.Path,default=pathlib.Path("build/studio"))
    p.add_argument("--output",type=pathlib.Path,required=True)
    p.add_argument("--strict",action="store_true")
    a=p.parse_args()
    registry=json.loads((a.root/"studio/ip_register.json").read_text())
    if registry.get("schema_version")!=1: raise ValueError("unsupported register schema")
    report=inventory(a.root,registry,a.build)
    a.output.parent.mkdir(parents=True,exist_ok=True)
    a.output.write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n")
    print("IP audit:",len(report["records"]),"files/notice records;",len(report["dependencies"]),"dependencies;",len(report["blockers"]),"unresolved gates/items.")
    print("Commercial gate:", "PASS" if report["commercial_gate_passed"] else "BLOCKED")
    return 1 if a.strict and not report["commercial_gate_passed"] else 0

if __name__=="__main__": sys.exit(main())
