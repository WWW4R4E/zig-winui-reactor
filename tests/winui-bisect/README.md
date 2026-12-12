# C++/WinRT host + Zig DLL 差分定位夹具

## 用途

定位「Zig 侧创建/操作 WinUI 对象时崩溃或行为不对」这类问题。基线是一个已知正常的 C++/WinRT host；把其中每个 WinUI 操作做成可切换项，开关打开时改由 `zigdll/src/swaps.zig` 的导出函数执行。每次只开一项或按位掩码开一组，做单变量对照与二分。

## 原理

C++/WinRT 投影是正确参考实现，Zig 手写 COM 调用是待查对象。`cpp/main.cpp` 里每个操作都有 `SWAP_BIT(n)` / `SWAP_<NAME>` 开关；`zigdll/src/swaps.zig` 提供对应的 `zig_*` 导出。

新增被测操作：在 `main.cpp` 加一个 swap 分支、在 `swaps.zig` 加一个导出函数、更新下面的位表和 `make-variants.ps1` 的变体表。

## 目录

```
tests/winui-bisect/
  README.md
  cppwinrt.rsp            C++/WinRT 生成头配方（路径按本机修改，产物不入库）
  cpp/main.cpp            可切换的 C++ host（SWAP_MASK 位掩码）
  cpp/build.bat           C++ 构建；TT_GEN / TT_FOUNDATION / TT_VCVARS 可覆盖路径
  zigdll/build.zig        Zig DLL 构建
  zigdll/build.zig.zon    依赖（zig_winui / zig_winrt / win32，固定 commit）
  zigdll/src/swaps.zig    通用 WinRT 操作 + 各替换函数
  run.ps1                 构建并跑 N 次，输出 CRASH / MARKED 判据
  make-variants.ps1       构建全部具名变体到 variants/
```

## 前置条件

- Windows 10+，VS 2022 C++ workload，`vcvarsall.bat x64`
- WinAppSDK 2.7.0 NuGet 包：`microsoft.windowsappsdk.foundation` / `.winui` / `.interactiveexperiences`
- `cppwinrt.exe`（在 `microsoft.windows.cppwinrt` NuGet 包里）
- Zig 0.17+
- PowerShell 7 / Windows PowerShell

## 生成 C++ 头（不入库）

`cppwinrt.rsp` 里的路径是生成时的本机快照，按需改成自己的路径，并把 `-output` 指向本目录的 `generated`：

```
cppwinrt.exe @tests/winui-bisect/cppwinrt.rsp
```

产物约 80 MB，不要提交。也可以设 `TT_GEN` 指向已有的生成目录，跳过这一步。

## 构建与运行

```powershell
cd tests/winui-bisect
./run.ps1 -Tag base                        # 全 C++ 基线
./run.ps1 -Tag all -Mask 511 -Runs 5       # 全部替换
./make-variants.ps1                        # 构建全部具名变体
```

`run.ps1` 用成功标记判据（默认 `[cpp] UI ready`，可用 `-Marker` 覆盖）。它不能替代真机鼠标点击——若崩溃只在真实交互路径复现，自动启动会假阴性。

## SWAP_MASK 位表

| bit | 值 | 替换的 C++ 操作 | Zig 导出 |
|---|---|---|---|
| 0 | 1 | `init_apartment(MTA)` | `zig_coinitialize_sta`（STA） |
| 1 | 2 | 资源字典合并 | `zig_merge_resources` |
| 2 | 4 | `Window w{}` | `zig_create_window` |
| 3 | 8 | `StackPanel panel` | `zig_create_panel_activation` |
| 4 | 16 | `Button button` | `zig_create_button` |
| 5 | 32 | `button.Content(...)` | `zig_set_button_content` |
| 6 | 64 | `panel.Children().Append(button)` | `zig_append_child` |
| 7 | 128 | `w.Content(panel)` | `zig_set_content` |
| 8 | 256 | `w.Activate()` | `zig_activate` |

`make-variants.ps1` 另生成 `halfA`(31) / `halfB`(480) / `all`(511) 用于二分。

## 判据与陷阱

- `CRASH`：进程在等待后已消失；`MARKED`：日志出现 `-Marker` 指定的标记。只有 `MARKED=N/N` 时结果才有效。
- **触发方式**：若崩溃只在真实交互路径复现，自动启动会假阴性；定位阶段用真机交互。
- **进程纪律**：只按 PID 杀自己启动的进程，禁止按进程名批量杀。
- 二进制哈希每次构建都不同（PE 时间戳/PDB 路径），要确认某个 exe 实际启用了哪些分支，应在二进制里搜对应的 `[cpp] ...` 日志字符串。
