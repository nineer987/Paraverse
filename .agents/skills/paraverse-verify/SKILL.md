---
name: paraverse-verify
description: >-
  Runs Paraverse automated quality gates (dotnet build/test, Godot 4.8 headless
  import check, and smoke_test.tscn screenshot verification). Use after any
  change to C# simulation code, data/*.json tables, SimBridge, GDScript,
  scenes, shaders, or assets before marking work done or committing.
---

# Paraverse 自动化验收门禁工作流

所有工程改动在提交或宣称完成前，必须按改动级别通过统一验证脚本 `tools/verify.ps1`。

## 1. 选择门禁级别
- **Level `Sim`（L1）**：仅改动 `src/Paraverse.Sim/`、`tests/` 或 `data/*.json`。
- **Level `Full`（L2 / L3）**：改动了 `src/Bridge/SimBridge.cs`、`scripts/`、`scenes/`、`assets/`、`project.godot`、`Paraverse.csproj` 或阶段里程碑收尾。

## 2. 执行命令（PowerShell）
- L1 仿真校验：
  ```powershell
  .\tools\verify.ps1 -Level Sim
  ```
- L2 全量校验（含 Godot 4.8 无头导入 + 实景双视角冒烟截图）：
  ```powershell
  .\tools\verify.ps1 -Level Full
  ```
> `tools/verify.ps1` 会自动探测本机 Godot 4.8 Console 路径（优先顺序：`-GodotExe` → `$env:GODOT_EXE` → `tools/local.env.ps1` → `PATH` → 常见安装目录扫描）。

## 3. 验收判据（必须全部满足）
1. **构建与单测**：`dotnet build Paraverse.sln` 0 错误；`dotnet test Paraverse.sln` 全部通过（无跳过、无失败）。
2. **Godot 4.8 无头导入校验（Full）**：无脚本语法错误、无 C# 加载失败、无缺失资源或着色器编译错误。
3. **冒烟实景运行（Full）**：`res://tools/smoke_test.tscn` 正常退出（退出码 `0`），日志输出 `SimTime > 0`、`Planets > 0`、`Fleets > 0`。
4. **视觉目视验收（Full）**：使用 `read_file` 查看生成的两张截图：
   - `build/smoke/overview.png`（星系全景、星空/星云、行星与轨道线、空间站、HUD 顶栏/右栏/底栏无重叠乱码）
   - `build/smoke/fleet.png`（近距舰队前/中/后排编队、舰首朝向一致、无穿模或全黑剪影）
5. 若任一步失败，必须定位并修复后再重新执行验证，**严禁跳过或口头宣称通过**。
