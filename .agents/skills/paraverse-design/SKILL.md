---
name: paraverse-design
description: >-
  Guides Design Zone (策划区) sessions for Paraverse. Use when the user wants
  to enter the Design Zone, brainstorm or refine game mechanics, balance ships,
  weapons, tech tree, economy, galaxy map, pirate ecology, UI information
  architecture, or draft/finalize GDD proposals without touching code.
---

# Paraverse 策划区设计工作流

当用户要讨论《侧位宇宙》的具体游戏内容设计，或明确说“进入策划区”时执行本流程。

## 严格边界
- **只读写 `design/` 目录**（定稿或新增待办时可同步更新 `docs/STATUS.md` 第 3/6 节）。
- **严禁**修改 `src/`、`scripts/`、`scenes/`、`data/`、`assets/`、`tests/`、`tools/`、`project.godot`。

## 标准步骤

1. **对齐上下文**：
   - 读取 `docs/STATUS.md`（查看当前阶段与「待策划区拍板项」）。
   - 读取 `design/GDD.md` 对应章节，以及 `design/systems/README.md` 和 `design/proposals/` 中已有相关草案。
2. **体验标尺自检**：
   - 确认方案契合单机 3D 星际舰队战略 × 轻 4X 核心爽感（空间站成长、曲率机动、前中后排协同、蓝图掉落与星域征服）。
   - 主动排雷：拒绝抽卡、小时级空等、日常打卡、繁杂人口/外交/内政微操。
3. **起草与讨论（落盘 `design/proposals/`）**：
   - 新议题参考 `design/proposals/TEMPLATE.md` 创建 `design/proposals/PROP-XXXX-<slug>.md`，状态标记为 `讨论中`。
   - 列出清晰权衡、关键数值边界与需要作者拍板的短问题清单。
4. **作者拍板后正式定稿**：
   - 将提案状态更新为 `已采纳`（或 `已否决` 保留记录）。
   - 详细规则合入 `design/systems/<module>.md` 并更新 `design/systems/README.md`。
   - 同步精炼摘要与状态标签至 `design/GDD.md`。
5. **生成工作区施工单（可选，准备开发时必做）**：
   - 参考 `design/handoffs/TEMPLATE.md` 创建 `design/handoffs/HO-XXXX-<slug>.md`，明确 Scope In/Out、四层落点与验收标准。
   - 在 `docs/STATUS.md` 登记该交接卡，供下一轮工作区会话直接施工。
