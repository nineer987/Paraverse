# 《侧位宇宙》（Paraverse）项目状态账本（STATUS）

> **跨会话接力唯一入口** · 请控制在 120 行以内，只记当前状态与下一步，不写冗长日志。  
> **最后更新**：2026-12-30  
> **GitHub 账号**：`nineer987`（单人直推 `main`，不建临时分支）

---

## 1. 当前阶段与技术基线
- **当前阶段**：Phase 0 地基已完成，长期研发工作流与双区（策划区 / 工作区）体系已建立，待进入 Phase 1。
- **引擎与工具链**：Godot `4.8-stable (.NET / Mono)` + `.NET 10.0`（本机 SDK 10.0.101 / 8.0.425）。
- **核心架构**：`data/*.json` → `src/Paraverse.Sim`（纯 C# 20Hz 确定性核）→ `src/Bridge/SimBridge.cs`（Autoload 契约）→ `scripts/ & scenes/`（GDScript 3D 表现/UI）。

---

## 2. 里程碑进度
| 里程碑 | 状态 | 交付摘要 |
| :--- | :--- | :--- |
| **Phase 0：工程骨架与 3D 星系原型** | `已完成` | 纯 C# 仿真时钟/双维伤害公式/星系世界骨架、4 张 JSON 表、6 个 xUnit 单测、3D 自由轨道镜头、程序化舰船/空间站/行星、科幻 HUD、自动冒烟截图脚本 |
| **Workflow：长期规范与双区体系** | `已完成` | 划分 `design/` 策划区与工程工作区；落盘 `AGENTS.md`、4 个按需技能、`docs/` 工程文档与 ADR、`tools/verify.ps1` 自动门禁；升级对齐 Godot 4.8 |
| **Phase 1：待策划区确认后启动** | `未开始` | 建议首个工程提交先清理下方 Phase 0 残留耦合，再按 `design/handoffs/` 推进核心玩法 |

---

## 3. 待策划区拍板项（Design Zone Backlog）
- [ ] **`EnergyResist` 上限口径**：`design/GDD.md` 写 `0.75`，当前 C# 代码为 `0.85`（现有舰船最高 `0.35`），需拍板最终值。
- [ ] **Phase 1 玩法范围细化**：在 `design/proposals/` 中敲定 Phase 1 首批玩法（如舰队自由点选调度、采矿循环或前中后排实时接战）并产出 `design/handoffs/HO-0001-*.md`。

---

## 4. Phase 0 已知工程待还债项（建议作为 Phase 1 首个重构提交）
- [ ] **拆分 `SimBridge` 静/动态快照**：当前 `SystemView._sync_transforms` 在 20Hz 每次 `SimUpdated` 全量重建含静态元数据的 `Dictionary`，需拆为「静态初始化快照 + 轻量位姿/状态快照」。
- [ ] **迁移小行星带魔法数值**：`scripts/system_view.gd` 中 `_build_asteroid_belt(66.0, 74.0, 260)` 需迁回 C# `StarSystemState` / JSON。
- [ ] **收紧倍速与 JSON 枚举口径**：`SimulationClock.SetTimeScale` 对齐 `AllowedTimeScales` 约束；`GameDataLoader` 枚举策略显式对齐 `PascalCase`。

---

## 5. 最新验收记录
- **验证时间**：2026-12-30
- **验证命令**：`.\tools\verify.ps1 -Level Full`
- **结果**：**PASS**（`dotnet build` 0 警告 0 错误 / `.NET 10.0`；`dotnet test` 6/6 通过；Godot `4.8.stable.mono.official.6b1d9928d` 无头导入 0 错误；`smoke_test.tscn` 双视角截图 `overview.png` & `fleet.png` 目视验收通过）。

---

## 6. 下一步入口
- **若新会话目标是讨论玩法/舰船/科技/星图/数值设计** → 进入**策划区**，读 `design/README.md` 与 `design/GDD.md`，在 `design/proposals/` 建立提案。
- **若新会话目标是写代码/重构/推进 Phase 1** → 进入**工作区**，先检查 `design/handoffs/` 是否有已拍板交接卡，或直接推进第 4 节的 Phase 1 首个工程重构项。
- **GitHub 远端同步**：待确认远端仓库名后执行 `git remote add origin https://github.com/nineer987/<RepoName>.git` 并推送 `main` 与标签。
