from pathlib import Path
from html import escape
import sys,json,hashlib
from weasyprint import HTML
root=Path(sys.argv[1]).resolve();data=root/'Shared/data';folder=data/'studio19'
lessons=json.loads((folder/'lessons.json').read_text())
fonts=data/'fonts'
css=f"""
@font-face {{font-family:Cairo;src:url('{(fonts/'Cairo-Variable.ttf').as_uri()}');font-weight:100 900;}}
@font-face {{font-family:Inter;src:url('{(fonts/'Inter-Variable.ttf').as_uri()}');font-weight:100 900;}}
@page {{size:A4;margin:16mm 17mm 18mm;@bottom-left {{content:"KHUTWA ACADEMY  /  19.0";font-family:Inter;font-size:9pt;color:#59647a;}} @bottom-right {{content:counter(page);font-family:Inter;font-size:9pt;color:#59647a;}}}}
*{{box-sizing:border-box;}} body{{font-family:Cairo,sans-serif;direction:rtl;font-size:10.5pt;line-height:1.65;color:#202941;}}
h1{{font-size:24pt;line-height:1.4;margin:2mm 0 0;color:#283869;}} h2{{font-size:15pt;color:#394e9b;margin:5mm 0 1.5mm;break-after:avoid;}}
p{{margin:1.4mm 0;}} .de{{font-family:Inter,sans-serif;direction:ltr;text-align:left;unicode-bidi:isolate;white-space:pre-wrap;line-height:1.55;}}
.head{{background:#f1efe9;border-top:5pt solid #394e9b;padding:5mm 6mm;margin-bottom:5mm;}} .tag{{color:#394e9b;font-weight:700;}}
.card{{border:0.6pt solid #dedde3;border-radius:3mm;padding:3mm 4mm;margin:2mm 0;break-inside:avoid;}}
.q{{border-bottom:0.6pt solid #ddd;padding:2mm 0;break-inside:avoid;}}
.options{{font-size:10pt;}} .line{{height:8mm;border-bottom:0.5pt solid #a3a6b2;}}
table{{border-collapse:collapse;width:100%;}} th,td{{border-bottom:0.6pt solid #dedde3;padding:2mm;text-align:right;vertical-align:top;}} th{{background:#f1efe9;}} tr{{break-inside:avoid;}}
.muted{{color:#59647a;font-size:9pt;}} .pagebreak{{break-before:page;}}
"""
def p(s,cls=''):return '<p class="'+cls+'">'+escape(s)+'</p>'
def de(s):return p(s,'de')
def h(s):return '<h2>'+escape(s)+'</h2>'
def card(s):return '<div class="card">'+s+'</div>'
def title(l,role):
 return '<div class="head">'+p('KHUTWA  /  ACADEMY','de tag')+p(l['level']+' · '+role,'tag')+'<h1>'+escape(l['title'])+'</h1>'+de(l['de'])+p('45 دقيقة مقترحة · مادة تدريبية أصلية · مراجعة تحريرية أولية','muted')+'</div>'
def student(l):
 parts=[title(l,'ورقة الطالب'),p('الاسم: ____________________________       التاريخ: __________________'),h('أهداف التعلم')]
 parts += [p('• '+x) for x in l['goal']]
 parts += [h('المفردات'),'<table><thead><tr><th>الكلمة</th><th>المعنى</th><th>مثال</th></tr></thead><tbody>']
 for w in l['words']:parts.append('<tr><td class="de">'+escape(w[0])+'</td><td>'+escape(w[1])+'</td><td class="de">'+escape(w[2])+'</td></tr>')
 parts += ['</tbody></table>',h('القواعد')]
 for g in l['grammar']:parts.append(card(p(g[0])+p(g[1])+de(g[2])))
 parts += [h('الحوار'),*[de(d[0]) for d in l['dialog']],h('القراءة'),de(l['reading'][0]),h('الاستماع والتحدث'),p(l['listenTask']),p(l['speak']),h('التمارين')]
 for i,q in enumerate(l['questions'],1):
  parts.append('<div class="q">'+p(str(i)+'. '+q['text'])+''.join(p(chr(65+j)+'. '+o,'options') for j,o in enumerate(q['options']))+'</div>')
 parts += [h('الكتابة'),p(l['write']),'<div class="line"></div>'*9,h('الواجب'),p(l['homework'])]
 return ''.join(parts)
