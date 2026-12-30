# 跨语言契约与数据规范（CONTRACTS）

本文件是 **`data/*.json` Schema** 与 **`SimBridge`（C# ⇄ GDScript）公共接口** 的唯一真相源。凡修改 `SimBridge` 公开方法/信号/快照键名，或增删 JSON 字段与枚举，必须同步更新本文件。

---

## 1. `data/*.json` 数据表规范

### 通用约定
- **必需顶层字段**：`"schemaVersion": "0.1.0"`。
- **字段命名**：JSON 属性一律 `camelCase`（与 C# `PascalCase` 属性通过大小写不敏感反序列化映射）。
- **枚举命名**：统一采用 **`PascalCase`**（与 C# 枚举成员名称 1:1 一致，例如 `"Battlecruiser"`、`"Front"`、`"Kinetic"`、`"StationZone"`）。
- **ID 命名**：一律 `snake_case` + 类型前缀，全局唯一且不可复用：
  - `ship_`（舰船） · `wpn_`（武器） · `tech_`（科技） · `bld_`（建筑）
  - `sys_`（星系） · `pl_`（行星） · `flt_`（舰队） · `res_`（资源，如需独立表）

### 现有数据表与校验规则（[GameData.cs](../src/Paraverse.Sim/Models/GameData.cs)）

| 文件 | 顶层数组键 | 核心枚举 | 自动校验项（`GameDatabase.Validate()`） |
| :--- | :--- | :--- | :--- |
| `data/weapons.json` | `weapons` | `WeaponCategory`: `Direct`, `Indirect`, `StrikeCraft`, `Utility`<br>`DamageType`: `Kinetic`, `Energy` | ID 非空且唯一；`damagePerShot > 0`；`cooldownSec > 0` |
| `data/ships.json` | `ships` | `ShipClass`: `Utility`, `Fighter`, `Corvette`, `Frigate`, `Destroyer`, `Cruiser`, `Battlecruiser`, `Carrier`<br>`CombatRow`: `Front`, `Mid`, `Back` | ID 非空且唯一；`maxHp > 0`；`energyResist` 区间校验（*当前 `[0, 0.85]`，见 STATUS 待拍板*）；`weapons[]` 均存在于 `weapons.json` |
| `data/tech_tree.json` | `technologies` | `TechBranch`: `Military`, `Industry`, `Propulsion` | ID 非空且唯一；禁止自依赖；`prerequisites[]`、`unlockShipIds[]`、`unlockBuildingIds[]` 引用均存在（*后续应补充完整无环 DAG 校验*） |
| `data/buildings.json` | `buildings` | `BuildingPlacement`: `StationZone`, `AsteroidBelt`, `DeepSpace`, `StarOrbit`, `PlanetSlot` | ID 非空且唯一 |

---

## 2. `SimBridge` 跨语言接口契约（Autoload：`/root/SimBridge`）

对应实现：[src/Bridge/SimBridge.cs](../src/Bridge/SimBridge.cs)

### 2.1 信号（Signals）
| 信号名 | 参数签名 | 触发时机 |
| :--- | :--- | :--- |
| `SimUpdated` | `(simTime: float, timeScale: float, isPaused: bool)` | 每次初始化完成，及每帧至少推进了 1 个 20Hz 逻辑 Tick 时 |
| `SpeedChanged` | `(timeScale: float, isPaused: bool)` | 暂停状态或倍速切换时 |

### 2.2 控制与查询方法（Methods）
| 方法 | 返回值 | 说明 |
| :--- | :--- | :--- |
| `TogglePause()` | `void` | 切换 Active Pause，触发 `SpeedChanged` |
| `SetPaused(bool paused)` | `void` | 显式设置暂停态，触发 `SpeedChanged` |
| `SetTimeScale(double scale)` | `void` | 设置倍速并在暂停态自动恢复，触发 `SpeedChanged` |
| `IsPaused()` | `bool` | 当前是否处于暂停态 |
| `GetTimeScale()` | `double` | 当前倍速 |
| `GetElapsedSimTime()` | `double` | 累计仿真秒数 |
| `GetDataSummary()` | `Dictionary` | `{ ship_count, weapon_count, tech_count, building_count }` |
| `GetResourcesSnapshot()` | `Dictionary` | `{ metal, crystal, deuterium, tech_data, metal_rate, crystal_rate, deuterium_rate, tech_data_rate }` |
| `GetSystemSnapshot()` | `Dictionary` | 当前星系完整快照（结构见下；*Phase 1 计划拆分为静态定义 + 轻量动态快照*） |

### 2.3 `GetSystemSnapshot()` 返回结构（v0.1）
```text
{
  "id": String,
  "name": String,
  "star_radius": float,
  "station_orbit_radius": float,
  "station_x": float,
  "station_z": float,
  "station_angle": float,
  "planets": [
    { "id", "name", "kind", "orbit_radius", "radius", "x", "z", "has_ring" }
  ],
  "fleets": [
    {
      "id", "name", "faction", "orbit_radius",
      "x", "y", "z", "angle", "angular_speed", "total_ships",
      "units": [
        { "ship_id", "count", "name", "ship_class", "combat_row", "visual_scale", "accent_color" }
      ]
    }
  ]
}
```

---

## 3. 契约演进规则
1. **单向写入**：GDScript 只能通过命令方法请求变更状态，绝不直接改写快照字典来驱动逻辑。
2. **前向兼容与同步更新**：修改键名或信号签名时，必须在同一次提交中同步更新 `SimBridge.cs`、全部调用方 `.gd` 脚本、冒烟测试 [tools/smoke_test.gd](../tools/smoke_test.gd) 与本文件。
3. **性能红线**：随实体增多，高频（20Hz）同步只传动态字段（ID、坐标、朝向、HP/护盾/状态枚举），禁止每 Tick 重复打包静态文案与美术配置。
