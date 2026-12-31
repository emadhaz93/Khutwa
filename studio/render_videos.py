"""Create illustrated offline MP4 lessons from the existing, credited audio and art."""
from pathlib import Path
import json
import subprocess
from render_welcome import main as render_welcome
from validate_course_text import validate

ASSETS = Path(__file__).resolve().parent / 'assets'

def run(*args):
    subprocess.run(args, check=True)

def probe(path):
    return json.loads(subprocess.check_output(['ffprobe', '-v', 'error',
        '-show_streams', '-show_format', '-of', 'json', str(path)]))

def main():
    sessions = json.loads((ASSETS / 'listening.json').read_text(encoding='utf-8'))
    out = ASSETS / 'video'
    out.mkdir(exist_ok=True)
    manifest = []
    for i, s in enumerate(sessions):
        source = ASSETS / s['audio']
        art = ASSETS / s['art']
        if not source.is_file() or not art.is_file():
            raise ValueError(f'Missing source for {s["title"]}')
        duration = float(probe(source)['format']['duration'])
        if not 0 < duration <= 600:
            raise ValueError('Unexpected recording duration')
        dest = out / f'lesson-{i+1:02}.mp4'
        # Preserve the whole illustration; use a gentle zoom rather than cropping
        # its content into a different aspect ratio. No lip-sync claim.
        vf = ("scale=640:360:force_original_aspect_ratio=decrease,"
              "pad=640:360:(ow-iw)/2:(oh-ih)/2:color=0x102c3c,"
              "zoompan=z='1+0.025*(1-cos(on/60))':x='iw/2-iw/zoom/2':"
              "y='ih/2-ih/zoom/2':d=1:s=640x360:fps=15,format=yuv420p")
        run('ffmpeg','-hide_banner','-loglevel','error','-y','-loop','1',
            '-framerate','15','-i',str(art),'-i',str(source),
            '-map','0:v:0','-map','1:a:0','-vf',vf,'-t',str(duration),
            '-c:v','libx264','-preset','veryfast','-crf','27','-threads','2',
            '-c:a','aac','-b:a','64k','-movflags','+faststart',str(dest))
        result=probe(dest)
        kinds={x['codec_type']:x['codec_name'] for x in result['streams']}
        if kinds.get('video')!='h264' or kinds.get('audio')!='aac':
            raise ValueError('Missing or invalid video tracks')
        if abs(float(result['format']['duration'])-duration)>0.5:
            raise ValueError('Video audio duration mismatch')
        run('ffmpeg','-v','error','-xerror','-i',str(dest),'-f','null','-')
        manifest.append({'title':s['title'],'subtitle':s['subtitle'],'level':s['level'],
                         'art':s['art'],'video':'video/'+dest.name,'sourceIndex':i})
        print(f'Verified {dest.name}: {duration:.1f}s')
    render_welcome()
    result=probe(out/'welcome.mp4')
    streams=result['streams']
    if len(streams)!=1 or streams[0]['codec_name']!='h264' or streams[0]['width']!=540 or streams[0]['height']!=960 or abs(float(result['format']['duration'])-3.5)>0.1:
        raise ValueError('Invalid welcome video')
    print('Verified silent portrait welcome.mp4: 3.5s')
    if len(manifest)!=6:
        raise ValueError('Expected all six listening sessions')
    (ASSETS/'video.json').write_text(json.dumps(manifest,ensure_ascii=False),encoding='utf-8')
    validate()

if __name__=='__main__':
    main()
