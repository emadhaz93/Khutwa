"""Original, offline, silent visual micro-lessons. No external footage."""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess
from PIL import Image, ImageDraw, ImageFont

root=Path(__file__).resolve().parent
out=root/'assets'/'media'
out.mkdir(parents=True,exist_ok=True)
font=root/'assets'/'fonts'/'NotoSans-Bold.ttf'
reg=root/'assets'/'fonts'/'NotoSans-Regular.ttf'
lessons=[
 [('GUTEN MORGEN!','07:00','Greet someone in the morning.'),('GUTEN TAG!','13:00','Greet someone during the day.'),('GUTEN ABEND!','19:00','Greet someone in the evening.'),('AUF WIEDERSEHEN!','Goodbye','A polite way to say goodbye.')],
 [('24 = 4 + 20','vier + und + zwanzig','Say the units before the tens.'),('vierundzwanzig','24','Four and twenty.'),('53 = 3 + 50','drei + und + fünfzig','Three and fifty.'),('dreiundfünfzig','53','Now try a new number.')]
]
for n,slides in enumerate(lessons,1):
    with TemporaryDirectory() as td:
        for i,(title,mid,sub) in enumerate(slides):
            img=Image.new('RGB',(720,480),(20,31,53))
            d=ImageDraw.Draw(img)
            d.rounded_rectangle((24,24,696,456),radius=24,outline=(100,121,153),width=2)
            d.text((48,48),'KHUTWA METHOD  /  A1',font=ImageFont.truetype(str(font),19),fill=(214,249,105))
            for j in range(4):
                d.rounded_rectangle((48+j*157,91,188+j*157,99),radius=4,fill=(214,249,105) if j<=i else (65,80,102))
            size=46
            while d.textlength(title,font=ImageFont.truetype(str(font),size))>620:size-=1
            d.text((360,174),title,anchor='mm',font=ImageFont.truetype(str(font),size),fill=(247,249,253))
            size=38
            while d.textlength(mid,font=ImageFont.truetype(str(font),size))>570:size-=1
            d.rounded_rectangle((64,221,656,318),radius=18,fill=(214,249,105))
            d.text((360,270),mid,anchor='mm',font=ImageFont.truetype(str(font),size),fill=(20,31,53))
            d.text((360,380),sub,anchor='mm',font=ImageFont.truetype(str(reg),22),fill=(247,249,253))
            img.save(Path(td)/f'{i}.png')
        manifest=Path(td)/'slides.txt'
        manifest.write_text(''.join(f"file '{i}.png'\nduration 4\n" for i in range(4))+"file '3.png'\n")
        subprocess.run(['ffmpeg','-y','-loglevel','error','-f','concat','-safe','0','-i',str(manifest),'-t','16','-r','24','-c:v','libx264','-pix_fmt','yuv420p','-movflags','+faststart',str(out/f'lesson-{n}.mp4')],check=True)
