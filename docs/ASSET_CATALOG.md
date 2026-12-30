# 《侧位宇宙》（Paraverse）资产管线与版权协议登记清单

本文件集中管理项目引入的全部外部免费/开源 3D 模型、贴图、图标与音效资产，以及运行时资产路径映射、空间规范与版权署名（优先 **CC0 公有领域**，少量高质量资源采用 **CC-BY** 并统一在此保留署名）。

---

## 1. 资产目录分层约定（原始包 vs 运行时资产）

为防止外部原始大包污染仓库并消除路径分歧，资产目录严格分为两层：

1. **原始外部包目录（已加入 `.gitignore`，不提交进 Git）**：
   - `assets/packs/<source>_<pack>/`（由 [tools/fetch_assets.py](../tools/fetch_assets.py) 拉取或手动解压）
2. **游戏运行时规范目录（唯一被代码/场景加载，精选归一化后提交 Git）**：
   - `assets/models/ships/<ship_id>.glb`（例：`ship_frigate_vanguard.glb`）
   - `assets/models/stations/<station_or_module_id>.glb`
   - `assets/models/environment/<prop_id>.glb`（矿石、曲率信标、前哨站、星门）
   - `assets/textures/planets/<kind>.jpg`（`volcanic` / `terran` / `gas_giant` / `ice`）
   - `assets/icons/<category>/<id>.svg`
   - `assets/audio/sfx/<id>.ogg`、`assets/audio/bgm/<id>.ogg`

---

## 2. 3D 资产空间与预算标准

- **坐标系与前向轴**：Godot 右手坐标系，`+Y` 为上方，**`+Z` 为舰首前向，`-Z` 为推进器尾向**（见 [ADR-0003](ADR/0003-coordinate-axis-and-asset-pipeline.md)）。
- **枢轴与比例**：模型重心置于局部原点 `(0, 0, 0)`，基础长度归一化到 1~4 单位级，舰级体量差异统一由 `data/ships.json` 的 `visualScale` 控制。
- **性能软预算**：
  - 战机/护航艇/护卫舰：≤ 2,000 三角面，贴图 ≤ 512px
  - 驱逐舰/巡洋舰：≤ 5,000 三角面，贴图 ≤ 1K
  - 战列巡洋舰/航母：≤ 10,000 三角面，贴图 ≤ 2K
  - 空间站/模块：≤ 15,000 三角面
  - 行星球面贴图：2K JPG/WebP
- **占位回退机制**：当运行时路径尚无外部 `.glb` / `.jpg` 时，[ship_mesh_factory.gd](../scripts/ship_mesh_factory.gd) 自动生成程序化 3D 模型与材质，保证项目离线开箱可跑。

---

## 3. 推荐外部资产源（原始包清单）

| 资源名称 | 类别 | 协议 | 来源地址 | 原始包本地目录（gitignore） | 用途 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Quaternius — Ultimate Spaceships Pack** | 3D 舰船 (`glTF/GLB`) | **CC0** | https://quaternius.com/packs/ultimatespaceships.html | `assets/packs/quaternius_spaceships/` | 10 款独立星际飞船 × 5 涂装，免署名商用安全 |
| **Quaternius — Ultimate Space Kit** | 3D 舰船/星球/设施 (`glTF`) | **CC0** | https://quaternius.com/packs/ultimatespacekit.html | `assets/packs/quaternius_space_kit/` | 模块化太空设施、矿石、飞船补充 |
| **Kenney — Space Station Kit** | 3D 空间站 (`glTF/FBX`) | **CC0** | https://kenney.nl/assets/space-station-kit | `assets/packs/kenney_space_station/` | 80+ 空间站模块化舱段，支撑空间站扩建视觉成长 |
| **Kenney — Space Kit** | 3D 通用太空套件 (`glTF`) | **CC0** | https://kenney.nl/assets/space-kit | `assets/packs/kenney_space_kit/` | 前哨站、雷达阵列、炮台与矿区平台 |
| **Solar System Scope Planet Textures** | 2K 行星贴图 (`JPG/PNG`) | **CC-BY 4.0** | https://www.solarsystemscope.com/textures/ | `assets/packs/solar_system_scope/` | 写实恒星、类地行星、气态巨行星、荒漠/冰冻行星球面贴图 |
| **game-icons.net (Sci-Fi / Space)** | 矢量 UI 图标 (`SVG`) | **CC-BY 3.0** | https://game-icons.net/ | `assets/packs/game_icons/` | 舰种图标、武器/护盾/科技树节点/资源图标 |
| **Kenney — UI Pack: Space Expansion** | 科幻 UI 框件 (`PNG/SVG`) | **CC0** | https://kenney.nl/assets/ui-pack-space-expansion | `assets/packs/kenney_ui_space/` | 科幻按钮、面板边框、状态条 |
| **Kenney — Sci-Fi Sounds** | 科幻音效 (`OGG/WAV`) | **CC0** | https://kenney.nl/assets/sci-fi-sounds | `assets/packs/kenney_scifi_sounds/` | 激光、引擎、警报与科幻 UI 交互音效 |
| **Spacescape** | 天空盒生成工具 | **开源 (MIT/BSD)** | https://github.com/petrocket/spacescape | 离线工具 | 生成自定义高分辨率 6 面体深空星云天空盒 |

---

## 4. 已入库运行时资产台账

| 运行时路径 | 替换目标 / ID | 来源包与原文件名 | 协议 | 轴向/缩放校验 | 入库日期 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `assets/shaders/space_sky.gdshader` | 深空星云天空盒 | 项目自研 | 自研 | N/A | Phase 0 |
| `assets/ui/scifi_theme.tres` | 全局科幻 UI 主题 | 项目自研 | 自研 | N/A | Phase 0 |
| *(待后续引入外部模型后逐条登记)* | — | — | — | — | — |

---

## 5. CC-BY 署名记录模板（打包发布时写入致谢页）
- *Planet textures (if imported)*: Solar System Scope (`https://www.solarsystemscope.com/textures/`), licensed under CC BY 4.0.
- *Sci-Fi vector icons (if imported)*: Game-icons.net contributors (`https://game-icons.net/`), licensed under CC BY 3.0.
