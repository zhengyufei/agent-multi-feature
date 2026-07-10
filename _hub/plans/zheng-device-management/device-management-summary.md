# 设备管理与 307 测试数据交互交付摘要

## 已完成

- 后端统一入口补齐 307 六类测试数据交互：
  - 请求使用 `dataType=2`、`dataSubType=307`、`tstReqParams.tstType=1..6`。
  - `tstType=1/2/4` 在文件 metadata 合法时返回 `tstResParams.tstProcRslt=0`。
  - `tstType=3/5/6` 校验并审计查询条件；真实导出器未实现时明确返回 `tstProcRslt=-1`，不伪造成功文件。
  - 缺少 `tstReqParams.tstType`、未知 `tstType`、文件类缺少 `fileInfoLst` 时不返回伪成功。
- 307 文件证据链补齐：
  - `tstType=1/2/4` 要求 `numFiles/numTgzs/fileInfoLst`，只查询规范文件单 `0-0-<业务 orderID 末尾 19 位序列>`，并按文件标识/名称复用具备完整分片、落盘路径和解包成功证据的 RECEIVE `FileTransferRecord`；不生成 PENDING 占位。
  - `tstType=3/5/6` 当前不创建 SEND 文件记录，避免声明不存在的导出物。
- Mock suite 补齐 307 六类 fixture、manifest case 和预期内层业务结果；加密响应由 acceptance PG 证据兜底。
- Acceptance suite 将六类 307 全部纳入真实 HTTP + PG 持久化矩阵，并增加非本地测试库写入保护。
- 设备管理 direct API 中原有裸 `todo`、`xxx`、`xxxx` 占位已收敛为本地可追踪 `order_id` 行为，并新增静态/行为测试防回归。

## 非本 feature 外延

- 需要生产 DDL，独立交付在 `features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql`。
- 不新增真实工信部外联调用。
- 不补造 307 查询类真实事实表导出；当前以可追踪业务失败明确能力边界。

## 验证

详见 `verify/EVIDENCE.md`。当前 backend/mock/acceptance 测试与 scoped lint 已通过；direct API 与真实服务 acceptance 均直接使用 `localhost:54321/dev_test_vul` 跑通，无端口代理。

## 2026-07-10 Review Loop Update

- Production DDL is required for this feature and is now isolated in `features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql`; the older "no production DDL" statement above is superseded.
- The handoff SQL covers `ministry_message_audit`, `file_transfer_record`, and `key_value_store.uk_key_value_store_key`, and was verified locally by running it twice against `localhost:54321/dev_test_vul`.
- Live frontend acceptance now requires an explicit `CHENG_ACCEPT_JWT_SECRET`; local service verification used matching backend `JWT_SECRET_KEY=cheng-acceptance-local-secret-20260710`.
- Round 14 tightened protocol limits, atomic multi-file linking, PostgreSQL target safety, outbound fail-closed behavior, and DDL identity constraints. Fresh live evidence is `reports/round14_final_receive` (`46 passed`) and `reports/round14_final_frontend` (`5 passed`).
- Round 15 aligned 307 failure semantics to protocol value `-1`, made file linkage exact and durability-gated, rejected alias conflicts, completed local event timestamps and local-only API wording, and moved query cases 3/5/6 to explicit-unavailable evidence. Fresh live evidence is `reports/round15_fixed_receive` (`47 passed`) and `reports/round15_fixed_frontend` (`5 passed`).
- Round 16 remediation requires a real extracted artifact under the backend storage root, aligns public/authoritative 307 schemas and `FileType`, makes file outbound fail before all side effects, preserves legacy event ordering through effective local time, and tracks the complete latest live report package under `verify/local-mock-interface-report/docs/acceptance-round17-*`.