def teacher(l):
 parts=[title(l,'دليل المعلم والحلول'),h('أهداف الحصة'),*[p('• '+x) for x in l['goal']],h('التحضير'),p('جهّز ورقة الطالب. اقرأ نص الاستماع دون عرضه أولًا. اعرض نموذج الكتابة ومفتاح الإجابات بعد محاولات الطلاب.')]
 labels=['5 د · تهيئة','10 د · شرح ونمذجة','8 د · استماع وفهم','12 د · ممارسة تواصلية','10 د · إنتاج وتقييم']
 parts += [h('خطة 45 دقيقة'),*[card(p(t,'tag')+p(s)) for t,s in zip(labels,l['teacher'])]]
 parts += [h('نص الاستماع للمعلم'),de(l['script']),p(l['listenTask']),p('الإجابة: '+l['listenAnswer']),h('التمايز'),p(l['support']),h('مفتاح الأسئلة')]
 for i,q in enumerate(l['questions'],1):
  parts.append(card(p(str(i)+'. '+chr(65+q['answer'])+' — '+q['options'][q['answer']])+p(q['why'])))
 parts += [h('نموذج الكتابة'),de(l['model']),h('تقييم الأداء'),p('لكل مؤشر: 0 = لم يتحقق، 1 = جزئي، 2 = تحقق. تقييم صفي غير معياري.')]
 parts += [p('• '+r) for r in l['rubric']]
 parts += [h('الواجب المنزلي'),p(l['homework'])]
 return ''.join(parts)
out=data/'pdf';report=[];rows=[]
for l in lessons:
 for kind,body,ar in [('student',student,'ورقة الطالب'),('teacher',teacher,'دليل المعلم')]:
  name='khutwa19-'+l['id']+'-'+kind+'.pdf'
  path=out/name
  doc=HTML(string='<!doctype html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><style>'+css+'</style></head><body>'+body(l)+'</body></html>',base_url=str(data)).render()
  assert 1<=len(doc.pages)<=12,(name,len(doc.pages))
  doc.write_pdf(path)
  assert path.read_bytes().startswith(b'%PDF-') and path.stat().st_size>10000
  report.append(dict(file=name,sha256=hashlib.sha256(path.read_bytes()).hexdigest(),pages=len(doc.pages),source='Original Khutwa studio19 lesson '+l['id'],role=kind))
  rows.append('\t'.join(['pdf',name,ar+' · '+l['level']+' · '+l['title'],'','','','']))
(folder/'pdf-manifest.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
assert len(report)==14
p=data/'books.tsv';previous=p.read_bytes();p.write_bytes(previous+(b'' if previous.endswith(b'\n') else b'\n')+('\n'.join(rows)+'\n').encode('utf-8'));assert p.read_bytes().startswith(previous)
p=root/'Tests/check.py';s=p.read_text()
old='assert len(list(D.rglob("*.mp3")))==99 and len(list(D.rglob("*.pdf")))==11'
assert s.count(old)==1
s=s.replace(old,'''assert len(list(D.rglob("*.mp3")))==99
import hashlib
pdf_manifest=json.loads((D/'studio19/pdf-manifest.json').read_text())
expected={'150-Tage.pdf','Berufsdeutsch.pdf','Bildwortschatz.pdf','Deutsch-A1.pdf','Deutsch-A2.pdf','Deutsch-B1.pdf','Deutsch-B2.pdf','Deutsch-C1.pdf','Deutsch-C2.pdf','Grammatikgeschichte.pdf','Satzbuch.pdf'}
assert len(pdf_manifest)==14 and len({v['file'] for v in pdf_manifest})==14
assert {p.name for p in D.rglob("*.pdf")}==expected|{v['file'] for v in pdf_manifest}
for v in pdf_manifest:
    p=D/'pdf'/v['file'];assert p.read_bytes().startswith(b'%PDF-') and hashlib.sha256(p.read_bytes()).hexdigest()==v['sha256']''')
p.write_text(s)
print('PASS: 14 original printable PDF files; pages:',[(r['file'],r['pages']) for r in report])
