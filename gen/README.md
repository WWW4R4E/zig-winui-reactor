# gen 事实源分层

本目录四个 `controls.*.txt` 不是四份平行的真相，而是**三份人工决策 + 一份派生事实**。改任何东西前先在这里确认它归哪一层。

## 层级图

```
WinAppSDK 2.6.5.0 WinMD（Program Files）
  │  zig build graph
  ▼
docs/winmd-graph.json ─────────────────────┐
  │                                        │
  │  zig build gen-manifest-facts          │
  ├─────────────┬─────────────────┐        │
  │             │                 │        │
roster.txt  overrides.txt  zig-winui/all.zig  │
(编号)      (槽/shape/manual) (投影门禁)      │
controls.txt     │                 │         │
(决策)           │                 │         │
  └─────────────┴─────────────────┘         │
                │                            │
                ▼                            │
      gen/controls.facts.txt ◀───────────────┘
      (control / prop / manual)
                │
      ┌─────────┴─────────┐
      ▼                   ▼
zig build gen-controls  zig build gen-viewctx
      │                   │
      ▼                   ▼
generated_controls.zig  generated_viewctx*.zig
      │                   │
      └─────────┬─────────┘
                ▼
    @import("zig_winui").gen → COM 调用
```

## 文件角色

| 文件 | 维护者 | 装什么 | 谁读 |
| --- | --- | --- | --- |
| `controls.roster.txt` | 人 | 104 行纯 short 名，唯一决定 descriptor 编号 | `facts_main`（定名册） |
| `controls.txt` | 人 | 按控件归组的 15 种决策指令 + 26 行机器消费的 `# full-*` 注释 | `facts_main`（校验 short 在 roster 中）、`controls_main`（决策层）、`viewctx_main`（ctx DSL + `# full-*`） |
| `controls.overrides.txt` | 人 | `class-map` / `prop-order` / `prop-order-inherit` / `shape-override` / `manual-prop` | 仅 `facts_main`，严格校验 |
| `controls.facts.txt` | 生成器 | `control` / `prop` / `manual` | `controls_main` / `viewctx_main` / `style_keys_main`；`facts_main` 只写不读 |

`controls.facts.txt` 是生成物但**必须入库**：下游包直接 zig-fetch 本仓、不跑生成器；缺了它 descriptor 槽号会按元数据顺序重排。见 `.gitignore:43-53`。

## 指令归属

| 指令 | 声明处 | 消费生成器 | 影响 |
| --- | --- | --- | --- |
| `children` / `slot` / `items` / `activation` / `default_style` / `style` / `virtualization` | controls.txt | `controls_main` | descriptor 的孩子策略、子槽、激活方式、style DP、虚拟化表 |
| `manual-control` / `manual-value` / `manual-op` / `event` / `payload` / `required` / `key-field` / `order` / `field-alias` | controls.txt | `viewctx_main` | Config 字段、GeneratedEvent、payload、key、发射顺序 |
| `# full-fields` / `# full-child` / `# full-key` | controls.txt 注释 | `viewctx_main::parseCuratedVariants` | `XxxFullConfig` + `fillXxxStyle` |
| `class-map` / `prop-order` / `prop-order-inherit` / `shape-override` / `manual-prop` | controls.overrides.txt | `facts_main` | 类身份、属性槽号、跨控件继承展开、shape、manual 位 |
| `control` / `prop` / `manual` | controls.facts.txt | `controls_main` / `viewctx_main` | Prop 常量、setProp、枚举、字段类型 |

`facts_main.zig` 的 `decision_kinds` 数组只用于校验 `controls.txt` 里每个决策的 short 都在 roster 中（否则 `error.DecisionNotInRoster`），指令正文被丢弃。名册顺序与 descriptor 编号**只由 `controls.roster.txt` 决定**。

## 顺序契约

