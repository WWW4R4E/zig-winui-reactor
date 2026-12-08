import re
import sys

comp_path, region_path = sys.argv[1], sys.argv[2]
comp = open(comp_path, encoding='utf-8').read()
region = open(region_path, encoding='utf-8').read()

ALIAS_B = '// @gen-viewctx-aliases-begin'
ALIAS_E = '// @gen-viewctx-aliases-end'
METH_B = '// @gen-viewctx-methods-begin'
METH_E = '// @gen-viewctx-methods-end'

ALIAS_ANCHOR_B = 'pub const SemanticZoomConfig = gen_viewctx_full.SemanticZoomConfig;'
ALIAS_ANCHOR_E = 'const generated = @import("generated_controls.zig");'
GLUE_IMPORT = 'const gen_viewctx_glue = @import("generated_viewctx_glue.zig");'
METHOD_ANCHOR_E = 'pub fn openTeachingTipOnLoaded(self: *Self) Action {'

alias_pattern = re.compile(r'^pub const (\w+Config) = gen_viewctx_full\.\1;$')
method_pattern = re.compile(r'^\s*pub fn \w+\(')

def generated_lines(text, begin, end):
    i = text.index(begin)
    j = text.index(end, i) + len(end)
    return [l for l in text[i:j].splitlines() if l.strip() and not l.strip().startswith('//')]

def format_methods(lines):
    out = []
    for line in lines:
        stripped = line.rstrip()
        if stripped.endswith('; }'):
            out.append(stripped[:-2].rstrip())
            out.append('        }')
        else:
            out.append(line)
    return out

new_aliases = generated_lines(region, ALIAS_B, ALIAS_E)
new_methods = format_methods(generated_lines(region, METH_B, METH_E))

clines = comp.splitlines()
ai = next(i for i, l in enumerate(clines) if l == ALIAS_ANCHOR_B)
aj = next(i for i, l in enumerate(clines) if i > ai and l == ALIAS_ANCHOR_E)
old_aliases = [i for i in range(ai + 1, aj) if alias_pattern.match(clines[i])]
if old_aliases:
    lo, hi = old_aliases[0], old_aliases[-1] + 1
    clines[lo:hi] = new_aliases

mi = next(i for i, l in enumerate(clines) if GLUE_IMPORT in l)
me = next(i for i, l in enumerate(clines) if i > mi and METHOD_ANCHOR_E in l)
clines[mi:me] = new_methods

open(comp_path, 'w', encoding='utf-8', newline='').write('\n'.join(clines) + '\n')
print('spliced aliases + methods into', comp_path)
