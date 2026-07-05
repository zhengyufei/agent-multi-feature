# Review Loop

## Round 1 - 2026-07-06

### Reviewer A - 协议/正确性

- P1：`tstType=3/5/6` 生成响应文件记录的 `data_type` 超过 `FileTransferRecord.data_type VARCHAR(16)`。
  - 处理：已改为 `td307-response`，并在 focused test 中断言长度不超过 16。
- P1：`fileInfoLst` 仅校验非空，缺 `fileID/fileName/fileMD5` 仍会成功。
  - 处理：已要求每个文件条目必须有 `fileID/fileId`、`fileName/name`、`fileMD5/fileMd5/md5`；缺失时返回 `tstProcRslt=1` 并落失败记录。
- P2：非法 307 请求在写业务记录前抛错。
  - 处理：已改为返回业务失败响应，并写入 `TestDataInteraction(status=2,tst_proc_rslt=1,file_data.error)`。

### Reviewer B - 安全/退化语义

- P2：`tstType=3/5/6` 响应文件 metadata 只落库，不回给部侧响应。
  - 处理：已把 `responseFileInfoLst` 和 `degradation` 放入响应 `tstResParams`。
- P2：非法 307 请求无业务失败记录。
  - 处理：同 Reviewer A。
- P2：设备管理 direct API 本地降级文案仍声称“已上报/上报成功”。
  - 处理：事件不再设置 `ReportStatus.reported`；监控/文件接口文案改为“本地上报记录”；新增静态测试禁止 `ReportStatus.reported`、`并已上报`、`文件上报成功` 回归。
- P2：direct API live DB 阻塞。
  - 处理：已创建专用 `dev_test_vul` 测试库，并用临时 `127.0.0.1:54321 -> 5432` 进程内代理跑通 direct API 套件。

### Reviewer C - 回归/测试完整性

- P1：T7 direct API 未跑通但任务已勾选。
  - 处理：direct API 套件已跑通，T7 勾选成立。
- P2：307 文件占位记录可能撞 `(file_id,file_chunk_id)` 唯一键。
  - 处理：入站占位 `file_id` 改为基于 `orderID + source file metadata + index` 的 32 位 hash，源 `fileID/fileMD5` 保存在 `reserved`；新增跨 order 重复源文件测试。
- P2：核心新增测试/fixture 未跟踪。
  - 处理：最终交付前将显式 stage service worktree 新增文件，避免遗漏。
- P3：ruff evidence 不够完整。
  - 处理：最终 evidence 将记录完整命令。
- P3：缺少真实统一入口 307 focused 回归。
  - 处理：保留为非阻断 P3；现有 dispatcher/contract template 覆盖统一入口路由和响应合同，focused service 覆盖业务语义。

### Round 1 Verdict

第一轮有 P1/P2，未达到 stop 条件。已修复后进入 Round 2。

## Round 2 - 2026-07-06

- Reviewer A：无 P0/P1/P2，满足 stop 条件；指出 OpenAPI 描述仍有“自动已上报”文案残留，标为 P3。
- Reviewer B：无 P0/P1/P2，满足 stop 条件；指出 OpenAPI/Schema 本地上报文案残留，标为 P3。
- Reviewer C：发现 P2，认为 `miit_report_device_management_api.py` 中“自动设置为已上报状态”“模拟上报工信部”和 `monitor_data.py` 中“最后上报成功时间”仍会误导 direct API 本地降级语义。

### Round 2 Fixes

- API 描述改为“本地待上报记录 / 本地上报记录时间 / 文件本地上报记录”。
- `MonitorDataResponse.last_report_time` 描述改为“本地上报记录时间”。
- `tests/test_device_management_local_reporting.py` 增加静态断言，禁止上述误导文案回归。
- 验证：`tests/test_device_management_local_reporting.py tests/test_ministry_test_data_307_service.py tests/test_ministry_contract_templates.py -q` 结果 `45 passed, 2 warnings`；scoped ruff 结果 `All checks passed!`。

### Round 2 Verdict

第二轮仍有 1 个 P2，未达到 stop 条件。已修复后进入 Round 3。

## Round 3 - 2026-07-06

- Reviewer C 复核 Round 2 的 direct API/OpenAPI/Schema 文案 P2，确认误导真实外联成功的文案已改为本地语义。
- Reviewer C 结论：无 P0/P1/P2，满足 stop 条件。

## Final Verdict

Review loop stop 条件已满足：Reviewer A、B、C 最新结论均无 P0/P1/P2。
