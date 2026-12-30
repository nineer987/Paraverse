# 开发交接卡（Design-to-Dev Handoff）：<功能名称>

- **交接单号**：`HO-0001`
- **对应里程碑**：`Phase X`
- **来源设计文档**：`design/GDD.md`、`design/systems/<module>.md`
- **状态**：`待开发`（可选：`待开发` | `开发中` | `已验收`）

---

## 1. 本次要实现什么（Scope In）
- [ ] 功能点 1
- [ ] 功能点 2

## 2. 本次明确不做（Scope Out）
- 防止工作区顺手过度扩展范围。

## 3. 架构分层落点建议
- **`data/*.json`**：需新增/修改哪些表与字段？
- **`src/Paraverse.Sim/`**：需新增/修改哪些纯 C# 状态、公式与单测？
- **`src/Bridge/SimBridge.cs`**：需新增/修改哪些命令、信号或快照键？（同步更新 `docs/CONTRACTS.md`）
- **`scripts/ & scenes/`**：需新增/修改哪些 3D 表现、交互或 HUD？

## 4. 验收标准（Definition of Done）
- 单元测试覆盖场景：...
- 实景/截图验收要点：...
- 必跑门禁：`.\tools\verify.ps1 -Level <Sim|Full>`
