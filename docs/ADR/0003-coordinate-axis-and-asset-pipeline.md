# ADR-0003：舰船局部 `+Z` 前向约定与资产原始包/运行时分层

- **状态**：已采纳
- **日期**：2026-12-30

## 背景
1. Phase 0 的 `ShipMeshFactory` 与舰队前/中/后排编队（`Front: +4.2`, `Back: -4.6`）均按舰体局部 **`+Z` 为舰首前向、`-Z` 为尾焰方向** 构造，而 Godot 的 `Node3D.look_at()` 默认将局部 `-Z` 对准目标。若不显式定案，后续引入 Quaternius/Kenney 外部 `.glb` 模型时极易出现倒飞或横飞。
2. Phase 0 中 `ASSET_CATALOG.md`、`fetch_assets.py`、`ship_mesh_factory.gd` 对外部包目录命名出现三处分歧。

## 决策
1. **统一锁定局部 `+Z` 为舰首前向**：保持现有程序化舰体与编队坐标不变；所有新导入外部舰船 `.glb` 在入库前必须归一化为舰首朝 `+Z`、原点居中；后续在表现层封装统一朝向工具方法，避免业务脚本散落手写 `look_at(pos - dir)`。
2. **原始包与运行时资产物理分层**：原始外部包统一存放于 `assets/packs/`（加入 `.gitignore`，由 `fetch_assets.py` 或手动下载获取）；精选并归一化后的最终资产再按规范 ID 放入 `assets/models/ships/<ship_id>.glb` 等运行时目录，并登记于 `docs/ASSET_CATALOG.md`。
