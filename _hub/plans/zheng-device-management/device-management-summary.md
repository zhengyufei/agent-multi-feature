# 设备管理与 307 测试数据交互交付摘要

## 已完成

- 后端统一入口补齐 307 六类测试数据交互：
  - 请求使用 `dataType=2`、`dataSubType=307`、`tstReqParams.tstType=1..6`。
  - 响应使用 `tstResParams.tstProcRslt=0`。
  - 缺少 `tstReqParams.tstType`、未知 `tstType`、文件类缺少 `fileInfoLst` 时不返回伪成功。
- 307 文件证据链补齐：
  - `tstType=1/2/4` 记录入站 `FileTransferRecord` 占位。
  - `tstType=3/5/6` 记录生成式响应文件 metadata，并写入降级说明。
- Mock suite 补齐 307 六类 fixture 和 manifest case。
- Acceptance suite 补齐 307 六类可收集 contract metadata，默认无 live backend/PG 时仍可稳定运行。
- 设备管理 direct API 中原有裸 `todo`、`xxx`、`xxxx` 占位已收敛为本地可追踪 `order_id` 行为，并新增静态/行为测试防回归。

## 非本 feature 外延

- 需要生产 DDL，独立交付在 `features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql`。
- 不新增真实工信部外联调用。
- 不补造 307 查询类真实事实表导出；当前以 fixture-backed metadata 明确降级。

## 验证

详见 `verify/EVIDENCE.md`。当前普通 backend/mock/acceptance 测试与 lint 已通过；direct API live 套件已在专用 `dev_test_vul` 测试库和临时 `54321 -> 5432` 代理下跑通。

## 2026-07-10 Review Loop Update

- Production DDL is required for this feature and is now isolated in `features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql`; the older "no production DDL" statement above is superseded.
- The handoff SQL covers `ministry_message_audit`, `file_transfer_record`, and `key_value_store.uk_key_value_store_key`, and was verified locally by running it twice against `127.0.0.1:5432/dev_test_vul`.
- Live frontend acceptance now requires an explicit `CHENG_ACCEPT_JWT_SECRET`; local service verification used matching backend `JWT_SECRET_KEY=cheng-acceptance-local-secret-20260710`.