- `controls.roster.txt` 是唯一有序文件，顺序 = **WinMD 图谱里控件 class 的枚举序**（`docs/winmd-graph.json` 的 `types` 下标，由 `zig build graph` 从 pin 2.6.5.0 WinMD 稳定派生）。新增控件必须按这个序插入，否则决策行会报 `DecisionNotInRoster`。
- `controls.txt` 的控件块也按同一顺序排列（给人读的，生成器不依赖）；descriptor 编号不再绑定历史追加顺序。8 个纯编号扫描测试已删除；其余测试里的编号依赖全部改成 `@import("generated_controls.zig").Desc.*` 符号常量。`zig build test` 会验证重编号后无回归。
- `controls.txt` 按控件归组，**控件块之间可任意重排**；同一块内的行序必须保留——最后一个 `children` 生效，`slot` / `event` / `manual-value` / `manual-op` 按书写顺序发射。
- `zig build gen-check` 内含 `gen-check-reorder`：倒序重排控件块后重跑全部生成器，断言 facts / controls / viewctx / full / glue / forwarders 六份产物逐字节一致。
- `zig build gen-gaps` 生成 `docs/coverage-gaps.md`（生成物、`docs/` 被 gitignore）：按 roster 顺序列出每个控件的声明槽、manual 槽，并把未进槽的 `put` 属性分成三类——`vm.Style` 已可表达（不算缺口）、框架基类继承且设计上不做（不算缺口）、**Actionable gaps**（控件自身或直接基接口上有 `put`、无槽、也不在 Style 里，才是真缺口）。当前 37 条 actionable；另 4917 条 style-backed、3428 条 framework inherited。这是报告不是门禁。
- `controls.overrides.txt` 的 `prop-order` 靠显式槽号定序，与文件行序无关。
- `prop-order-inherit <接口全名> <属性名>...` 把一组属性槽展开到**所有**继承该接口的控件（沿 `extends` 链查 `interfaces`），无需逐控件写 `prop-order`。槽号自动接在每个控件已有槽位之后，避开显式槽；同一 token 已显式声明则跳过；指令按接口全名排序后应用，与文件行序无关。属性必须真实存在于该接口（`gir.propertyOn` 校验），否则 `BadOverrides`；接口必须在投影中，否则 `InterfaceNotInProjection`；指令没匹配到任何控件也报错。IShape 7 属性 × 6 控件曾用 6 行手写，换成 1 条指令后 7 份生成物逐字节一致。
- **`brush-prop-inherit <接口全名> <属性名>...`** 与上一条同构（继承链展开 + 槽号追加 + 同名校验 + 投影门禁），但把属性标为 `brush` shape：facts 写 `prop <short> <slot> <iface>.<prop> brush` + `manual <short> <slot>`；生成器自动产出 `?vm.Brush` Config 字段、`vm.brushValue()` 转换、`brushSetter(index, slot)` 查表；adapter 只需一次通用改造（`.generated` 分支按 brushSetter 表拦截 → `setBrushSlotProp` → 按 slot 去重写 BrushSite → `buildStyleXaml` 用查表到的 setter 名），此后每加一个 brush DP 只改清单、零改 adapter。当前 35 个：ICalendarView 34 + IComboBox.PlaceholderForeground。`brushValue` 在 view.zig，与 reconcile 的 Brush→Value 转换同构。
- 其余 `*-prop-inherit` 指令与上面两条**共用同一套 `InheritOrder` 展开**（`facts_main.zig` 的 `kind` 枚举：plain/brush/struct_/iref_bool/items_source/template；同 iface 多指令按 kind 稳定排序，槽号确定），只是 shape 与 wire 不同：`struct-prop-inherit`（typeRef 派生 thickness/corner_radius/font_weight/color，写 `prop ... struct <tag>`，生成 `structSetter` 表 + 每属性 thunk 直接 putOn）、`iref-bool-prop-inherit`（`iref_bool` + 生成 `putIrefBoolProp` + boxBool）、`items-source-prop-inherit`（`items_source`，`?[]const []const u8`，adapter `buildStringItemsVector` + 生成 `putItemsSource`）、`template-prop-inherit`（`template`，XAML 字符串经 `cachedStyle` + 生成 `putTemplate`）。四者的 adapter 都是一次通用改造、每加一个 DP 只改清单。单控件属性（如 Pivot.ItemsSource）用 `prop-order` + `shape-override` + `manual-prop` 三行，避免全族展开撞 `item_sources` 单槽。
- 第四轮收编：`element-ref-prop-inherit`（shape `element_ref`，elem 0x12）用 `ElementRefRegistry` 把元素名延迟绑定到 objects 表里的原生指针，零改 WinMD→DSL 管线；`command-prop-inherit` 再补 4 行 Command；两者都是末尾哨兵，槽纯追加。
- 带 shape 的 `*-prop-inherit` 遇到已显式声明的 token 不再丢弃：保留原槽号，把 inherit shape 合并进该槽（显式 `shape-override` / `manual-prop` 仍优先），不新增槽位也不新增 `manual` 位。`prop-order-inherit`（plain）仍是旧的"已声明则跳过"。这样同一接口在声明类自身与继承类上得到同一 shape（如 `IXamlUICommand.Command` / `IconSource`），旧的手写 shape 也无需再复制一份。
- 第三轮批量收编：`template-prop-inherit` 复用现有 `cachedStyle`（XAML 字符串→任意 object DP），零改 adapter/生成器，覆盖 transitions / `*Template` / `*Style` / Resources 约 202 个槽；`uri-prop-inherit`（`IControl.DefaultStyleResourceUri`，63 控件，复用 `createUri` + `uriSetter`/`putUri`）、`command-prop-inherit`（复用 `setCommandObject` + `commandSetter`）各加 1 个 shape。uri/command 在 `lessInherit` 里作为**末尾哨兵**排在所有 inherit 之后，保证槽纯追加、不漂移。
- **`selector-prop-inherit <接口全名> <属性名>...`** 是 `template` 的结构化版本：Config 字段为 `?vm.SelectorSpec`（`rules: []SelectorRule{token, template}` + `default_template`），`vm.toIRSelector` 转成 `ir.SelectorSpec`；adapter 用同一个 `cachedStyle` 预加载每个模板，并创建原生 `DataTemplateSelector` 聚合对象（外层实现 `IDataTemplateSelectorOverrides`，见 `src/winrt/selector_bridge.zig`）。匹配顺序：精确 token → 最长 `|`/0x1f 前缀 → `default_template` → NULL。已覆盖 `IContentPresenter.ContentTemplateSelector`、`IContentControl.ContentTemplateSelector`（8 个控件）、`IItemsControl.ItemTemplateSelector`（AutoSuggestBox / Pivot / ComboBox / FlipView / GridView 等）、`IExpander.HeaderTemplateSelector`、`INavigationView.MenuItemTemplateSelector`、`ITabView.TabItemTemplateSelector`、`ITreeView2.ItemTemplateSelector`。
- `gen/shape_spec.zig` 是 DSL shape 元信息的**单一事实源**：每个 shape 的指令名、facts token、Config 类型、Value 表达式、零值、wire、bridge 类别、排序哨兵、查表函数名只写一次；`facts_main` / `controls_main` / `viewctx_main` 的解析、门禁、排序、Config 生成、setter/putter 查表全部从这张表派生。新增同类 DP 不再需要手工同步 4 个枚举 + 6 个 switch。
- `facts_main.zig` 另有一道**接口投影门禁**：`prop-order` / `prop-order-inherit` / `brush-prop-inherit` / `struct-prop-inherit` / `iref-bool-prop-inherit` / `items-source-prop-inherit` / `template-prop-inherit` / `shape-override` / `manual-prop` / `slot` 里引用的每个接口，必须在 `../zig-winui/src/generated/all.zig` 里同时有 `IID_I<Short>` 和 `<Short>_Vtbl`，否则一次性列出缺失名并报 `error.InterfaceNotInProjection`。类全名的同类门禁见 `resolveClass` 的 `NotInProjection`。

