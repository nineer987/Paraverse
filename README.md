# 侧位宇宙（Paraverse）

一款纯单机 **3D 星际舰队战略 × 轻 4X 征服游戏**，基于 **Godot 4.8-stable (.NET)** 构建，采用 **C# 核心仿真层 + GDScript 3D 表现/UI 层 + JSON 数据驱动** 混合架构。

## 核心体验
- **空间站基地成长 & 自动化采矿**：无冗长倒计时，支持随时暂停（Active Pause）与 `0.5x / 1x / 2x / 4x` 变速。
- **多舰队大面积分布对抗**：全 3D 自由镜头，宏观舰队级指挥，接战后各舰按 **前排 / 中排 / 后排** 自动协同作战。
- **深度舰船分级与克制**：7 级作战舰种（战机、护航艇、护卫舰、驱逐舰、巡洋舰、战列巡洋舰、航母）+ 工程采矿舰；实弹物理装甲与能量护盾双维攻防。
- **零抽卡蓝图收集与星域扩张**：击败海盗、探索遗迹、推进三分支科技树解锁新舰船与稀有武器；通过前哨曲率信标与超空间航道占领恒星系与星球。

## 目录结构（策划区与工作区物理分离）
```text
Paraverse/
├── AGENTS.md                  # 常驻精简协作守则（双区边界与验收红线）
├── .agents/skills/            # Antigravity 项目专属按需技能（策划/接力/验收/资产）
├── design/                    # 【策划区】GDD 总纲、讨论提案、已定稿子系统细案、开发交接卡
├── docs/                      # 【工程文档】STATUS 实时账本、CONTRACTS 接口契约、WORKFLOW 规范、ASSET_CATALOG、ADR
├── project.godot              # Godot 4.8 (.NET) 工程配置
├── Paraverse.sln / .csproj    # Godot C# 主解决方案
├── data/                      # 数据驱动配置表（ships / weapons / tech_tree / buildings）
├── src/
│   ├── Paraverse.Sim/         # 纯 C# 核心仿真与规则库（零 Godot 场景依赖）
│   └── Bridge/SimBridge.cs    # Godot Autoload 跨语言桥接单例
├── scenes/                    # Godot 3D 场景与 UI 场景
├── scripts/                   # GDScript 3D 镜头、星系表现与科幻 HUD 脚本
├── assets/                    # 运行时 3D 模型、行星贴图、着色器、UI 主题与音效（原始下载包隔离于 assets/packs/）
├── tests/Paraverse.Sim.Tests/ # xUnit 自动化单元测试
└── tools/                     # verify.ps1 一键门禁验收、smoke_test 冒烟截图、fetch_assets.py 资产拉取
```

## 快速构建与自动化验收

### 1. 纯 C# 仿真与数据完整性校验（L1 门禁）
```powershell
.\tools\verify.ps1 -Level Sim
```

### 2. 全量构建 + 单测 + Godot 4.8 无头导入 + 双视角冒烟截图（L2 门禁）
```powershell
.\tools\verify.ps1 -Level Full
```
> 脚本会自动查找本机 Godot 4.8 Console 可执行文件（也可在 `tools/local.env.ps1` 中指定自定义路径，该文件已加入 `.gitignore`）。冒烟截图输出至 `build/smoke/overview.png` 与 `build/smoke/fleet.png`。

### 3. 在 Godot 4.8 (.NET) 编辑器中打开与运行
使用 `Godot_v4.8-stable_mono_win64.exe` 导入并打开本目录的 `project.godot`，按 `F5` 运行主场景 `res://scenes/main.tscn`。

### 4. 操作说明（Phase 0 3D 星系原型）
- **鼠标右键拖拽**：自由旋转与俯仰 3D 镜头
- **鼠标中键拖拽 / WASD**：在黄道面平移镜头
- **鼠标滚轮**：平滑拉近（近距离检视舰队/空间站）与拉远（星系全景）
- **Space**：暂停 / 恢复仿真
- **`1` / `2` / `3` / `4`**：切换 `0.5x / 1x / 2x / 4x` 仿真倍速
- **`R`**：镜头复位至母星系全景
