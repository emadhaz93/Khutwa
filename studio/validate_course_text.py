"""Validate authored and generated, bundled text against the course language scope.

This is a script-level check, not language identification. It does not inspect
third-party fonts, binary media, device keyboards, or user-entered messages.
"""
from pathlib import Path
import json
import re
import unicodedata
import unittest
import tempfile

STUDIO = Path(__file__).resolve().parent
TEXT_TYPES = {'.dart', '.kt', '.py', '.json', '.psv', '.tsv', '.txt', '.yaml', '.cjs'}
# Include the Hebrew block, presentation forms, and explicit Unicode escapes.
HEBREW = re.compile(r'[\u0590-\u05ff\ufb1d-\ufb4f]')
ESCAPES = re.compile(r'\\u(?:\{([0-9a-fA-F]{1,6})\}|([0-9a-fA-F]{4}))')


def contains_out_of_scope_script(text):
    def decode(match):
        value = int(match.group(1) or match.group(2), 16)
        return chr(value) if value <= 0x10FFFF else match.group(0)
    return bool(HEBREW.search(unicodedata.normalize('NFKC', ESCAPES.sub(decode, text))))


def check_texts(paths):
    invalid = []
    for path in paths:
        if path.suffix == '.json':
            # Decode JSON escapes in the shipped content before inspection.
            text = json.dumps(json.loads(path.read_text(encoding='utf-8')), ensure_ascii=False)
        else:
            text = path.read_text(encoding='utf-8')
        if contains_out_of_scope_script(text):
            invalid.append(str(path))
    if invalid:
        raise ValueError('Unexpected script in bundled course text: ' + ', '.join(invalid))


def validate(studio=STUDIO):
    paths = [p for directory in ('lib', 'content', 'assets')
             for p in (studio / directory).rglob('*')
             if p.is_file() and p.suffix in TEXT_TYPES]
    paths += [p for p in studio.glob('*') if p.is_file() and
              p.suffix in TEXT_TYPES and p.name != 'validate_course_text.py']
    paths = sorted(set(paths))
    check_texts(paths)
    print(f'Course text scope verified: {len(paths)} text files')


class ScopeTests(unittest.TestCase):
    def test_language_examples(self):
        self.assertFalse(contains_out_of_scope_script('مرحبا · Guten Morgen · Khutwa Lina'))
        self.assertTrue(contains_out_of_scope_script(chr(0x05D0)))
        self.assertTrue(contains_out_of_scope_script(chr(0xFB2A)))
        self.assertTrue(contains_out_of_scope_script(r'\u05D0'))
        self.assertTrue(contains_out_of_scope_script(r'\u{05D0}'))

    def test_json(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'lesson.json'
            path.write_text(json.dumps({'title': 'Deutsch'}), encoding='utf-8')
            check_texts([path])
            path.write_text(json.dumps({'title': chr(0x05D0)}), encoding='utf-8')
            with self.assertRaises(ValueError):
                check_texts([path])


if __name__ == '__main__':
    suite = unittest.defaultTestLoader.loadTestsFromTestCase(ScopeTests)
    if not unittest.TextTestRunner().run(suite).wasSuccessful():
        raise SystemExit(1)
    validate()
