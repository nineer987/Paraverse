# ADR-0002：Godot 4.8 `.uid` 跟踪策略与纯 C# 目录 `.gdignore` 隔离

- **状态**：已采纳
- **日期**：2026-12-30

## 背景
Godot 4.4+（含当前使用的 Godot 4.8）为项目内可识别脚本与资源生成 `.uid` 伴随文件以稳定场景/资源引用。但在未隔离的情况下，Godot 也会扫描 `src/Paraverse.Sim/` 和 `tests/` 并生成无意义的 `.cs.uid` 文件，污染纯 C# 库目录与 Git 提交记录。

## 决策
1. **Godot 侧保留并提交 `.uid`**：`src/Bridge/`、`scripts/`、`assets/`、`tools/` 下生成的 `.uid` 文件随对应源文件一起提交进 Git，避免场景引用断裂。
2. **纯 C# 侧使用 `.gdignore` 隔离**：在 `src/Paraverse.Sim/.gdignore` 与 `tests/.gdignore` 放置空标记文件，阻止 Godot 资源扫描器索引这两个目录，并清除其中已产生的 `.cs.uid`。
3. **MSBuild 不受影响**：`Paraverse.csproj` 已通过 `<Compile Remove>` 排除两目录并通过 `<ProjectReference>` 引用 `Paraverse.Sim`，`.gdignore` 仅对 Godot 编辑器生效，不影响 `dotnet build` / `dotnet test`。