## 缺口增补流程

1. `zig build gen-gaps` 看 `docs/coverage-gaps.md`，确认缺口属于哪一类：缺控件 / 缺投影 / 缺 prop slot / 缺声明式表达 / Config 类型。
2. 缺控件：按 WinMD 序往 `controls.roster.txt` 插一行，再在 `controls.txt` 写它的决策块；漏 roster 会报 `DecisionNotInRoster`。
3. 缺接口投影：在 zig-winui `all.zig` 补 `IID_I<Short>` / `<Short>_Vtbl`，门禁报 `InterfaceNotInProjection` 时一次性列全。
4. 缺 prop slot：改 `controls.overrides.txt` 的 `prop-order`（显式槽号，与行序无关），再改 `controls.txt` 的 `order` / `manual-value`。
5. 按序重生成：`gen-manifest-facts` → `gen-controls` → `gen-viewctx` → `gen-forwarders` → `gen-api`。
6. 验收：`zig build` → `zig build gen-check` → `zig build test --summary all` → `zig build gen-gaps`；影响下游 API 时再到 `../zig-winui-gallery` 跑 `zig build` 跨仓编译验证（只编译，不前台启动 GUI）。
7. **禁止硬编码 descriptor 数字**：本仓与下游都用 `Desc.<name>` 符号常量；枚举型 Config 字段传 `.variant` 而非整数字面量。重编号曾让 gallery 写死的 `16` 从 `HyperlinkButton` 变成 `CommandBar`，运行时 union 字段错位 panic。
8. 详细的症状→事实源对照表和踩坑记录见 `.agents/skills/zigwinui-reactor-gap-fill/SKILL.md`（本地 skill，不入库）。

