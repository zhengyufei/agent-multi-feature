# VUL Full Review Matrix

| 域 | Backend | Frontend | SQL / Runtime | Reviewer | 状态 |
| --- | --- | --- | --- | --- | --- |
| 启动、配置、日志 | `main.py`、`config.py`、middleware | env、Vite | scheduler、Redis、logging | C | Round 2 review |
| 认证、授权、SSO | auth、deps、JWT、SSO | router、store、request | token、permission | A/C | external contracts recorded; Round 2 review |
| 漏洞、资产、VPT | API/service/model/schema | systemvuln、knowledgebase | 关联表、导入导出 | A/B | Round 1 fixed; Round 2 review |
| 检测任务与工具 | detection task/tool、commands | inspection | 状态机、调度 | A/B | Round 1 fixed; Round 2 review |
| 工单、任务、统计 | work order、task、statistics | vulnreport、相关页面 | attempt、lease、CAS | A/B | Round 2 review |
| 测试数据与文件 | test data、OSS、file transfer | 上传下载组件 | 归档、解压、临时目录 | B/C | Round 2 review |
| 设备与平台证据 | device management、event/log | 对应页面/API | hash、KVS、report file | A/B | focused tests pass; Round 2 review |
| 数据库与 SQL | models、database、services | API 字段消费 | `vul.sql`、ops SQL | B | Round 2 review |
| 密码与外部调用 | SM2/SM4、HTTP client | token/storage | 密钥、TLS、上游配置 | C | code controls fixed; external rotation open |
| 前端安全与合同 | OpenAPI、schema | 全部 views/components | baseURL、部署路径 | A/C | build/contracts pass; Round 2 review |
| 测试真实性 | Backend tests | contract tests | Mock/Acceptance/runner | C | isolation fixes applied; final full pending |
