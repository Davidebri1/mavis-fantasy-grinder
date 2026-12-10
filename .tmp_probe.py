import sys, re, html
h = sys.stdin.read()
t = html.unescape(re.sub(r'<[^>]+>', ' ', re.sub(r'<(script|style)[^>]*>[\s\S]*?</\1>', ' ', h)))
t = re.sub(r'\s+', ' ', t)
kw = sys.argv[1] if len(sys.argv) > 1 else ''
n = int(sys.argv[2]) if len(sys.argv) > 2 else 8
span = int(sys.argv[3]) if len(sys.argv) > 3 else 500
ms = list(re.finditer(kw, t, re.I))
print('matches', len(ms))
for m in ms[:n]:
    print('::', t[max(0, m.start()-250): m.start()+span])
