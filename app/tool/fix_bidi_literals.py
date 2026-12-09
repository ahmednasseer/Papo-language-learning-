import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
s = s.replace(chr(0x2068), '\\u2068').replace(chr(0x2069), '\\u2069').replace(chr(0x2066), '\\u2066')
open(p, 'w', encoding='utf-8').write(s)
