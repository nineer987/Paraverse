# 《侧位宇宙》（Paraverse）长期开发工作规范手册

本手册沉淀《侧位宇宙》的完整协作规范，供按需查阅；每次会话自动加载的常驻守则精简保存在根目录 [AGENTS.md](../AGENTS.md)。

---

## 1. 双区隔离模式：策划区 vs 工作区

为避免长周期项目在跨会话迭代时“边聊设定边乱改代码”导致架构失焦，本项目从目录到会话流程划分为两个明确区域：

| 维度 | 策划区（Design Zone） | 工作区（Engineering Workspace） |
| :--- | :--- | :--- |
| **专属目录** | `design/`（含 `GDD.md`、`proposals/`、`systems/`、`handoffs/`） | `src/`、`scripts/`、`scenes/`、`data/`、`assets/`、`tests/`、`tools/` |
| **核心活动** | 玩法推演、舰船/武器/科技/星图/数值设计、手感与 UI 信息架构讨论、版本路线规划 | 按定稿编写 C#/GDScript、维护 JSON 表、搭建场景、导入资产、写单测与验收 |
| **读写边界** | **只读写 `design/`**（定稿登记可更新 `docs/STATUS.md`），**严禁改代码或工程文件** | 严格照 `design/GDD.md`、`design/systems/`、`design/handoffs/` 施工，**严禁擅改未定稿玩法设定** |
| **反向反馈** | — | 实现中若发现设计冲突或数值不合理，记入 `docs/STATUS.md`「待策划区拍板项」，回到策划区确认 |

### 典型迭代闭环
`策划区 proposals/ 讨论` → `作者拍板` → `合入 design/GDD.md & design/systems/` → `产出 design/handoffs/ 施工卡` → `工作区按卡施工` → `跑 tools/verify.ps1 门禁` → `更新 docs/STATUS.md & 提交 main`

---

## 2. 架构分层与代码边界

```text
data/*.json ──► src/Paraverse.Sim (纯 C# 20Hz 确定性核，零 Godot 依赖)
                       │
                       ▼
           src/Bridge/SimBridge.cs (Godot Autoload 跨语言契约)
                       │  命令方法 / 信号 / 只读快照
                       ▼
      scripts/ & scenes/ (GDScript 3D 表现、镜头、HUD、音频)
```

### 红线清单
1. **`src/Paraverse.Sim/`**：严禁引用 `Godot.*`；严禁使用无种子 `Random`、`DateTime.Now` 或依赖渲染帧率；所有核心演算通过 `SimulationClock.FixedDeltaSec = 0.05s`（20Hz）推进。
2. **`src/Bridge/SimBridge.cs`**：只做胶水与契约转换，禁止堆砌游戏规则；所有公共接口与快照键登记在 [CONTRACTS.md](CONTRACTS.md)。
3. **`scripts/` & `scenes/`**：只做表现、镜头、音频、输入采集与 UI 渲染；严禁本地结算伤害、资源产出、倒计时或硬编码仿真参数。
4. **`data/*.json`**：静态数值与图鉴的唯一来源，枚举统一 `PascalCase`，ID 统一 `snake_case` 前缀。

---

## 3. 质量门禁与验收标准（Definition of Done）

统一入口脚本：[tools/verify.ps1](../tools/verify.ps1)（自动识别本机 Godot 4.8 Console 路径，无需手动配环境变量）。

| 门禁级别 | 触发范围 | 执行命令 | 通过条件 |
| :--- | :--- | :--- | :--- |
| **L0 文档** | 仅修改 `design/` 或 `docs/` | 人工/脚本核对链接与口径 | 无断链，状态标签准确 |
| **L1 仿真** | 修改 `src/Paraverse.Sim/` 或 `data/*.json` | `.\tools\verify.ps1 -Level Sim` | `dotnet build` 0 错误；`dotnet test` 100% 通过；新规则有对应单测 |
| **L2 全量** | 修改 `SimBridge.cs`、`scripts/`、`scenes/`、`assets/`、`project.godot` | `.\tools\verify.ps1 -Level Full` | L1 全部通过 + Godot 4.8 无头导入无错 + `tools/smoke_test.tscn` 退出码 `0` + 人工目视审查 `build/smoke/overview.png` 与 `fleet.png` |
| **L3 里程碑** | 阶段（Phase）收尾 | L2 全部通过 + 更新 `docs/STATUS.md` | 工作区干净，提交 `main` 并打里程碑 Tag（如 `phase-1-combat`） |

---

## 4. 单人 Git 工作流（GitHub：`nineer987`）

- **直推 `main`，不开临时分支**：单人长期精修追求低心智负担与 `main` 常绿；每次完成一个通过对应门禁的小模块即提交。
- **提交信息规范（Conventional Commits）**：
  - `feat(sim|bridge|view|ui|data): ...`（新功能）
  - `fix(sim|bridge|view|ui|data): ...`（修复）
  - `refactor(...): ...`（重构）
  - `assets(...): ...`（资产引入/替换）
  - `design(...): ...`（策划区定稿/提案）
  - `docs(...): ...`（文档/状态账本/ADR）
  - `chore(...): ...`（工具链、脚本、忽略规则）
- **仓库卫生**：
  - `.godot/`、`bin/`、`obj/`、`build/`、`assets/packs/`、`tools/local.env.ps1` 永不入库。
  - Godot 侧（`src/Bridge/`、`scripts/`、`assets/shaders/`、`tools/`）的 `.uid` 随源文件一起提交；纯 C# 目录 `src/Paraverse.Sim/` 与 `tests/` 通过 `.gdignore` 阻止生成无用 `.cs.uid`。
- **里程碑 Tag**：每个 Phase 完成后打语义化轻量 Tag（如 `phase-0-baseline`、`phase-1-combat`），便于回退与版本对比。

---

## 5. 资产管线规范摘要

完整目录映射与许可证清单见 [ASSET_CATALOG.md](ASSET_CATALOG.md)，核心原则：
1. **原始包与运行时资产分离**：下载解压的原始包统一放 `assets/packs/`（已 gitignore）；挑选并归一化后的资产再放入运行时目录（如 `assets/models/ships/<ship_id>.glb`）。
2. **统一 `+Z` 舰首前向与原点居中**：所有舰船模型必须舰首朝 `+Z`、尾焰朝 `-Z`、几何中心对齐原点，尺度按 1 单位级归一化后由 `ships.json` 的 `visualScale` 控制舰级差异。
3. **Graceful Fallback**：缺失外部资产时自动回退至 `ShipMeshFactory` 程序化模型，确保仓库随时开箱可跑。
4. **合规登记**：只收 CC0 / CC-BY / MIT / BSD 资产，入库同步更新 `ASSET_CATALOG.md` 与署名模板。
