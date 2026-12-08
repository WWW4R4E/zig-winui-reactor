import sys

src, dst = sys.argv[1], sys.argv[2]
lines = open(src, encoding='utf-8').read().splitlines()
comments = [l for l in lines if l.strip().startswith('#')]
groups = {}
order = []
for line in lines:
    stripped = line.strip()
    if not stripped or stripped.startswith('#'):
        continue
    short = stripped.split()[1]
    if short not in groups:
        groups[short] = []
        order.append(short)
    groups[short].append(line)
out = []
for short in reversed(order):
    out.extend(groups[short])
out.extend(comments)
open(dst, 'w', encoding='utf-8', newline='\n').write('\n'.join(out) + '\n')