## 缺口补齐路线图

`gen-gaps` 的 37 条 actionable 行塌缩成更少唯一属性（机械 + content-safe + brush + struct/iref/item/template/uri/command/font_family/icon + 大批量 template 收编 + child slot 报告修正后，从 456 降下来）；重复来自共享基类：`IControl.*` 5 个 × 30 控件、`IFrameworkElement.*` 3 个 × 9、`IContentControl.*` 4 个 × 8。按可表达性分桶：

- **共享基类桶**（12 唯一 / 209 行）：`IControl` / `IFrameworkElement` / `IContentControl`，只在 Style 或统一 slot 补一次，不按控件重复加。`IControlProtected.DefaultStyleKey` 是自定义控件用属性，设计上不暴露。
- **机械桶（已全部落地）**：bool / flag / number / text / 真 enum，62 唯一 / 86 行，Actionable 456 → 370。
- **content-safe 桶（已落地）**：`elem 0x1c` 的 28 个唯一属性中 22 个是装箱字符串写 Object 属性（Tag / DataContext / Content / CommandParameter 等），可用 DSL 展开，53 行，370 → 317。剩余 6 个（DefaultStyleKey / ItemsSource / ItemTemplate / TabItemsSource）需 wire bridge。
- **manual 桶（已全部落地）**：struct 13（elem 0x11，`struct-prop-inherit`，typeRef 派生 thickness/corner_radius/font_weight/color，生成 `structSetter` 表 + thunk 直接 putOn）、iref_bool 2（`iref-bool-prop-inherit`，生成 `putIrefBoolProp` + boxBool）、items_source 3 + template 2（`items-source-prop-inherit` / `template-prop-inherit`，生成查表 + adapter 通用 helper）。第四轮：`command-prop-inherit` 补 4 行 Command（ToggleSplitButton/StandardUICommand/InfoBar.CloseButton/TabView.AddTabButton）；`element-ref-prop-inherit`（elem 0x12，shape `element_ref`，复用 RelativeRegistry 的名解析 + objects 表，adapter ElementRefRegistry 延迟绑定后经 `putElementRef` 传原生指针）补 18 行元素引用（XamlRoot/PlacementTarget/TransportControls 等），Actionable 109 → 87。
- 第五轮：`IControl.Template` 用 `root-template-prop-inherit`（哨兵版 template，token 仍是 `template` 复用 `templateSetter`/`putTemplate`，kind=`root_template` 排末尾纯追加，历史槽零漂移）暴露，adapter 在 `setTemplateSlotProp` 里按属性名 `Template` 打一次告警 `warnControlTemplateOnce`（提示替换可视树后需自行提供 ContentPresenter/ItemsPresenter）；Actionable 87 → 57。第六轮：`template-prop-inherit` 再收 `IFlyoutBase2.SystemBackdrop`（3 控件）、`IItemsControl.ItemContainerStyle`（6 控件）、`IGeometry.Transform`（GeometryGroup），Actionable 57 → 51；`IXamlCompositionBrushBaseProtected.CompositionBrush` 仍留作手写 COM 桥。
- 第七轮（gallery 页面驱动）：`IFontIcon.FontFamily` / `IFontIcon.FontWeight` 分别用 `font-family-prop-inherit` / `struct-prop-inherit` 补槽，`FontIconConfig` 得到 `?[]const u8` / `?u16` 两个真字段，adapter 经 `putFontFamily` / `structSetter` 写 `IFontIcon`。`XamlUICommand` 的 `icon_source` / `command` 经 shape 合并进显式槽后已能转发；新增 `keyboard_accelerators`（wire `accelerators` → `Value.command_accelerators`，adapter `setCommandAccelerators` 挂 `IXamlUICommand.KeyboardAccelerators`）与 `on_execute`（`xaml_ui_command_execute` typed-piid 事件，复用 `XamlUiCommandExecuteHandler` 注册 `ExecuteRequested`）；`command` 槽在 adapter 改走 `setXamlUICommandObjectCommand`（`put_Command`）。`RelativePanel.AlignVerticalCenterWith` 作为 `View.Style` 附着属性 + `RelativeRegistry.Kind.align_vertical_center_with` 延迟绑定（同 `RightOf` / `AlignHorizontalCenterWith`）。`ContextFlyout` 公开入口为 `View.withContextFlyout` / `ctx.contextFlyoutAttach`。
- **剩余 37 行按设计不暴露或 ROI 不足**：DefaultStyleKey 30（boxed TypeName 需新 bridge、reactor 无自定义控件子类、protected DP 构造后设置等于 restyle）、各种 `*TemplateSelector`/`*StyleSelector` 6（ItemContainerStyleSelector 4 + GroupStyleSelector 2，需各自的 Overrides 桥）、CompositionBrush 1（`Microsoft.UI.Composition.CompositionBrush` 不是 XAML 对象，XamlReader 造不出；且 `IXamlCompositionBrushBaseProtected` 只对自定义 brush 子类有意义）。此前 SystemBackdrop 3 / ItemContainerStyle 2 / Transform 1 已用 `template-prop-inherit`（IFlyoutBase2 / IItemsControl / IGeometry）关闭，DataTemplateSelector 家族 14 行已由 `selector-prop-inherit` 原生选择器桥关闭。
- **历史手工重复（已收编）**：97 行手写 `prop-order` 里的 18 个跨控件重复 token（StrokeThickness / Language / IsCompact / Placement / IsThreeState）改由 DSL 展开；其中 11 个槽在末尾、产物 byte-identical，7 个槽交错、槽号重排但功能等价（descriptor 已符号化，调用方透明）。另 3 个 `IListViewBase` 属性因 `manual-prop` 有专门 wire，不收编以免扩散死槽。
- **content 桶**（25 唯一 / 62 行）：`ELEMENT_TYPE_OBJECT`，看着像标量实为对象引用（`CommandParameter` / `SelectedItem` / `ItemTemplate` / `ItemsSource`），不算机械。
- **struct 桶**（13 唯一 / 13 行）：Thickness / CornerRadius / FontWeight / Color，需显式映射到现有 `Style` 字段（`margin` / `corner_radius` 等），不算纯机械。
- **对象值桶**（135 唯一 / 176 行）：模板、画刷、Style、Command、IconSource，要逐项设计声明式表达，按需手写，不批量。

