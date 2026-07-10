# Zheng Device Management Round 13 Remediation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:executing-plans` and `superpowers:test-driven-development`. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复独立复核确认的 307 文件关联、查询型成功语义、失败持久化、验收写库安全、DDL 漂移校验和测试可信度问题，然后重新进入 feature review loop。

**Architecture:** 保留统一入口、审计事务和设备管理 direct API。307 按规范接受 `name/dataType/objectID/svcType/reserved`，并把 `fileID/fileMD5` 作为可选文件通道扩展；查询型 307 在真实导出能力不存在时明确返回业务失败并保存边界校验后的查询条件；验收写操作只能连接安全测试库或显式声明的物理隔离目标。

**Tech Stack:** FastAPI, SQLModel/SQLAlchemy async, PostgreSQL, pytest, Ruff, PlanX review loop.

---

### Task 1: 307 文件记录使用统一身份

**Files:**
- Modify: `features/zheng-device-management/vul/backend/app/services/data_transfer_service.py`
- Modify: `features/zheng-device-management/vul/backend/tests/test_ministry_test_data_307_service.py`

- [x] 增加红灯测试：提供可选通道扩展时，入站占位的 `file_id` 必须等于协议 `fileID`。
- [x] 增加红灯测试：文件先到或 307 先到时只保留同一 `(order_id, file_id, file_chunk_id)` 逻辑记录，并保留已完成状态。
- [x] 增加红灯测试：同一请求内重复 file/chunk key 返回业务失败，不依赖数据库唯一约束抛错。
- [x] 将 `_record_test_data_file_placeholders()` 改为异步查询/合并；新记录使用可选原始 `fileID`，已有记录只补 307 metadata，不覆盖文件完成状态、路径或已接收分片。
- [x] 运行：

```powershell
python -m pytest tests/test_ministry_test_data_307_service.py -q
```

### Task 2: 查询型 307 使用真实失败语义并保留条件

**Files:**
- Modify: `features/zheng-device-management/vul/backend/app/services/data_transfer_service.py`
- Modify: `features/zheng-device-management/vul/backend/tests/test_ministry_test_data_307_service.py`
- Modify: `features/zheng-device-management/vul/backend/tests/ministry_contract_templates.py`
- Modify: `features/zheng-device-management/vul/backend/tests/test_ministry_contract_templates.py`

- [x] 增加红灯测试：`procTime`、`vulInfoRange` 非字符串或超长时返回 `tstProcRslt=1`，且不创建 SEND 占位。
- [x] 增加红灯测试：合法查询条件进入失败行的 `data_content`，便于审计和后续 replay。
- [x] 增加红灯测试：`tstType=3/5/6` 在没有真实导出文件时不得返回合成 `responseFileInfoLst` 或成功结果。
- [x] 实现有界条件归一化；当前能力不足时调用 `_fail_test_data_interaction()`，错误信息固定为 `test data query export is unavailable`。
- [x] 删除 production path 中合成 fileID/fileMD5 的响应文件 helper；contract fixture 改为明确业务失败预期。
- [x] 运行 backend contract 与 307 service focused tests。

### Task 3: 失败持久化与 DDL 防漂移

**Files:**
- Modify: `features/zheng-device-management/vul/backend/app/services/data_transfer_service.py`
- Modify: `features/zheng-device-management/vul/backend/tests/test_ministry_test_data_307_service.py`
- Modify: `features/zheng-device-management/vul/backend/sql/zheng_device_management_handoff.sql`
- Modify: `_hub/plans/zheng-device-management/ops.md`

- [x] 增加红灯测试：超出 SMALLINT 的非法 `tstType` 使用持久化 sentinel `0`，仍返回业务失败。
- [x] 增加 SQL 静态红灯测试：`uk_key_value_store_key` 已存在时必须验证列集合严格等于 `key`。
- [x] 修改失败行归一化，避免非法协议整数导致失败记录再次失败。
- [x] 修改 handoff SQL 和 ops 验证查询，错误列约束必须 fail loudly。
- [x] 连续执行两次 handoff SQL，并运行 PG placeholder 验证。

