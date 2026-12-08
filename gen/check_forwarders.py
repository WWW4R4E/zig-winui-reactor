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

def generated_lines(text, begin, end):
    i = text.index(begin)
    j = text.index(end, i) + len(end)
    return [l for l in text[i:j].splitlines() if l.strip() and not l.strip().startswith('//')]

def normalize(lines):
    return re.sub(r'\s+', '', '\n'.join(lines))

new_aliases = generated_lines(region, ALIAS_B, ALIAS_E)
new_methods = generated_lines(region, METH_B, METH_E)

clines = comp.splitlines()
ai = next(i for i, l in enumerate(clines) if l == ALIAS_ANCHOR_B)
aj = next(i for i, l in enumerate(clines) if i > ai and l == ALIAS_ANCHOR_E)
cur_aliases = [l for l in clines[ai + 1:aj] if alias_pattern.match(l)]

mi = next(i for i, l in enumerate(clines) if i > aj and GLUE_IMPORT in l)
me = next(i for i, l in enumerate(clines) if i > mi and METHOD_ANCHOR_E in l)
cur_methods = clines[mi:me]

if normalize(cur_aliases) != normalize(new_aliases):
    print('STALE: Config alias region differs from generator output')
    sys.exit(1)
if normalize(cur_methods) != normalize(new_methods):
    print('STALE: forwarder method region differs from generator output')
    sys.exit(1)
print('OK component.zig @gen-viewctx regions: up to date')
