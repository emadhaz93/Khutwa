"""Recreate the pinned Studio content using only files from this checkout."""
from hashlib import sha256
from io import BytesIO
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import json
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
BASE_DIGEST = 'cc597f18f693c49fe977f2a4e42a5dd2b77586c1aeed7041ac54c2744eef6ecc'


def academy():
    def load(path):
        return json.loads((ROOT / (path + '.json')).read_text(encoding='utf-8'))

    rows = load('upgrade8/lessons') + load('upgrade8/readings')
    # Reproduce the original importer's answer order before checking its hash.
    for n, question in enumerate(q for row in rows for q in row['questions']):
        choices = question['options']
        answer = choices[question['answer']]
        shift = n % 3
        question['options'] = choices[-shift:] + choices[:-shift]
        question['answer'] = question['options'].index(answer)
    for path in ('upgrade81/lessons', 'upgrade81/stories', 'upgrade83/lessons',
                 'upgrade83/stories', 'upgrade90/content', 'upgrade101/lessons',
                 'upgrade110/content', 'upgrade130/lessons', 'upgrade200/lessons'):
        rows.extend(load(path))
    rows.extend(load('upgrade211/content')['lessons'])
    return json.dumps(rows, ensure_ascii=False, indent=2)


def main():
    archive = b''.join((ROOT / f'khutwa64-{i:02}.bin').read_bytes() for i in range(1, 6))
    if sha256(archive).hexdigest() != BASE_DIGEST:
        raise ValueError('Unexpected original media archive')
    with TemporaryDirectory() as tmp, ZipFile(BytesIO(archive)) as bundle:
        data = Path(tmp)
        for filename in bundle.namelist():
            if re.fullmatch(r'Shared/data/(art/[\w-]+\.webp|sound/fsi-[\d-]+\.mp3|hear-fsi-[\w-]+\.tsv|credits\.tsv)', filename):
                target = data / filename.removeprefix('Shared/data/')
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(bundle.read(filename))
        (data / 'academy').mkdir()
        (data / 'academy/texts.json').write_text(academy(), encoding='utf-8')
        subprocess.run([sys.executable, 'next/import_academy.py', str(data), 'next'], cwd=ROOT, check=True)
    subprocess.run(['node', 'next/engine.test.cjs'], cwd=ROOT, check=True)
    subprocess.run(['node', 'studio/export.cjs'], cwd=ROOT, check=True)
    subprocess.run([sys.executable, 'studio/validate_course_text.py'], cwd=ROOT, check=True)


if __name__ == '__main__':
    main()