### Task 4: Acceptance 写库安全护栏

**Files:**
- Modify: `features/zheng-device-management/cheng-acceptance-tests/framework/probes/postgres.py`
- Modify: `features/zheng-device-management/cheng-acceptance-tests/tests/common/device_management/live_api.py`
- Create: `features/zheng-device-management/cheng-acceptance-tests/tests/whitebox/device_management/test_pg_write_guard.py`

- [x] 增加红灯测试：远程 host、普通数据库名在执行写入前被拒绝。
- [x] 增加红灯测试：loopback + `dev_test_vul` 被允许；显式 `CHENG_ACCEPT_ALLOW_PG_WRITES=1` 可覆盖物理隔离环境。
- [x] 在 `PsqlProbe` 和 PG preparation 共用写目标护栏，并在任何写操作前调用。
- [x] 运行 acceptance guard 与 live helper focused tests。

### Task 5: Mock/Acceptance 业务结果真实性

**Files:**
- Modify: `features/zheng-device-management/cheng-mock-suite/mock_ministry/mocks/protocol_ministry_platform/runner.py`
- Modify: `features/zheng-device-management/cheng-mock-suite/tests/test_protocol_refactor_runner.py`
- Modify: `features/zheng-device-management/cheng-acceptance-tests/tests/common/ministry/cases.py`
- Modify: `features/zheng-device-management/cheng-acceptance-tests/tests/common/ministry/live_requests.py`
- Modify: `features/zheng-device-management/cheng-acceptance-tests/tests/blackbox/ministry/test_receive_contract.py`

- [x] 增加红灯测试：真实加密 `rspMsgCnt` 不得被 runner 当作可直接解析的 JSON；contract 输出应明确交由 persistence probe 验证，而不是假阳性或假阴性。
- [x] 为六类 307 声明明确预期：1/2/4 成功，3/5/6 当前为可追踪业务失败。
- [x] live acceptance 覆盖六类，检查 `TestDataInteraction` 的成功/失败状态与保留条件；文件型 case 检查可选通道扩展 `fileID`。
- [x] 运行 mock full 与 acceptance full；开启 PG/live 后复跑六类 307。

### Task 6: 恢复无关漏洞回归覆盖

**Files:**
- Modify: `features/zheng-device-management/vul/backend/app/tests/api/vulnerability/test_delete_product_vulnerability.py`
- Modify: `features/zheng-device-management/vul/backend/app/tests/api/vulnerability/test_get_product_vulnerability_full.py`

- [x] 恢复至少一个含发布组织、组件和附件的详情读取场景。
- [x] 恢复至少一个有关联行的删除场景，验证接口行为与主记录删除。
- [x] 运行这两个测试文件，避免通过删测试获得全量绿灯。

### Task 7: 证据、基线与 Review Loop

**Files:**
- Modify: `_hub/plans/zheng-device-management/feature.yaml`
- Modify: `_hub/plans/zheng-device-management/proposal.md`
- Modify: `_hub/plans/zheng-device-management/device-management-summary.md`
- Append: `_hub/plans/zheng-device-management/verify/EVIDENCE.md`
- Append: `_hub/plans/zheng-device-management/verify/REVIEW_LOOP.md`

- [x] 将后端真实比较基线更新为 rebase 后的 `master`，完成标准与真实 DDL/307 降级语义一致。
- [x] 运行 backend focused、direct API、mock full、acceptance full、scoped Ruff 和 `git diff --check`。
- [ ] 启动 feature review loop，每轮恰好三名只读 reviewer；修复所有接受的当前 feature P0/P1/P2。（Round 13 已修复，等待新鲜 Round 14。）
- [ ] 只有当前轮无未解决 P0/P1/P2 时停止；正式 handoff 前仍需单独执行 `feature-verify`。
