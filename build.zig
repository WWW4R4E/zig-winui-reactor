const std = @import("std");

pub const winappsdk_version = "2.6.5.0";

fn defaultFrameworkDir() []const u8 {
    return "C:/Program Files/WindowsApps/Microsoft.WindowsAppRuntime.2_2.6.5.0_x64__8wekyb3d8bbwe";
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const self_contained = b.option(bool, "self-contained", "Build examples self-contained (stage WinAppSDK runtime + embed manifest)") orelse false;
    const enable_devtools = b.option(bool, "devtools", "Embed the in-app devtools MCP server (debug/dev only)") orelse false;
    const generic_xaml = b.option([]const u8, "generic-xaml", "generic.xaml path for default-style-key facts (default: auto-resolve from nuget)") orelse "auto";
    const fact_projection = b.option([]const u8, "fact-projection", "zig-winui full projection facade for fact derivation") orelse
        "../zig-winui/src/generated/all.zig";
    const fact_overrides = b.option([]const u8, "fact-overrides", "Control-fact overrides file") orelse
        "gen/controls.overrides.txt";

    const devtools_opts = b.addOptions();
    devtools_opts.addOption(bool, "enable_devtools", enable_devtools);

    const win32_dep = b.dependency("win32", .{});
    const win32_mod = win32_dep.module("win32");
    const wr = b.dependency("zig_winrt", .{});
    const wr_mod = wr.module("zig_winrt");
    const zw = b.dependency("zig_winui", .{});
    const zw_mod = zw.module("zig_winui");
    const core_mod = b.createModule(.{
        .root_source_file = wr.path("gen/zigwinui_core.zig"),
        .target = b.graph.host,
        .optimize = .Debug,
    });

    const catalog_mod = b.createModule(.{
        .root_source_file = b.path("src/ui/generated_catalog.zig"),
        .target = target,
        .optimize = optimize,
    });

    const lib_mod = b.addModule("zig_winui_reactor", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "win32", .module = win32_mod },
            .{ .name = "zig_winrt", .module = wr_mod },
            .{ .name = "zig_winui", .module = zw_mod },
            .{ .name = "devtools_options", .module = devtools_opts.createModule() },
            .{ .name = "generated_catalog", .module = catalog_mod },
        },
    });

    const lib = b.addLibrary(.{
        .name = "zig_winui_reactor",
        .root_module = lib_mod,
    });
    b.installArtifact(lib);

    const exe = b.addExecutable(.{
        .name = "zigwinui-reactor",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "zig_winui_reactor", .module = lib_mod },
                .{ .name = "win32", .module = win32_mod },
            },
        }),
    });
    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    const run_step = b.step("run", "Run the zigwinui-reactor CLI");
    run_step.dependOn(&run_cmd.step);

    const gen_controls_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-gen-controls",
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/controls_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const gen_controls_step = b.step("gen-controls", "Generate control wrappers from manifest");
    const run_gen_controls = b.addRunArtifact(gen_controls_exe);
    const controls_manifest = b.option([]const u8, "controls", "Path to controls manifest") orelse
        "gen/controls.txt";
    const facts_manifest = b.option([]const u8, "facts-manifest", "Human decision manifest for fact generation") orelse
        controls_manifest;
    const facts_out = b.option([]const u8, "facts-out", "Generated fact-layer manifest output") orelse
        "gen/controls.facts.txt";
    const fact_roster = b.option([]const u8, "facts-roster", "Ordered control roster for stable descriptor indices") orelse
        "gen/controls.roster.txt";
    const controls_out = b.option([]const u8, "controls-out", "Generated controls .zig output") orelse
        "src/ui/generated_controls.zig";
    const controls_graph = b.option([]const u8, "controls-graph", "Graph IR JSON for generator②") orelse
        "docs/winmd-graph.json";
    run_gen_controls.addArg(controls_graph);
    run_gen_controls.addArg(controls_manifest);
    run_gen_controls.addArg(controls_out);
    run_gen_controls.addArg(winappsdk_version);
    run_gen_controls.addArg(generic_xaml);
    run_gen_controls.addArg(facts_out);
    gen_controls_step.dependOn(&run_gen_controls.step);
    const style_keys_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-style-keys-report",
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/style_keys_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    const style_keys_step = b.step("gen-style-keys-report", "Cross-check generic.xaml default-style keys vs controls.txt (docs/23)");
    const run_style_keys = b.addRunArtifact(style_keys_exe);
    run_style_keys.addArg(generic_xaml);
    run_style_keys.addArg("docs/winmd-graph.json");
    run_style_keys.addArg(controls_manifest);
    const style_report_out = b.option([]const u8, "style-keys-report-out", "Report output path") orelse
        "gen/style_keys.report.md";
    run_style_keys.addArg(style_report_out);
    run_style_keys.addArg(winappsdk_version);
    run_style_keys.addArg(std.fmt.allocPrint(b.allocator, "--facts={s}", .{facts_out}) catch unreachable);
    style_keys_step.dependOn(&run_style_keys.step);
    const default_styles_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-default-styles",
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/default_styles_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    const default_styles_step = b.step("gen-default-styles", "Extract runtime-missing default styles from generic.xaml");
    const run_default_styles = b.addRunArtifact(default_styles_exe);
    run_default_styles.addArg(generic_xaml);
    const default_styles_out = b.option([]const u8, "default-styles-out", "Generated XAML path") orelse
        "src/runtime/generated_default_styles.xaml";
    run_default_styles.addArg(default_styles_out);
    run_default_styles.addArg(winappsdk_version);
    default_styles_step.dependOn(&run_default_styles.step);
    const gen_viewctx_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-gen-viewctx",
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/viewctx_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const gen_viewctx_step = b.step("gen-viewctx", "Generate typed ctx helpers (generator④)");
    const run_gen_viewctx = b.addRunArtifact(gen_viewctx_exe);
    const viewctx_manifest = b.option([]const u8, "viewctx-manifest", "Controls manifest for generator④") orelse
        "gen/controls.txt";
    const viewctx_out = b.option([]const u8, "viewctx-out", "Generated ctx helpers .zig output") orelse
        "src/ui/generated_viewctx.zig";
    const viewctx_glue_out = b.option([]const u8, "glue-out", "Generated forwarder glue .zig output") orelse
        "src/ui/generated_viewctx_glue.zig";
    const viewctx_graph = b.option([]const u8, "viewctx-graph", "Graph IR JSON for generator④") orelse
        "docs/winmd-graph.json";
    run_gen_viewctx.addArg(viewctx_graph);
    run_gen_viewctx.addArg(viewctx_manifest);
    run_gen_viewctx.addArg(viewctx_out);
    run_gen_viewctx.addArg(winappsdk_version);
    run_gen_viewctx.addArg(std.fmt.allocPrint(b.allocator, "--facts={s}", .{facts_out}) catch unreachable);
    run_gen_viewctx.addArg(std.fmt.allocPrint(b.allocator, "--glue-out={s}", .{viewctx_glue_out}) catch unreachable);
    const full_config_out = b.option([]const u8, "full-config-out", "Full Config artifact output path") orelse
        "src/ui/generated_viewctx_full.zig";
    run_gen_viewctx.addArg(std.fmt.allocPrint(b.allocator, "--full-config={s}", .{full_config_out}) catch unreachable);
    if (b.option([]const u8, "full-config-classes", "Comma-separated control names")) |full_classes| {
        var full_it = std.mem.splitScalar(u8, full_classes, ',');
        while (full_it.next()) |cls| {
            const trimmed = std.mem.trim(u8, cls, " \t");
            if (trimmed.len != 0) run_gen_viewctx.addArg(trimmed);
        }
    }
    gen_viewctx_step.dependOn(&run_gen_viewctx.step);

    const forwarders_step = b.step("gen-forwarders", "Regenerate component.zig's generated ViewCtx region");
    const run_forwarders = b.addExecutable(.{
        .name = "zigwinui-reactor-gen-viewctx-forwarders",
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/viewctx_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const fwd_run = b.addRunArtifact(run_forwarders);
    fwd_run.addArg("docs/winmd-graph.json");
    fwd_run.addArg("gen/controls.txt");
    fwd_run.addArg("src/ui/generated_viewctx.zig");
    fwd_run.addArg(winappsdk_version);
    fwd_run.addArg(std.fmt.allocPrint(b.allocator, "--facts={s}", .{facts_out}) catch unreachable);
    fwd_run.addArg(std.fmt.allocPrint(b.allocator, "--glue-out={s}", .{viewctx_glue_out}) catch unreachable);
    fwd_run.addArg("--forwarders=gen/forwarders.region.zig");
    const fwd_splice = b.addSystemCommand(&.{
        "python", "gen/splice_forwarders.py", "src/ui/component.zig", "gen/forwarders.region.zig",
    });
    fwd_splice.step.dependOn(&fwd_run.step);
    forwarders_step.dependOn(&fwd_splice.step);

    const api_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-gen-api",
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/api_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    const api_step = b.step("gen-api", "Generate grep-friendly API index from src/ui/*.zig");
    const run_api = b.addRunArtifact(api_exe);
    const api_out = b.option([]const u8, "api-out", "API index output path") orelse
        "docs/api-index.txt";
    run_api.addArg(api_out);
    api_step.dependOn(&run_api.step);

    const graph_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-graph-gen",
        .root_module = b.createModule(.{
            .root_source_file = wr.path("gen/graph_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    const graph_step = b.step("graph", "Extract WinUI 3 type graph from WinMD into docs/winmd-graph.json");
    const run_graph = b.addRunArtifact(graph_exe);
    const graph_winmd = b.option([]const u8, "graph-winmd", "Comma-separated WinMD paths for graph") orelse
        defaultWinmdPath();
    const graph_out = b.option([]const u8, "graph-out", "Graph JSON output path") orelse
        "docs/winmd-graph.json";
    run_graph.addArg("--winmd");
    run_graph.addArg(graph_winmd);
    run_graph.addArg("--out");
    run_graph.addArg(graph_out);
    run_graph.addArg("--version");
    run_graph.addArg(winappsdk_version);
    graph_step.dependOn(&run_graph.step);

    const events_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-events-gen",
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/events_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    const events_step = b.step("gen-events", "Generate event decisions from graph EventFacts + generator table + ir.zig EventIds");
    const run_events = b.addRunArtifact(events_exe);
    run_events.addArg("docs/winmd-graph.json");
    run_events.addArg("src/ui/ir.zig");
    const events_out = b.option([]const u8, "events-out", "Event decisions output path") orelse
        "src/ui/generated_events.zig";
    run_events.addArg(events_out);
    run_events.addArg(winappsdk_version);
    events_step.dependOn(&run_events.step);

    const graph_query_step = b.step("graph-query", "Query a type's WinUI 3 relationships (use -Dquery=<name>)");
    const run_graph_query = b.addRunArtifact(graph_exe);
    const query_name = b.option([]const u8, "query", "Type name to query") orelse "";
    run_graph_query.addArg("--winmd");
    run_graph_query.addArg(graph_winmd);
    run_graph_query.addArg("--query");
    run_graph_query.addArg(query_name);
    if (b.option(bool, "query-props", "Include properties in query output") orelse false)
        run_graph_query.addArg("--properties");
    if (b.option(bool, "query-events", "Include events in query output") orelse false)
        run_graph_query.addArg("--events");
    graph_query_step.dependOn(&run_graph_query.step);

    const probe_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-control-probe",
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/control_probe.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = b.graph.host,
        }),
    });
    const draft_step = b.step("gen-manifest-draft", "Generate decision-manifest drafts from WinMD facts (docs/18)");
    const run_draft = b.addRunArtifact(probe_exe);
    const draft_out = b.option([]const u8, "draft-out", "Draft output path") orelse "gen/controls.draft.txt";
    const draft_classes = b.option([]const u8, "draft-classes", "Comma-separated control names") orelse "";
    run_draft.addArg("--draft-out");
    run_draft.addArg(draft_out);
    if (b.option(bool, "draft-all", "Include inherited properties") orelse false)
        run_draft.addArg("--all");
    run_draft.addArg("--graph");
    run_draft.addArg("docs/winmd-graph.json");
    var draft_it = std.mem.splitScalar(u8, draft_classes, ',');
    while (draft_it.next()) |cls| {
        const trimmed = std.mem.trim(u8, cls, " \t");
        if (trimmed.len != 0) run_draft.addArg(trimmed);
    }
    draft_step.dependOn(&run_draft.step);

    const facts_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-gen-manifest-facts",
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/facts_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    const facts_step = b.step("gen-manifest-facts", "Regenerate the controls.txt fact layer from WinMD facts (docs/19 §2.5)");
    const run_facts = b.addRunArtifact(facts_exe);
    run_facts.addArg("docs/winmd-graph.json");
    run_facts.addArg(facts_manifest);
    run_facts.addArg(facts_out);
    run_facts.addArg(winappsdk_version);
    run_facts.addArg(fact_projection);
    run_facts.addArg(fact_overrides);
    run_facts.addArg(fact_roster);
    facts_step.dependOn(&run_facts.step);

    const gaps_step = b.step("gen-gaps", "Report WinMD properties with no declarative expression per supported control");
    const run_gaps = b.addSystemCommand(&.{
        "python",                     "gen/coverage_gaps.py",
        "gen/controls.roster.txt",    "gen/controls.facts.txt",
        "gen/controls.overrides.txt", "docs/winmd-graph.json",
        "docs/coverage-gaps.md",      "src/ui/view.zig",
        "gen/controls.txt",
    });
    gaps_step.dependOn(&run_gaps.step);

    const check_exe = b.addExecutable(.{
        .name = "zigwinui-reactor-check",
        .root_module = b.createModule(.{
            .root_source_file = wr.path("gen/check_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });

    const check_dir_step = b.addSystemCommand(&.{
        "python", "-c", "import os; os.makedirs('.check', exist_ok=True)",
    });

    const CheckSpec = struct {
        step_name: []const u8,
        step_desc: []const u8,
        baseline: []const u8,
        tmp: []const u8,
        label: []const u8,
        gen: ?*std.Build.Step.Compile = null,
        gen_args: []const []const u8 = &.{},
        mkdir_step: ?*std.Build.Step = null,
    };
    const add_check = struct {
        fn apply(bld: *std.Build, spec: CheckSpec, xexe: *std.Build.Step.Compile) *std.Build.Step {
            const step = bld.step(spec.step_name, spec.step_desc);
            var gen_run_step: ?*std.Build.Step = null;
            if (spec.gen) |gen| {
                const run_gen_step = bld.addRunArtifact(gen);
                if (spec.mkdir_step) |m| run_gen_step.step.dependOn(m);
                for (spec.gen_args) |arg| run_gen_step.addArg(arg);
                step.dependOn(&run_gen_step.step);
                gen_run_step = &run_gen_step.step;
            }
            const run_diff = bld.addRunArtifact(xexe);
            run_diff.addArg("diff");
            run_diff.addArg(spec.baseline);
            run_diff.addArg(spec.tmp);
            run_diff.addArg(spec.label);
            if (gen_run_step) |gs| run_diff.step.dependOn(gs);
            step.dependOn(&run_diff.step);
            return step;
        }
    }.apply;
    const api_check = add_check(b, .{
        .step_name = "api-check",
        .step_desc = "Verify docs/api-index.txt is up to date with src/ui/*.zig",
        .baseline = "docs/api-index.txt",
        .tmp = ".check/api-index.txt",
        .label = "api-index",
        .gen = api_exe,
        .gen_args = &.{".check/api-index.txt"},
        .mkdir_step = &check_dir_step.step,
    }, check_exe);
    _ = api_check;

    const graph_step_check = b.step("gen-check", "Verify all generated artifacts (graph + ②④) are up to date");
    const check_graph = b.addRunArtifact(graph_exe);
    check_graph.addArg("--winmd");
    check_graph.addArg(graph_winmd);
    check_graph.addArg("--out");
    check_graph.addArg(".check/winmd-graph.json");
    check_graph.addArg("--version");
    check_graph.addArg(winappsdk_version);
    const graph_diff = b.addRunArtifact(check_exe);
    graph_diff.addArg("diff");
    graph_diff.addArg("docs/winmd-graph.json");
    graph_diff.addArg(".check/winmd-graph.json");
    graph_diff.addArg("graph");

    const check_facts = b.addRunArtifact(facts_exe);
    check_facts.addArg(".check/winmd-graph.json");
    check_facts.addArg(controls_manifest);
    check_facts.addArg(".check/controls.facts.txt");
    check_facts.addArg(winappsdk_version);
    check_facts.addArg(fact_projection);
    check_facts.addArg(fact_overrides);
    check_facts.addArg(fact_roster);
    const facts_check_diff = b.addRunArtifact(check_exe);
    facts_check_diff.addArg("diff");
    facts_check_diff.addArg("gen/controls.facts.txt");
    facts_check_diff.addArg(".check/controls.facts.txt");
    facts_check_diff.addArg("controls.facts.txt");

    const check_gen_controls = b.addRunArtifact(gen_controls_exe);
    check_gen_controls.addArg(".check/winmd-graph.json");
    check_gen_controls.addArg(controls_manifest);
    check_gen_controls.addArg(".check/generated_controls.zig");
    check_gen_controls.addArg(winappsdk_version);
    check_gen_controls.addArg(generic_xaml);
    check_gen_controls.addArg("gen/controls.facts.txt");
    const controls_diff = b.addRunArtifact(check_exe);
    controls_diff.addArg("diff");
    controls_diff.addArg("src/ui/generated_controls.zig");
    controls_diff.addArg(".check/generated_controls.zig");
    controls_diff.addArg("generated_controls.zig");

    const check_gen_viewctx = b.addRunArtifact(gen_viewctx_exe);
    check_gen_viewctx.addArg(".check/winmd-graph.json");
    check_gen_viewctx.addArg(viewctx_manifest);
    check_gen_viewctx.addArg(".check/generated_viewctx.zig");
    check_gen_viewctx.addArg(winappsdk_version);
    check_gen_viewctx.addArg("--facts=gen/controls.facts.txt");
    const viewctx_diff = b.addRunArtifact(check_exe);
    viewctx_diff.addArg("diff");
    viewctx_diff.addArg("src/ui/generated_viewctx.zig");
    viewctx_diff.addArg(".check/generated_viewctx.zig");
    viewctx_diff.addArg("generated_viewctx.zig");

    const check_gen_viewctx_full = b.addRunArtifact(gen_viewctx_exe);
    check_gen_viewctx_full.addArg(".check/winmd-graph.json");
    check_gen_viewctx_full.addArg(viewctx_manifest);
    check_gen_viewctx_full.addArg(".check/generated_viewctx_full_base.zig");
    check_gen_viewctx_full.addArg(winappsdk_version);
    check_gen_viewctx_full.addArg("--facts=gen/controls.facts.txt");
    check_gen_viewctx_full.addArg("--full-config=.check/generated_viewctx_full.zig");
    const viewctx_full_diff = b.addRunArtifact(check_exe);
    viewctx_full_diff.addArg("diff");
    viewctx_full_diff.addArg("src/ui/generated_viewctx_full.zig");
    viewctx_full_diff.addArg(".check/generated_viewctx_full.zig");
    viewctx_full_diff.addArg("generated_viewctx_full.zig");

    const check_gen_glue = b.addRunArtifact(gen_viewctx_exe);
    check_gen_glue.addArg(".check/winmd-graph.json");
    check_gen_glue.addArg(viewctx_manifest);
    check_gen_glue.addArg(".check/generated_viewctx.zig");
    check_gen_glue.addArg(winappsdk_version);
    check_gen_glue.addArg("--facts=gen/controls.facts.txt");
    check_gen_glue.addArg("--glue-out=.check/generated_viewctx_glue.zig");
    const glue_diff = b.addRunArtifact(check_exe);
    glue_diff.addArg("diff");
    glue_diff.addArg("src/ui/generated_viewctx_glue.zig");
    glue_diff.addArg(".check/generated_viewctx_glue.zig");
    glue_diff.addArg("generated_viewctx_glue.zig");

    const check_fwd_region = b.addRunArtifact(gen_viewctx_exe);
    check_fwd_region.addArg(".check/winmd-graph.json");
    check_fwd_region.addArg(controls_manifest);
    check_fwd_region.addArg(".check/generated_viewctx.zig");
    check_fwd_region.addArg(winappsdk_version);
    check_fwd_region.addArg("--facts=gen/controls.facts.txt");
    check_fwd_region.addArg("--forwarders=.check/forwarders.region.zig");
    const fwd_staleness = b.addSystemCommand(&.{
        "python", "gen/check_forwarders.py", "src/ui/component.zig", ".check/forwarders.region.zig",
    });
    fwd_staleness.step.dependOn(&check_fwd_region.step);

    for ([_]*std.Build.Step{
        &check_graph.step,            &check_facts.step,
        &check_gen_controls.step,     &check_gen_viewctx.step,
        &check_gen_viewctx_full.step, &check_gen_glue.step,
        &check_fwd_region.step,
    }) |s| s.dependOn(&check_dir_step.step);

    check_facts.step.dependOn(&check_graph.step);
    facts_check_diff.step.dependOn(&check_facts.step);
    check_gen_controls.step.dependOn(&check_graph.step);
    check_gen_viewctx.step.dependOn(&check_graph.step);
    check_gen_viewctx_full.step.dependOn(&check_graph.step);
    check_gen_glue.step.dependOn(&check_graph.step);
    check_fwd_region.step.dependOn(&check_graph.step);
    graph_diff.step.dependOn(&check_graph.step);
    controls_diff.step.dependOn(&check_gen_controls.step);
    viewctx_diff.step.dependOn(&check_gen_viewctx.step);
    viewctx_full_diff.step.dependOn(&check_gen_viewctx_full.step);
    glue_diff.step.dependOn(&check_gen_glue.step);
    fwd_staleness.step.dependOn(&check_fwd_region.step);
    graph_step_check.dependOn(&graph_diff.step);
    graph_step_check.dependOn(&facts_check_diff.step);
    graph_step_check.dependOn(&controls_diff.step);
    graph_step_check.dependOn(&viewctx_diff.step);
    graph_step_check.dependOn(&viewctx_full_diff.step);
    graph_step_check.dependOn(&glue_diff.step);
    graph_step_check.dependOn(&fwd_staleness.step);

    const reorder_step = b.step("gen-check-reorder", "Verify decision order does not affect generated artifacts");
    const reorder_shuffle = b.addSystemCommand(&.{
        "python", "gen/shuffle_decisions.py", controls_manifest, ".check/reordered-controls.txt",
    });
    reorder_shuffle.step.dependOn(&check_dir_step.step);

    const reorder_facts = b.addRunArtifact(facts_exe);
    reorder_facts.addArg(".check/winmd-graph.json");
    reorder_facts.addArg(".check/reordered-controls.txt");
    reorder_facts.addArg(".check/reorder-controls.facts.txt");
    reorder_facts.addArg(winappsdk_version);
    reorder_facts.addArg(fact_projection);
    reorder_facts.addArg(fact_overrides);
    reorder_facts.addArg(fact_roster);
    reorder_facts.step.dependOn(&reorder_shuffle.step);
    reorder_facts.step.dependOn(&check_graph.step);
    const reorder_facts_diff = b.addRunArtifact(check_exe);
    reorder_facts_diff.addArg("diff");
    reorder_facts_diff.addArg("gen/controls.facts.txt");
    reorder_facts_diff.addArg(".check/reorder-controls.facts.txt");
    reorder_facts_diff.addArg("controls.facts.reorder");
    reorder_facts_diff.step.dependOn(&reorder_facts.step);
    reorder_step.dependOn(&reorder_facts_diff.step);

    const reorder_controls = b.addRunArtifact(gen_controls_exe);
    reorder_controls.addArg(".check/winmd-graph.json");
    reorder_controls.addArg(".check/reordered-controls.txt");
    reorder_controls.addArg(".check/reorder-generated_controls.zig");
    reorder_controls.addArg(winappsdk_version);
    reorder_controls.addArg(generic_xaml);
    reorder_controls.addArg("gen/controls.facts.txt");
    reorder_controls.step.dependOn(&reorder_shuffle.step);
    reorder_controls.step.dependOn(&check_graph.step);
    const reorder_controls_diff = b.addRunArtifact(check_exe);
    reorder_controls_diff.addArg("diff");
    reorder_controls_diff.addArg("src/ui/generated_controls.zig");
    reorder_controls_diff.addArg(".check/reorder-generated_controls.zig");
    reorder_controls_diff.addArg("generated_controls.zig.reorder");
    reorder_controls_diff.step.dependOn(&reorder_controls.step);
    reorder_step.dependOn(&reorder_controls_diff.step);

    const reorder_viewctx = b.addRunArtifact(gen_viewctx_exe);
    reorder_viewctx.addArg(".check/winmd-graph.json");
    reorder_viewctx.addArg(".check/reordered-controls.txt");
    reorder_viewctx.addArg(".check/reorder-generated_viewctx.zig");
    reorder_viewctx.addArg(winappsdk_version);
    reorder_viewctx.addArg("--facts=gen/controls.facts.txt");
    reorder_viewctx.step.dependOn(&reorder_shuffle.step);
    reorder_viewctx.step.dependOn(&check_graph.step);
    const reorder_viewctx_diff = b.addRunArtifact(check_exe);
    reorder_viewctx_diff.addArg("diff");
    reorder_viewctx_diff.addArg("src/ui/generated_viewctx.zig");
    reorder_viewctx_diff.addArg(".check/reorder-generated_viewctx.zig");
    reorder_viewctx_diff.addArg("generated_viewctx.zig.reorder");
    reorder_viewctx_diff.step.dependOn(&reorder_viewctx.step);
    reorder_step.dependOn(&reorder_viewctx_diff.step);

    const reorder_full = b.addRunArtifact(gen_viewctx_exe);
    reorder_full.addArg(".check/winmd-graph.json");
    reorder_full.addArg(".check/reordered-controls.txt");
    reorder_full.addArg(".check/reorder-full-base.zig");
    reorder_full.addArg(winappsdk_version);
    reorder_full.addArg("--facts=gen/controls.facts.txt");
    reorder_full.addArg("--full-config=.check/reorder-generated_viewctx_full.zig");
    reorder_full.step.dependOn(&reorder_shuffle.step);
    reorder_full.step.dependOn(&check_graph.step);
    const reorder_full_diff = b.addRunArtifact(check_exe);
    reorder_full_diff.addArg("diff");
    reorder_full_diff.addArg("src/ui/generated_viewctx_full.zig");
    reorder_full_diff.addArg(".check/reorder-generated_viewctx_full.zig");
    reorder_full_diff.addArg("generated_viewctx_full.zig.reorder");
    reorder_full_diff.step.dependOn(&reorder_full.step);
    reorder_step.dependOn(&reorder_full_diff.step);

    const reorder_glue = b.addRunArtifact(gen_viewctx_exe);
    reorder_glue.addArg(".check/winmd-graph.json");
    reorder_glue.addArg(".check/reordered-controls.txt");
    reorder_glue.addArg(".check/reorder-glue-viewctx.zig");
    reorder_glue.addArg(winappsdk_version);
    reorder_glue.addArg("--facts=gen/controls.facts.txt");
    reorder_glue.addArg("--glue-out=.check/reorder-generated_viewctx_glue.zig");
    reorder_glue.step.dependOn(&reorder_shuffle.step);
    reorder_glue.step.dependOn(&check_graph.step);
    const reorder_glue_diff = b.addRunArtifact(check_exe);
    reorder_glue_diff.addArg("diff");
    reorder_glue_diff.addArg("src/ui/generated_viewctx_glue.zig");
    reorder_glue_diff.addArg(".check/reorder-generated_viewctx_glue.zig");
    reorder_glue_diff.addArg("generated_viewctx_glue.zig.reorder");
    reorder_glue_diff.step.dependOn(&reorder_glue.step);
    reorder_step.dependOn(&reorder_glue_diff.step);

    const reorder_fwd = b.addRunArtifact(gen_viewctx_exe);
    reorder_fwd.addArg(".check/winmd-graph.json");
    reorder_fwd.addArg(".check/reordered-controls.txt");
    reorder_fwd.addArg(".check/reorder-fwd-viewctx.zig");
    reorder_fwd.addArg(winappsdk_version);
    reorder_fwd.addArg("--facts=gen/controls.facts.txt");
    reorder_fwd.addArg("--forwarders=.check/reorder-forwarders.region.zig");
    reorder_fwd.step.dependOn(&reorder_shuffle.step);
    reorder_fwd.step.dependOn(&check_graph.step);
    const reorder_fwd_diff = b.addRunArtifact(check_exe);
    reorder_fwd_diff.addArg("diff");
    reorder_fwd_diff.addArg("gen/forwarders.region.zig");
    reorder_fwd_diff.addArg(".check/reorder-forwarders.region.zig");
    reorder_fwd_diff.addArg("forwarders.region.zig.reorder");
    reorder_fwd_diff.step.dependOn(&reorder_fwd.step);
    reorder_step.dependOn(&reorder_fwd_diff.step);

    graph_step_check.dependOn(reorder_step);

    const stage_tool = b.addExecutable(.{
        .name = "zigwinui-reactor-stage",
        .root_module = b.createModule(.{
            .root_source_file = b.path("deploy/stage.zig"),
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });

    const framework_dir = b.option([]const u8, "framework-dir", "Unpacked WinAppSDK framework dir to stage from") orelse
        defaultFrameworkDir();

    const run_stage = b.addRunArtifact(stage_tool);
    run_stage.addArg(framework_dir);
    const staged = run_stage.addOutputDirectoryArg("winappsdk-runtime");
    run_stage.addArg(winappsdk_version);

    const stage_step = b.step("stage", "Stage the pinned WinAppSDK runtime next to the examples");
    stage_step.dependOn(&b.addInstallDirectory(.{
        .source_dir = staged,
        .install_dir = .bin,
        .install_subdir = "",
    }).step);

    if (self_contained) {
        b.getInstallStep().dependOn(&b.addInstallDirectory(.{
            .source_dir = staged,
            .install_dir = .bin,
            .install_subdir = "",
        }).step);
    }

    const manifest: ?std.Build.LazyPath = if (self_contained) b.path("deploy/app.manifest") else null;

    const console_subsystem = b.option(bool, "console-subsystem", "Build examples as console apps (visible terminal window)") orelse false;
    const example_subsystem: std.zig.Subsystem = if (console_subsystem) .console else .windows;

    const counter = b.addExecutable(.{
        .name = "counter",
        .root_module = b.createModule(.{
            .root_source_file = b.path("examples/counter/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "zig_winui_reactor", .module = lib_mod },
                .{ .name = "win32", .module = win32_mod },
            },
        }),
        .win32_manifest = manifest,
    });
    counter.subsystem = example_subsystem;
    b.installArtifact(counter);
    const run_counter = b.addRunArtifact(counter);
    run_counter.step.dependOn(b.getInstallStep());
    const counter_step = b.step("counter", "Run the declarative counter example (GUI)");
    counter_step.dependOn(&run_counter.step);

    const lib_tests = b.addTest(.{ .root_module = lib_mod });
    const run_lib_tests = b.addRunArtifact(lib_tests);

    const exe_tests = b.addTest(.{ .root_module = exe.root_module });
    const run_exe_tests = b.addRunArtifact(exe_tests);

    const gen_controls_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/controls_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const run_gen_controls_tests = b.addRunArtifact(gen_controls_tests);

    const gen_viewctx_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/viewctx_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const run_gen_viewctx_tests = b.addRunArtifact(gen_viewctx_tests);

    const property_facts_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/property_facts.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const run_property_facts_tests = b.addRunArtifact(property_facts_tests);

    const facts_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/facts_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const run_facts_tests = b.addRunArtifact(facts_tests);

    const events_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/events_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const run_events_tests = b.addRunArtifact(events_tests);

    const style_keys_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/style_keys.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const run_style_keys_tests = b.addRunArtifact(style_keys_tests);
    const style_keys_main_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("gen/style_keys_main.zig"),
            .imports = &.{
                .{ .name = "zigwinui_core", .module = core_mod },
            },
            .target = target,
            .optimize = optimize,
        }),
    });
    const run_style_keys_main_tests = b.addRunArtifact(style_keys_main_tests);

    const stage_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("deploy/stage.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    const run_stage_tests = b.addRunArtifact(stage_tests);

    const test_step = b.step("test", "Run all tests");
    test_step.dependOn(&run_lib_tests.step);
    test_step.dependOn(&run_exe_tests.step);
    test_step.dependOn(&run_gen_controls_tests.step);
    test_step.dependOn(&run_gen_viewctx_tests.step);
    test_step.dependOn(&run_property_facts_tests.step);
    test_step.dependOn(&run_facts_tests.step);
    test_step.dependOn(&run_events_tests.step);
    test_step.dependOn(&run_style_keys_tests.step);
    test_step.dependOn(&run_style_keys_main_tests.step);
    test_step.dependOn(&run_stage_tests.step);
}

fn defaultWinmdPath() []const u8 {
    const base = "C:/Program Files/WindowsApps/Microsoft.WindowsAppRuntime.2_2.6.5.0_x64__8wekyb3d8bbwe";
    return base ++ "/Microsoft.UI.Xaml.winmd," ++ base ++ "/Microsoft.UI.winmd," ++
        base ++ "/Microsoft.UI.Text.winmd," ++
        base ++ "/Microsoft.Windows.Globalization.winmd," ++
        "C:/Program Files (x86)/Windows Kits/10/UnionMetadata/10.0.26100.0/Windows.winmd," ++
        base ++ "/Microsoft.Windows.Storage.Pickers.winmd";
}
