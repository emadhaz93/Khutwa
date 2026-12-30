"""Create a short silent offline portrait intro with the existing app mark."""
from pathlib import Path
import base64, io, math, re, subprocess
from PIL import Image, ImageDraw, ImageFont

W,H,FPS,SECONDS=540,960,24,3.5

def render(logo_bytes, fonts, dest):
    logo=Image.open(io.BytesIO(logo_bytes)).convert('RGBA')
    bold=ImageFont.truetype(str(fonts/'NotoSans-Bold.ttf'),46)
    small=ImageFont.truetype(str(fonts/'NotoSans-Regular.ttf'),23)
    arabic=ImageFont.truetype(str(fonts/'NotoSansArabic-Bold.ttf'),27)
    bg=Image.new('RGB',(W,H)); d=ImageDraw.Draw(bg)
    for y in range(H):
        u=y/(H-1); d.line((0,y,W,y),fill=(int(33+10*u),int(26+4*u),int(53+22*u)))
    def ease(x):
        x=max(0,min(1,x)); return 1-(1-x)**3
    def alpha(x): return round(255*ease(x))
    def centered(draw,y,text,font,fill):
        draw.text((W/2,y),text,font=font,fill=fill,anchor='mm')
    cmd=['ffmpeg','-hide_banner','-loglevel','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size',f'{W}x{H}','-framerate',str(FPS),'-i','-','-an','-c:v','libx264','-preset','fast','-crf','23','-pix_fmt','yuv420p','-movflags','+faststart',str(dest)]
    proc=subprocess.Popen(cmd,stdin=subprocess.PIPE)
    try:
        for i in range(round(FPS*SECONDS)):
            t=i/FPS; frame=bg.convert('RGBA'); glow=Image.new('RGBA',(W,H)); draw=ImageDraw.Draw(glow)
            for j in range(4):
                r=112+j*44+6*math.sin(t*2+j); a=round((21-j*3)*ease(t/.5))
                draw.ellipse((W/2-r,300-r,W/2+r,300+r),outline=(179,146,245,a),width=2)
            for j,(x,y) in enumerate([(95,160),(445,200),(100,720),(450,650),(60,480),(480,420)]):
                r=2+1.2*math.sin(t*2+j); draw.ellipse((x-r,y-r,x+r,y+r),fill=(249,212,141,95))
            frame=Image.alpha_composite(frame,glow); scale=ease(t/.65); size=round(156+40*scale)
            mark=logo.resize((size,size),Image.Resampling.LANCZOS)
            mask=Image.new('L',(size,size)); ImageDraw.Draw(mask).rounded_rectangle((0,0,size-1,size-1),radius=round(size*.22),fill=alpha(t/.55)); mark.putalpha(mask)
            frame.alpha_composite(mark,((W-size)//2,round(300-size/2+22*(1-scale))))
            layer=Image.new('RGBA',(W,H)); draw=ImageDraw.Draw(layer)
            centered(draw,485,'Khutwa Lina',bold,(255,255,255,alpha((t-.30)/.6)))
            centered(draw,544,'Learn. Play. Connect.',small,(249,212,141,alpha((t-.65)/.6)))
            centered(draw,637,'أهلًا بك في عالم لينا',arabic,(227,216,248,alpha((t-1.0)/.6)))
            for j in range(5):
                a=alpha((t-1.15-j*.15)/.4); x=222+j*24
                draw.rounded_rectangle((x,738,x+14,742),radius=2,fill=(249,212,141,a))
            frame=Image.alpha_composite(frame,layer)
            proc.stdin.write(frame.convert('RGB').tobytes())
        proc.stdin.close()
        if proc.wait()!=0: raise RuntimeError('Welcome encoding failed')
    except BaseException:
        if proc.poll() is None: proc.kill(); proc.wait()
        raise
    subprocess.run(['ffmpeg','-v','error','-xerror','-i',str(dest),'-f','null','-'],check=True)

def main():
    root=Path(__file__).resolve().parent
    source=(root/'lib/reference_art.dart').read_text(encoding='utf-8')
    match=re.search(r"referenceLogo\s*=\s*'([^']+)'",source)
    if not match: raise ValueError('Original brand mark not found')
    out=root/'assets/video'
    out.mkdir(parents=True,exist_ok=True)
    render(base64.b64decode(match.group(1),validate=True),root/'assets/fonts',out/'welcome.mp4')

if __name__=='__main__':
    main()
