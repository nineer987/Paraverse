---
name: paraverse-handoff
description: >-
  Standardizes cross-session start and wrap-up handoffs for Paraverse
  engineering sessions. Use at the start of a new relay session to load minimal
  context cleanly, and at the end of a work session to update docs/STATUS.md
  and commit verified changes to main.
---

# Paraverse 跨会话接力工作流

确保每次新会话低成本准确接手，收尾不丢上下文。

## 开局接力检查（3 步）
1. 读取 `docs/STATUS.md`，确认当前 Phase、待还债项、待策划区拍板项与下一步入口。
2. 判定本次请求属于 **策划区**（转用 `paraverse-design`）还是 **工作区**：
   - 若为工作区，检查 `design/handoffs/` 中对应交接卡，按需读取 `design/GDD.md` 相关章节与 `docs/CONTRACTS.md`。
3. 核对 `git status -sb`，确认工作区处于预期基线后再动工。

## 收尾交付清单（4 步）
1. **跑通对应验收门禁**：按改动范围执行 `paraverse-verify`（L1 `-Level Sim` 或 L2 `-Level Full`）。
2. **同步真相源文档**：
   - 改了 `SimBridge` 或 `data/*.json` Schema → 更新 `docs/CONTRACTS.md`。
   - 完成了交接卡需求 → 更新对应 `design/handoffs/HO-*.md` 状态与 `design/GDD.md` 状态标签。
   - 引入或替换了资产 → 更新 `docs/ASSET_CATALOG.md`。
   - 做出影响全局的架构取舍 → 新增 `docs/ADR/NNNN-*.md`。
3. **精简更新 `docs/STATUS.md`**：
   - 更新“最后更新日期”、里程碑进度、已清掉/新发现的待办项、“最新验收记录”与“下一步入口”。
   - 保持 `docs/STATUS.md` 控制在 **120 行以内**。
4. **单人 `main` 小步提交**：
   - 核对 `git status` 无未忽略构建产物（`.godot/`、`bin/`、`obj/`、`build/`、`assets/packs/`、`tools/local.env.ps1`）。
   - 使用 Conventional Commits 提交至 `main`（如 `feat(sim): ...`、`refactor(bridge): ...`、`docs(status): ...`）；阶段里程碑完成时打轻量 Tag（如 `phase-1-combat`）。
