import json
import re
import sys
from collections import defaultdict


def read_lines(path):
    with open(path, encoding="utf-8") as f:
        return f.read().splitlines()


def snake(name):
    s = re.sub(r"([A-Z]+)([A-Z][a-z])", r"\1_\2", name)
    return re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", s).lower()


STYLE_ALIASES = {
    "HorizontalAlignment": "h_align",
    "VerticalAlignment": "v_align",
    "Name": "element_name",
    "Style": "apply_style",
}


def style_key(name):
    return STYLE_ALIASES.get(name) or snake(name)


def style_fields(path):
    text = "\n".join(read_lines(path))
    i = text.index("pub const Style = struct {")
    j = text.index("\n};", i)
    return set(re.findall(r"^\s*(\w+):", text[i:j], re.M))


def main():
    roster_path = sys.argv[1] if len(sys.argv) > 1 else "gen/controls.roster.txt"
    facts_path = sys.argv[2] if len(sys.argv) > 2 else "gen/controls.facts.txt"
    overrides_path = sys.argv[3] if len(sys.argv) > 3 else "gen/controls.overrides.txt"
    graph_path = sys.argv[4] if len(sys.argv) > 4 else "docs/winmd-graph.json"
    out_path = sys.argv[5] if len(sys.argv) > 5 else "docs/coverage-gaps.md"
    view_path = sys.argv[6] if len(sys.argv) > 6 else "src/ui/view.zig"
    controls_path = sys.argv[7] if len(sys.argv) > 7 else "gen/controls.txt"

    roster = [
        line.strip()
        for line in read_lines(roster_path)
        if line.strip() and not line.lstrip().startswith("#")
    ]
    styles = style_fields(view_path)

    control_full = {}
    declared = defaultdict(list)
    manual_slots = defaultdict(set)
    for line in read_lines(facts_path):
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        words = stripped.split()
        kind = words[0]
        if kind == "control" and len(words) >= 3:
            control_full[words[2]] = words[1]
        elif kind == "prop" and len(words) >= 5:
            declared[words[1]].append((int(words[2]), words[3], words[4]))
        elif kind == "manual" and len(words) >= 3:
            manual_slots[words[1]].add(int(words[2]))

    manual_props = defaultdict(set)
    for line in read_lines(overrides_path):
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        words = stripped.split()
        if words[0] == "manual-prop" and len(words) >= 3:
            manual_props[words[1]].add(words[2])

    slot_props = defaultdict(set)
    for line in read_lines(controls_path):
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        words = stripped.split()
        if words[0] != "slot" or len(words) < 5 or ":" not in words[4]:
            continue
        iface, method = words[4].rsplit(":", 1)
        if method.startswith("put_"):
            slot_props[words[1]].add(iface + "." + method[4:])

    with open(graph_path, encoding="utf-8") as f:
        graph = json.load(f)
    types = {t["full"]: t for t in graph["types"]}

    def winmd_props(full_name):
        result = {}
        seen = set()
        current = full_name
        while current in types and current not in seen:
            seen.add(current)
            t = types[current]
            for p in t.get("properties", []):
                if not p.get("put"):
                    continue
                key = p["iface"] + "." + p["name"]
                if key not in result:
                    result[key] = p
            current = t.get("extends", "")
        return result

    def resolve(ident, all_props):
        if ident in all_props:
            return {ident}
        return {key for key in all_props if key.rsplit(".", 1)[-1] == ident}

    def near_interfaces(full_name):
        t = types.get(full_name, {})
        result = set(t.get("interfaces") or [])
        base = t.get("extends") or ""
        if base in types:
            result |= set(types[base].get("interfaces") or [])
        return result

    total_declared = 0
    total_manual = 0
    total_style = 0
    total_framework = 0
    total_actionable = 0
    sections = []
    for short in roster:
        full_name = control_full.get(short, "")
        slots = sorted(declared[short], key=lambda x: x[0])
        slot_to_ident = {slot: ident for slot, ident, _ in slots}
        manual = sorted(manual_slots[short])
        all_props = winmd_props(full_name)
        near = near_interfaces(full_name)

        excluded = set()
        for _, ident, _ in slots:
            excluded |= resolve(ident, all_props)
        for slot in manual:
            excluded |= resolve(slot_to_ident.get(slot, ""), all_props)
        for ident in manual_props[short]:
            excluded |= resolve(ident, all_props)
        for ident in slot_props[short]:
            excluded |= resolve(ident, all_props)

        remaining = [p for key, p in all_props.items() if key not in excluded]
        style_backed = sorted(
            (p for p in remaining if style_key(p["name"]) in styles),
            key=lambda p: (p["name"], p["iface"]),
        )
        actionable = sorted(
            (p for p in remaining if p["iface"] in near and style_key(p["name"]) not in styles),
            key=lambda p: (p["name"], p["iface"]),
        )
        framework = sorted(
            (p for p in remaining if p["iface"] not in near and style_key(p["name"]) not in styles),
            key=lambda p: (p["name"], p["iface"]),
        )

        total_declared += len(slots)
        total_manual += len(manual)
        total_style += len(style_backed)
        total_framework += len(framework)
        total_actionable += len(actionable)

        block = ["## " + short, ""]
        block.append("Declared slots ({}):".format(len(slots)))
        if slots:
            for slot, ident, shape in slots:
                mark = " [manual]" if slot in manual_slots[short] else ""
                block.append("- {}  {}  {}{}".format(slot, ident, shape, mark))
        else:
            block.append("- (none)")
        block.append("")
        block.append("Manual slots ({}):".format(len(manual)))
        if manual:
            for slot in manual:
                block.append("- {}  {}".format(slot, slot_to_ident.get(slot, "")))
        else:
            block.append("- (none)")
        block.append("")
        block.append("Actionable gaps ({}): own/direct-base interfaces, puttable, no slot, not style-backed".format(len(actionable)))
        if actionable:
            for p in actionable:
                block.append(
                    "- {}  (put={}, typeRef={})".format(
                        p["iface"] + "." + p["name"], p.get("put", ""), p.get("typeRef", "")
                    )
                )
        else:
            block.append("- (none)")
        block.append("")
        block.append("Style-backed, not gaps: {}  Framework inherited, not gaps: {}".format(len(style_backed), len(framework)))
        sections.append("\n".join(block))

    header = [
        "# Declarative coverage gaps",
        "",
        "Controls: {}".format(len(roster)),
        "Declared slots: {}".format(total_declared),
        "Manual slots: {}".format(total_manual),
        "Actionable gaps: {}".format(total_actionable),
        "Style-backed, not gaps: {}".format(total_style),
        "Framework inherited, not gaps: {}".format(total_framework),
        "",
        "Actionable = puttable property on the control's own or direct-base interfaces,",
        "with no declared slot and no vm.Style field. The other two buckets are omitted by design.",
        "",
        "Generated by `zig build gen-gaps`.",
    ]
    with open(out_path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(header) + "\n\n" + "\n\n".join(sections) + "\n")


if __name__ == "__main__":
    main()
