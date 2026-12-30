---
description: 《侧位宇宙》（Paraverse）常驻精简守则：策划区/工作区双区隔离、四层架构边界、验证门禁与接力规则。
---

# 《侧位宇宙》（Paraverse）项目常驻守则

引擎与技术栈：**Godot 4.8-stable (.NET / Mono)** + **.NET 10.0** + **C# 核心仿真 / GDScript 3D 表现 / JSON 数据驱动**。完整手册按需查 [docs/WORKFLOW.md](docs/WORKFLOW.md)。

## 1. 先判定会话模式（双区严格隔离）
- **策划区模式（`design/`）**：当用户讨论玩法、舰船/武器/科技/星图/海盗/数值/UI 信息架构或明确说进入策划区时，**只读写 `design/`**（定稿登记可同步 `docs/STATUS.md`），**严禁改写任何代码、JSON 数据表、场景或工程配置**；未拍板构想一律先落盘 `design/proposals/`，拍板后再合入 `design/GDD.md`、`design/systems/` 并输出 `design/handoffs/` 施工单。
- **工作区模式（`src/`、`scripts/`、`scenes/`、`data/`、`assets/`、`tests/`、`tools/`）**：只按 `design/GDD.md`、`design/systems/`、`design/handoffs/` 中**已定稿内容**施工，**严禁擅改未拍板的玩法设定**；遇实现冲突记入 `docs/STATUS.md` 待策划区拍板。

## 2. 新会话接力读取顺序
1. 先读 [docs/STATUS.md](docs/STATUS.md) 掌握当前 Phase、已知债项与下一步入口。
2. 策划区会话读 [design/GDD.md](design/GDD.md) 与相关 `design/proposals/`、`design/systems/`。
3. 工作区会话按需读目标 `design/handoffs/` 与 [docs/CONTRACTS.md](docs/CONTRACTS.md)。

## 3. 四层架构红线（单向依赖）
`data/*.json` → `src/Paraverse.Sim/` → `src/Bridge/SimBridge.cs` → `scripts/ & scenes/`
- **`src/Paraverse.Sim/`**：**零 `Godot.*` 引用**；20Hz 固定步长（`0.05s`）确定性仿真；禁止无种子 `Random`、`DateTime.Now` 或依赖帧率。
- **`src/Bridge/SimBridge.cs`**：只做契约胶水（命令/信号/只读快照），不写核心游戏规则；变更接口必同步更新 [docs/CONTRACTS.md](docs/CONTRACTS.md)。
- **`scripts/ & scenes/`**：只做 3D 表现、镜头、音频、输入与 HUD，禁止本地结算战斗/资源/建造逻辑或硬编码星系数值。
- **`data/*.json`**：静态参数唯一来源，字段 `camelCase`，枚举 `PascalCase`，ID 带 `snake_case` 前缀（`ship_/wpn_/tech_/bld_/sys_/pl_/flt_`）。

## 4. 空间坐标与资产红线
- 舰船/朝向实体局部坐标系锁定 **`+Z` 为舰首前向，`-Z` 为推进器尾向**，`+Y` 向上。
- 原始外部下载包一律放 `assets/packs/`（不入库）；精选并归一化后的运行时资产按 `<id>.glb` 等规范路径入库并登记于 [docs/ASSET_CATALOG.md](docs/ASSET_CATALOG.md)。

## 5. 验收门禁与单人 Git 规范
- 单人开发**直接提交 `main`**（不建临时分支），保持 `main` 常绿；里程碑完成打轻量 Tag（如 `phase-0-baseline`）。
- 修改纯 C# 仿真或 `data/*.json` 后必跑 `.\tools\verify.ps1 -Level Sim`；修改 `SimBridge`、GDScript、场景、Shader 或资产后必跑 `.\tools\verify.ps1 -Level Full` 并目视检查冒烟截图。
- **严禁跳过验收或伪造通过结果**；不得将 `.godot/`、`bin/`、`obj/`、`build/`、`assets/packs/`、`tools/local.env.ps1` 提交进 Git。

## 6. 会话收尾义务
- 工作区改动完成后，必须更新 [docs/STATUS.md](docs/STATUS.md) 的最新验收记录、进度与下一步入口，避免跨会话失焦。
- 严禁仅在对话中口头改设计或接口而不落盘对应文档。
