# 部侧接口1-33全量覆盖矩阵

- 协议来源：[工信部接口示例2025 V2.2解析稿](../../verify/local-mock-interface-report/additional-ministry-interfaces/docs/ministry-protocol-v2.2-parsed.md)
- 状态说明：`verified`表示已完成生产映射、独立协议合同校验，并由本轮 managed HTTP/PG 矩阵或对应共享链路验证。
- 前端边界：仅浏览器调用的后端业务API属于前后端接口；部侧统一入口、文件通道和`UPSTREAM_*`不计入前端URL。

| 接口 | 协议名称 | 方向 | 协议路由 | 生产实现 | 前端业务API | Mock | Acceptance/系统 | 本轮状态 |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 获取省平台认证凭证 | 部到省 | 非加密认证 | `app/api/auth.py`, `token_manager.py` | 不需要页面资源 | 明文认证 Oracle | 合同与 managed 认证链路 | verified |
| 2 | 获取部平台认证凭证 | 省到部 | 非加密认证 | `client2.py`, `token_manager.py` | 不需要页面资源 | 明文认证 Oracle | 合同与 managed 认证链路 | verified |
| 3 | 系统漏洞工单请求 | 部到省 | `orderType=1, orderSubType=31..34` | `system_work_order_handler.py`, `work_order_crud.py` | `/api/work-orders*` | additional fixture/tests | additional合同/系统矩阵 | verified |
| 4 | 系统漏洞工单回传 | 省到部 | `orderType=1, orderSubType=41..44` | `api/work_order.py`, `work_order_crud.py`, `client2.py` | `/api/work-orders/{id}/report` | additional tests | additional合同/系统矩阵 | verified |
| 5 | 产品漏洞工单请求 | 部到省 | `orderType=1, orderSubType=11/12` | `ticket_handler.py`, `work_order_service.py` | `/api/work-orders*` | `prod_vul_workorder_5_request.json` | current合同/系统矩阵 | verified |
| 6 | 产品漏洞工单回传 | 省到部 | `orderType=1, orderSubType=21/22` | `api/work_order.py`, `ticket_handler.py`, `work_order_service.py` | `/api/work-orders/{id}/report` | `prod_vul_workorder_6_callback.json` | current合同/系统矩阵 | verified |
| 7 | 产品漏洞预警任务 | 部到省 | `orderType=2, orderSubType=101` | `task_handler.py`, `task_service.py` | `/api/tasks*` | `warning_task_7_request.json` | current合同/系统矩阵 | verified |
| 8 | 预警任务回调 | 省到部 | `orderType=2, orderSubType=101` | `api/task.py`, `upload_service.py` | `/api/tasks/{id}/report` | `warning_task_8_callback.json` | current合同/系统矩阵 | verified |
| 9 | 产品漏洞同步任务 | 部到省 | `orderType=2, orderSubType=102` | `vul_sync_handler.py`, `task_service.py` | 复用产品漏洞/任务资源 | full-review fixture/tests | 合同与 additional 系统矩阵 | verified |
| 10 | 口令字典同步任务 | 部到省 | `orderType=2, orderSubType=103` | `pwd_dict_sync_handler.py`, `task_service.py` | 复用口令字典/任务资源 | full-review fixture/tests | 合同与 additional 系统矩阵 | verified |
| 11 | 产品漏洞上传任务 | 省到部 | `orderType=2, orderSubType=104` | `api/task.py`, `upload_service.py`, `upload_formatters.py` | `/api/tasks*`及关联/上报 | additional fixture/tests | additional合同/系统矩阵 | verified |
| 12 | 口令字典上传任务 | 省到部 | `orderType=2, orderSubType=105` | `api/task.py`, `upload_service.py`, `upload_formatters.py` | `/api/tasks*`及关联/上报 | additional fixture/tests | additional合同/系统矩阵 | verified |
| 13 | 跨级联动任务请求 | 部到省 | `orderType=2, orderSubType=106/1061..1063` | `task_handler.py`, `task_service.py` | 复用`/api/tasks*` | full-review fixture/tests | 合同与 additional 系统矩阵 | verified |
| 14 | 跨级联动任务回传 | 省到部 | 与接口13关联 | `task_service.py`, `client2.py` | 复用`/api/tasks/{id}/report` | scanner-list Oracle | 合同与 additional 系统矩阵 | verified |
| 15 | 部侧发起策略协商 | 部到省 | `dataType=2, dataSubType=302` | `register_handler.py`, `data_transfer_service.py` | `/api/miit-report/device-management/policy*` | `policy_302.json` | current合同/系统矩阵 | verified |
| 16 | 下级平台策略协商 | 省到部 | `dataType=2, dataSubType=302` | `miit_report_device_management_api.py`, `client2.py` | `POST .../policy` | `policy_302_interface_16.json` | 合同、attempt PG与系统矩阵 | verified |
| 17 | 预警资产测试数据 | 部到省 | `dataSubType=307, tstType=1` | `register_handler.py`, `test_data_interaction_service.py` | `/api/test-data-interactions*` | `test_data_307_tst_type_1.json` | additional合同/系统矩阵 | verified |
| 18 | VPT系统漏洞定级数据 | 部到省 | `dataSubType=307, tstType=2` | 同接口17 | `/api/test-data-interactions*` | `test_data_307_tst_type_2.json` | additional合同/系统矩阵 | verified |
| 19 | 漏管台账日志查询 | 双向闭环 | `dataSubType=307, tstType=3` | `test_data_export.py`, `test_data_interaction_service.py` | `/api/test-data-interactions*` | `test_data_307_tst_type_3.json` | additional合同/系统矩阵 | verified |
| 20 | VPT文件下发 | 部到省 | `dataSubType=307, tstType=4` | `test_data_import.py`, `test_data_interaction_service.py` | `/api/test-data-interactions*` | `test_data_307_tst_type_4.json` | 合同与文件共享系统链路 | verified |
| 21 | 系统漏洞查询 | 双向闭环 | `dataSubType=307, tstType=5` | `test_data_export.py`, `test_data_interaction_service.py` | `/api/test-data-interactions*` | `test_data_307_tst_type_5.json` | additional合同/系统矩阵 | verified |
| 22 | 系统漏洞组合查询 | 双向闭环 | `dataSubType=307, tstType=6` | `test_data_export.py`, `test_data_interaction_service.py` | `/api/test-data-interactions*` | `test_data_307_tst_type_6.json` | additional合同/系统矩阵 | verified |
| 23 | 平台安全设备注册 | 省到部 | `dataType=2, dataSubType=308` | `routers/outbound.py`, `register_service.py` | 复用检测工具资源与注册动作 | `device_register_308.json` | 精确字段合同与 additional 系统矩阵 | verified |
| 24 | 平台安全设备指令 | 部到省 | `dataType=2, dataSubType=309` | `register_handler.py`, `data_transfer_service.py` | `/api/detection-tools/registered-search` | `device_cmd_309.json` | current合同/系统矩阵 | verified |
| 25 | 指令统计表上报 | 省到部 | `dataType=1, dataSubType=201` | `api/statistics_report.py`, `statistics_report_resource_service.py`；兼容入口见`routers/outbound.py` | `/api/miit-report/statistics*` | `command_stat_201.json` | 合同与 additional 系统矩阵 | verified |
| 26 | 台账统计表上报 | 省到部 | `dataType=1, dataSubType=202` | `api/statistics_report.py`, `statistics_report_resource_service.py` | `/api/miit-report/statistics*` | additional tests | additional合同/系统矩阵 | verified |
| 27 | 系统漏洞表上报 | 省到部 | `dataType=1, dataSubType=203` | 同接口26及`statistics_report_archive.py` | `/api/miit-report/statistics*` | additional tests | additional合同/系统矩阵 | verified |
| 28 | 下级平台注册 | 双向 | `dataType=2, dataSubType=301` | `routers/outbound.py`, `register_service.py` | 复用平台注册动作与 attempt 查询 | `platform_register_301.json` | 合同、attempt PG与系统矩阵 | verified |
| 29 | 下级平台事件上报 | 省到部 | `dataType=2, dataSubType=303` | `miit_report_device_management_api.py`, `client2.py` | `/api/miit-report/device-management/platform-event*` | `platform_event_303.json` | current合同/系统矩阵 | verified |
| 30 | 下级平台状态上报 | 省到部 | `dataType=2, dataSubType=304` | 同接口29 | `/api/miit-report/device-management/monitor-data` | `platform_status_304.json` | current合同/系统矩阵 | verified |
| 31 | 下级平台日志上报 | 省到部 | `dataType=2, dataSubType=305` | `platform_log_report_service.py`, `miit_report_device_management_api.py` | `/api/miit-report/device-management/platform-logs*` | `platform_log_305.json` | inline/file-backed合同与系统矩阵 | verified |
| 32 | 下级平台文件上传 | 省到部 | `dataType=2, dataSubType=306` | `miit_report_device_management_api.py`, `oss_service.py`, `client2.py` | `/api/miit-report/device-management/report-files*` | `platform_file_306.json` | current合同/系统矩阵 | verified |
| 33 | 文件传输通道 | 双向 | `dataType=0, dataSubType=0` | `routers/inbound.py`, `file_services.py` | 不需要页面资源 | manifest file case | 文件合同、容量与系统矩阵 | verified |

## 共享链路矩阵

| 链路 | 涉及接口 | 本轮状态 | 证据 |
| --- | --- | --- | --- |
| 非加密认证与token生命周期 | 1/2及所有出站 | verified | 认证合同、Backend全量与两条managed矩阵 |
| 统一加密入口、精确路由、ACK、审计与幂等 | 3/5/7/9/10/13/15/17-22/24 | verified | Backend合同、Mock Oracle与managed矩阵 |
| 工单与任务页面闭环、回传、租约和对账 | 3-14 | verified | current/additional系统矩阵与attempt PG测试 |
| 文件元数据、分片、归档、OSS与清理 | 3-14/17-22/27/31-33 | verified | 文件正负例、容量测试与系统矩阵 |
| 测试数据DSL、导入导出与worker | 17-22 | verified | additional合同/系统矩阵 |
| 注册、策略、设备、事件、状态和日志 | 15/16/23/24/28-32 | verified | current/additional系统矩阵 |
| 统计快照与上报 | 25-27 | verified | CRUD、故障恢复与additional系统矩阵 |
| Mock/Acceptance Oracle独立性 | 1-33 | verified | Mock 423、Acceptance 382及独立合同矩阵 |