`coverage_gaps.py` 已加严格 Style 别名表（`HorizontalAlignment→h_align` / `VerticalAlignment→v_align` / `Name→element_name` / `Style→apply_style`），actionable 从 624 降到 588。只认这 4 个别名，`TodayFontWeight` / `BlackoutBackground` 这类是不同属性，不能模糊匹配。

分阶段：

0. 修报告分类器的 Style 别名表，重生成确认 actionable 下降（仅报告，不动清单）。
1. 圈定第一批范围：标量桶里 gallery 实际用到、且 `typeRef` 能解析出 enum 成员的属性。
2. 按 skill 串行改清单并重生成，每批 10-20 个属性，逐批 `gen-check` + `test`，禁止并行改同一批 manifest。
3. 对象值桶挑 1-2 个做 pilot，真机验证后再决定是否规模化。
4. 报告回写：把"故意不做"的类别显式标注，缺口降到有意义规模。

## 三处必须整体迁移的耦合

1. **两个 slot 空间**：`controls.txt` 的 `slot <短名> <n> <name> <iface>:<method>` 是**子槽**空间；`controls.overrides.txt` 的 `prop-order <短名> <n>:<接口属性>` 是**属性槽**空间。同名不同义。
2. **三套 manual**：facts 的 `manual <短名> <槽>`；overrides 的 `manual-prop`；controls.txt 的 `manual-control` / `manual-value` / `manual-op`。前两者产生事实层的 manual 位，第三者接住它并决定 Config 字段。三处必须配对。`manual-op` 用于非 DP 的操作型字段：槽号从保留命名空间自动分配，并生成 `ManualOp.<控件>.<字段>` 常量，不会与真实 DP 槽冲突。
3. **shape ↔ wire**：overrides 的 `shape-override` 决定 facts 的 shape token，controls.txt 的 `manual-value` 的 wire 可以故意与之不同（如 ToggleButton.IsChecked：shape `flag`，wire `opt_bool`）。
4. **属性槽号不能撞**：`prop-order-inherit` 追加的继承属性按「显式 `prop-order` 最大值 + 1」分配槽号，不得与 `controls.txt` 的 `manual-value` 显式槽号重叠；撞号时后者会被 `viewctx_main.zig` 静默丢弃。现在撞号会直接报 `ManualValueSlotCollision`，改清单即可（`manual-value` 的槽号必须是事实层里该属性真实的 `manual` 槽号）。

