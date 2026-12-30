---
name: paraverse-asset-import
description: >-
  Guides importing, normalizing, registering, and verifying external CC0/CC-BY
  3D models, planet textures, icons, and audio assets for Paraverse. Use when
  fetching asset packs or replacing procedural placeholder meshes/textures.
---

# Paraverse 资产导入与替换工作流

用于引入 Quaternius / Kenney / Solar System Scope / game-icons.net 等外部开源资产并无缝替换程序化占位表现。

## 1. 协议准入检查
- 仅接纳 **CC0 / CC-BY / MIT / BSD** 等可商用开源协议；严禁引入无明确授权或禁止商用的素材。

## 2. 拉取原始包至隔离目录
- 原始下载包统一放在 `assets/packs/<source>_<pack>/`（已加入 `.gitignore`，永不提交进 Git）。
- 可运行 `python tools/fetch_assets.py --download` 自动准备目录并尝试拉取预设 Kenney CC0 包；离线或手动下载时直接解压至 `docs/ASSET_CATALOG.md` 对应的 `assets/packs/...` 路径。

## 3. 筛选、归一化并放入运行时目录
- **运行时路径映射**（严格按 ID 命名，保证 `ShipMeshFactory` 自动加载且缺失时平滑回退）：
  - 舰船：`assets/models/ships/<ship_id>.glb`
  - 空间站/模块：`assets/models/stations/<id>.glb`
  - 环境/设施：`assets/models/environment/<id>.glb`
  - 行星贴图：`assets/textures/planets/<kind>.jpg`
  - 图标：`assets/icons/<category>/<id>.svg`
  - 音效/音乐：`assets/audio/sfx/<id>.ogg`、`assets/audio/bgm/<id>.ogg`
- **3D 模型必检项**：
  1. 局部前向轴对齐 **`+Z` 为舰首、`-Z` 为推进器尾部**，`+Y` 向上。
  2. 模型几何中心置于原点 `(0, 0, 0)`，基础尺度与同级占位舰协调（微调交由 `data/ships.json` 的 `visualScale`）。
  3. 核对 `docs/ASSET_CATALOG.md` 中的三角面与贴图尺寸软预算。

## 4. 登记与视觉验收
1. 在 `docs/ASSET_CATALOG.md` 的「已入库运行时资产台账」新增条目；若为 CC-BY 协议，同步补充第 5 节署名文本。
2. 执行 `.\tools\verify.ps1 -Level Full`，并使用 `read_file` 目视核对 `build/smoke/overview.png` 与 `build/smoke/fleet.png` 中的朝向、比例、光影与材质表现。
3. 确认 `git status` 未误包含 `assets/packs/` 原始包，使用 `assets(<scope>): ...` 提交至 `main`。
