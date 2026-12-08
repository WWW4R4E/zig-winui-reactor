# zig-winui-reactor
> 在 `marlersoft/zigwin32` 的基础上，仿照 `microsoft-ui-reactor/windows-rs`，用 **纯代码声明式 UI** 编写 WinUI 3 应用
> 控件由 WinRT 激活工厂运行时创建，UI 由声明式 View 树 + reconciler 驱动。

## 依赖链与分层

本仓是**纯 MVU 层**，WinUI 投影在 `zig-winui`：

```
zig-winui-gallery → zig-winui-reactor (MVU) → zig-winui (WinUI 投影) → zig-winrt (COM 原语 + 生成器)
```

- `zig-winrt`：COM 原语 + 生成器可执行；零 manifest、零生成物。
- `zig-winui`：WinUI 投影的唯一所有者——按命名空间的投影清单 + 按命名空间切分的生成物 + 公开模块导出 IID / Vtbl / class_id / 值类型；不含 View / reconciler / adapter / ctx DSL / runtime。
- 本仓：只做 MVU——包含 `controls.txt`、描述符、`generated_controls.zig` / `generated_viewctx.zig` / `generated_events.zig`、View / reconciler / adapter / runtime / devtools / CLI / 示例 / 文档；投影归 `zig-winui`（`@import("zig_winui").gen`）。三份 `gen/controls.*.txt` 的职责与数据流见 `gen/README.md`。
- `zig-winui-gallery`：仍只依赖本仓。

三仓 WinAppSDK 必须同 pin **2.6.5.0**。分层执行计划见 [docs/overview/06-zig-winui-layer-plan.md](docs/overview/06-zig-winui-layer-plan.md)。

## 当前状态
端到端闭环已打通并真机验收：起窗口 → Fluent 样式控件 → 点击 → diff → 不 remount →
干净目录自包含运行 → 关窗进程干净退出 → 输入控件带事件载荷回填 → 主题切换原生刷新 →
后台线程结果经 DispatcherQueue 回投 STA。

## 快速开始
- 环境：Windows 10+ · Zig 0.17+ · WinAppSDK 2.6.5.0（pin）
- 最小示例（`examples/counter/main.zig`）
```zig
const std = @import("std");

const zw = @import("zig_winui_reactor");
const View = zw.ui.view.View;
const ViewCtx = zw.ui.component.ViewCtx;

const Counter = struct {
    pub const State = struct {
        count: u32 = 0,
    };
    pub const Input = void;
    pub const Msg = enum { increment, reset };

    pub fn create(_: Input, _: *anyopaque) !State {
        return .{};
    }

    pub fn update(s: *State, msg: Msg, _: *anyopaque) void {
        switch (msg) {
            .increment => s.count += 1,
            .reset => s.count = 0,
        }
    }

    pub fn view(s: *const State, _: Input, ctx: *ViewCtx(Msg)) View {
        return ctx.vstack(12, &.{
            ctx.text(ctx.fmt("计数：{d}", .{s.count})).styled(.{ .font_size = 28 }),
            ctx.button("+1", .increment),
            ctx.button("重置", .reset),
        });
    }
};

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    zw.log.initFromArgs(args, init.environ_map);
    try zw.runtime.host.runComponent(Counter, .{ .title = "zig计数器", .tag = "counter" }, init.arena.allocator());
}
```

- 运行：zig build counter

## 构建与测试

`zig build`（默认 install）+ 以下具名 step：

| step                    | 作用                                                                                               |
| ----------------------- | -------------------------------------------------------------------------------------------------- |
| `graph`                 | 从 pin WinMD 提取 WinUI 3 类型图谱（所有生成器前置，必须先跑）                                     |
| `gen-manifest-facts`    | 从图谱 + `controls.txt`（决策）+ `controls.overrides.txt` 派生 `gen/controls.facts.txt`            |
| `gen-manifest-draft`    | 从 WinMD facts 生成决策清单草稿                                                                    |
| `gen-controls`          | 从图谱 JSON + `gen/controls.facts.txt` + `gen/controls.txt` 重生成 `src/ui/generated_controls.zig` |
| `gen-viewctx`           | 生成 typed ctx helpers                                                                             |
| `gen-forwarders`        | 回填 `src/ui/component.zig` 的 `@gen-viewctx-*` 区                                                 |
| `gen-events`            | 从图谱 EventFacts + 生成器表 + `ir.zig` EventIds 生成事件决策                                      |
| `gen-api`               | 从 `src/ui/*.zig` 生成 `docs/api-index.txt`（改 UI 源码后必跑）                                    |
| `gen-style-keys-report` | 交叉核对 generic.xaml 默认样式键与 `controls.txt`                                                  |
| `gen-check`             | 校验所有生成物（graph + ②④）为最新                                                           |
| `stage`                 | 把 pin 的 WinAppSDK runtime 装进 `zig-out/bin`                                                     |
| `graph-query`           | 查询某类型的 WinUI 3 关系（配 `-Dquery=<name>`）                                                   |
| `run`                   | 运行 zig-winui-reactor CLI                                                                          |
| `counter`               | 运行计数器示例（GUI，常驻进程）                                                                    |
| `test`                  | 跑全部测试                                                                                         |

另有 `api-check`（校验 `docs/api-index.txt` 为最新）；`zig build -Dself-contained=true` 装配自包含 runtime。`build.zig` 中只有 `counter` 一个示例 step，keyed-list / background-fetch / async-search 没有对应 step。

> controls-gallery 在独立的 `zig-winui-gallery` 仓库（依赖本仓）；请用那个仓库的 `zig build run` 运行它。
> 投影归 `zig-winui`（`@import("zig_winui").gen`），本仓无对应 step；三份 `gen/controls.*.txt` 的分层与上游投影门禁见 `gen/README.md`。

## AI Agent Devtools（进程内 MCP server）

Debug 构建可内嵌一个 MCP server，让 AI agent 通过 JSON-RPC 实时查看/驱动正在运行的
WinUI 3 app；`zw devtools run` 启动 app，`zw devtools list/call` 连接并驱动。

- **默认/Release 不含 devtools**：只有 `zig build -Ddevtools=true` 才编译进去；
  不加该 flag 的 exe 里没有 server、不监听端口、不写 lockfile。
- **工具与后端**：`version` / `windows` 是真正的进程内实现（直接读 app 的
  tag / title / HWND）；`tree` / `click` 目前由 app 进程**调用外部 `winapp ui`
  CLI**（`inspect` / `invoke`，用 `-w <hwnd>` 精确指向本窗口）完成，不是
  in-process UIA。这是刻意的混合路线：先复用成熟 UIA 实现，避免手写 COM pattern
  provider 的 ABI 风险。
- **in-process UIA 实验**：`tree-inproc` 走进程内 UIA（DispatcherQueue 投递到 UI 线程，
  AutomationProperties + VisualTreeHelper），目前只能读出 root 节点——
  `VisualTreeHelper.GetChildrenCount` 有未解 ABI 坑，见 AGENTS.md 的 ABI 红线与高频坑清单。
  这是实验工具，正式用途请用 `tree`。
- 传输：loopback HTTP（127.0.0.1）+ bearer token，lockfile 在 `%TEMP%`。
