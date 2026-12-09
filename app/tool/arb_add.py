"""Adds strings to lib/l10n/app_ar.arb without hand-editing JSON.

Usage: python tool/arb_add.py strings.json
strings.json: {"key": ["text", "description", {"placeholder": "int|String"}, {"x-register": "voice"}]}
The optional 4th item is extra metadata («علامة نصوص الصوت» register).
Existing keys are replaced, so the script is safe to run again («النصوص من ARB», «من غير لزق نصوص»:
every placeholder gets a description).
"""
import json
import re
import sys

ARB = 'lib/l10n/app_ar.arb'


def main(path):
    arb = json.load(open(ARB, encoding='utf-8'))
    new = json.load(open(path, encoding='utf-8'))
    for key, spec in new.items():
        text, desc = spec[0], spec[1]
        placeholders = spec[2] if len(spec) > 2 else {}
        found = set(re.findall(r'\{([A-Za-z_][A-Za-z0-9_]*)[,}]', text))
        missing = found - set(placeholders)
        if missing:
            raise SystemExit(f'{key}: placeholders without type: {missing}')
        arb[key] = text
        meta = {'description': desc}
        if placeholders:
            meta['placeholders'] = {
                name: {'type': typ, 'description': name}
                for name, typ in placeholders.items()
            }
        if len(spec) > 3:
            meta.update(spec[3])
        arb['@' + key] = meta
    json.dump(arb, open(ARB, 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
    print(f'{len(new)} strings written')


if __name__ == '__main__':
    main(sys.argv[1])
