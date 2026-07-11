# Ministry Replay Log Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 取消本 feature 引入的部委接口日志脱敏和字段裁剪，使请求与响应可以从应用日志和审计记录中直接还原重放。

**Architecture:** 保留现有统一入口、审计幂等和响应回放结构，只改变可观测数据的记录内容。入站记录完整 Header、外层信封、解密明文和业务对象；出站记录完整 Header、Body 和原始响应；不改变协议处理、加解密或业务持久化逻辑。

**Tech Stack:** Python 3.11、FastAPI、SQLModel、pytest、项目 `ministry` logger。

---

### Task 1: 审计记录不再脱敏

**Files:**
- Modify: `backend/app/integrations/ministry_conn/services/audit.py`
- Test: `backend/tests/test_ministry_audit_replay.py`

- [x] 修改测试，断言 Header、`reqMsgCnt`、完整 inner payload 和 `sign` 原值均被保存。
- [x] 运行聚焦测试，确认测试因现有 `<redacted>` 和字段白名单而失败。
- [x] 将审计转换函数改为完整 JSON 可序列化复制，不再替换或过滤字段。
- [x] 运行聚焦测试确认通过。

### Task 2: 统一入口输出完整可重放日志

**Files:**
- Modify: `backend/app/integrations/ministry_conn/services/dispatcher.py`
- Test: `backend/tests/test_ministry_dispatcher_routing.py`

- [x] 修改日志测试，断言请求 Header、外层 Body、解密明文、完整 payload、响应 Header 和响应 Body 均出现在日志中。
- [x] 运行聚焦测试，确认现有仅记录 `payload_keys` 的行为失败。
- [x] 在不改变分发流程的前提下增加完整入站与出站日志。
- [x] 运行聚焦测试确认通过。

### Task 3: 出站部侧调用输出完整可重放日志

**Files:**
- Modify: `backend/app/integrations/ministry_conn/client2.py`
- Modify: `backend/app/integrations/ministry_conn/token_manager.py`
- Test: `backend/tests/test_ministry_token_manager.py`
- Test: `backend/tests/test_ministry_config.py`

- [x] 修改测试，要求 accessToken、完整请求 Header/Body 和部侧原始响应进入 INFO 日志。
- [x] 运行聚焦测试确认现有行为失败。
- [x] 增加出站请求、401重试、原始响应和 token 获取日志，不改变网络调用与解密逻辑。
- [x] 运行聚焦测试确认通过。

### Task 4: 回归验证

**Files:**
- Review: `backend/app/integrations/ministry_conn/`
- Review: `backend/tests/`

- [x] 运行审计、分发、token 和出站调用聚焦测试。
- [x] 运行当前 feature 的部委协议最小回归测试。
- [x] 扫描 `<redacted>`、字段白名单和“只记 payload keys”残留。
- [x] 运行 Ruff 与 `git diff --check`，确认没有格式或规范问题。