## `# full-*` 注释契约

`gen/viewctx_main.zig::parseCuratedVariants`（:997-1024）从原始文本里读 `# full-fields` / `# full-child` / `# full-key` 三种注释行，生成 `generated_viewctx_full.zig` 里的 `XxxFullConfig`。其余解析器都跳过 `#` 行。这 26 行是机器输入，不是普通注释。

## 与上游 zig-winui 的关系

`build.zig:15-16` 显式传 `-Dfact-projection=../zig-winui/src/generated/all.zig`。`facts_main.zig::resolveClass` 用它校验每个控件的类全名在 zig-winui 投影中存在，否则报 `NotInProjection`；`collectMissingInterfaces` 校验清单引用的接口也存在于投影，否则报 `InterfaceNotInProjection`。两仓 WinAppSDK 必须同 pin 2.6.5.0。

方向是单向的：zig-winui 提供 COM 绑定，reactor 只消费（`generated_controls.zig` 的 `setProp` 生成出来就是 `putOn(obj, &gen.IID_xxx, gen.Ixxx_Vtbl, "put_Prop", value)`）。

完整的数据流与职责说明见 `docs/overview/06-zig-winui-layer-plan.md`、`docs/generator/15-generators.md`、`docs/generator/31-controls-fact-exceptions.md`。
