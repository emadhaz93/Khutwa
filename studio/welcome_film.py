"""Original silent brand film: 12 seconds, generated locally, no stock footage."""
import math, os, subprocess
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

W,H,FPS=640,480,24
base=Path(__file__).resolve().parent
out=Path(os.environ.get("KHUTWA_VIDEO_OUT",str(base/"assets"/"welcome.mp4")))
out.parent.mkdir(parents=True,exist_ok=True)
font=Path(os.environ.get("KHUTWA_FONT",str(base/"assets"/"fonts"/"NotoSans-Bold.ttf")))
regular=font.with_name("NotoSans-Regular.ttf")
if not regular.exists(): regular=font
def ft(n,bold=True): return ImageFont.truetype(str(font if bold else regular),n)
navy=(20,31,53); lime=(214,249,105); lilac=(178,170,255); white=(247,249,253); pale=(177,194,216)
def center(d,xy,t,size,color, bold=True):
    d.text(xy,t,font=ft(size,bold),fill=color,anchor="mm")
p=subprocess.Popen(["ffmpeg","-y","-loglevel","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-","-c:v","libx264","-preset","fast","-crf","21","-pix_fmt","yuv420p","-movflags","+faststart",str(out)],stdin=subprocess.PIPE)
for i in range(12*FPS):
    t=i/FPS
    im=Image.new("RGB",(W,H),navy);d=ImageDraw.Draw(im)
    for j in range(7):
        x=int(80+j*91+math.sin(t*.7+j)*22)
        y=int(90+math.cos(t*.9+j)*65)
        d.ellipse((x-45,y-45,x+45,y+45),outline=(39,53,76),width=2)
    d.rounded_rectangle((35,31,605,449),radius=30,outline=(63,78,100),width=2)
    stage=min(int(t/3),3);u=t-stage*3
    lift=int(10*math.sin(u*math.pi/3))
    d.rounded_rectangle((61,55,176,91),radius=17,fill=(41,57,78))
    center(d,(118,73),"KHUTWA",15,white)
    for k in range(4): d.rounded_rectangle((455+k*31,70,478+k*31,76),radius=3,fill=lime if k<=stage else (70,84,103))
    if stage==0:
        for k in range(3):
            x=205+k*75;y=235-k*35-lift
            d.rounded_rectangle((x,y,x+70,y+45),radius=12,fill=lime if k==2 else lilac if k==1 else (104,129,165))
        center(d,(320,325),"Hallo!",55,white)
        center(d,(320,382),"Eine neue Reise.",22,pale,False)
    elif stage==1:
        d.rounded_rectangle((83,145-lift,399,224-lift),radius=23,fill=(52,69,96))
        center(d,(241,185-lift),"Wie geht's?",32,white)
        d.rounded_rectangle((229,246+lift,555,322+lift),radius=23,fill=lime)
        center(d,(392,284+lift),"Sehr gut!",34,navy)
        center(d,(320,382),"Sprich Deutsch.",24,pale,False)
    elif stage==2:
        for k,label in enumerate(["A1","A2","B1","B2","C1","C2"]):
            x=92+(k%3)*156;y=137+(k//3)*95
            d.rounded_rectangle((x,y,x+144,y+82),radius=18,fill=lime if k==int(u*2)%6 else (52,69,96))
            center(d,(x+72,y+41),label,34,navy if k==int(u*2)%6 else white)
        center(d,(320,382),"Dein Tempo. Dein Weg.",22,pale,False)
    else:
        for k in range(3):
            x=234+k*56;y=212-k*29-lift
            d.rounded_rectangle((x,y,x+52,y+38),radius=10,fill=lime if k==2 else lilac if k==1 else (104,129,165))
        center(d,(320,299),"KHUTWA",54,white)
        center(d,(320,365),"Schritt für Schritt.",24,lime,False)
    p.stdin.write(im.tobytes())
p.stdin.close()
if p.wait(): raise SystemExit("ffmpeg failed")
