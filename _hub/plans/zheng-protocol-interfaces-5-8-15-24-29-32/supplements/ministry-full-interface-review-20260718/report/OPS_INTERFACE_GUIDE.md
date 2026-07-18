# 部侧接口运维说明

## 入口总表

| 方向 | Method | URL | 接口 | 说明 |
| --- | --- | --- | --- | --- |
| 部到省 | `POST` | `/provisionOrder` | 1 | 明文认证入口 |
| 部到省 | `POST` | `/api/provisionOrder` | 1 | 兼容认证入口 |
| 部到省 | `POST` | `/api/ministry/receive` | 3/5/7/9/10/13/15/17-22/24 | 加密业务统一入口 |
| 双向 | `POST` | `/api/ministry/file` | 33 | 加密 multipart 文件分片入口 |
| 省到部 | `POST` | `UPSTREAM_ORDER_URL=/provinceAPI/provisionOrderMiit` | 2/4/6/8/11-14 | 工单、任务与认证业务族 |
| 省到部 | `POST` | `UPSTREAM_DEVICE_URL=/provinceAPI/deviceManagementMiit` | 16/23/28-32 | 注册、策略、设备与运行证据业务族 |
| 省到部 | `POST` | `UPSTREAM_STAT_URL=/provinceAPI/businessStatistics` | 25-27 | 统计上报业务族 |
| 省到部 | `POST` | `UPSTREAM_FILE_URL=/provinceAPI/fileMiit` | 33及出站文件内容 | 加密 multipart 文件分片 |

## 认证与加密

- 接口 1/2 使用明文 JSON，字段名采用协议定义的 snake_case；认证响应不携带业务报文加密头。
- 接口 3-32 使用三级业务报文和二级加密信封；接口 33 使用加密元数据与加密文件内容的 multipart 通道。
- `UPSTREAM_*`是后端主动调用部侧的配置路径，不是前端URL；本地Mock已同时监听这些正式路径和通用测试路径。
- 运维日志可以保留完整业务报文用于受控重放，但不得记录 `Authorization`、Cookie、accessToken、SM2/SM4 密钥及认证头。

## 数据库升级

先执行既有 feature 升级脚本，再执行本轮共享出站状态机脚本：

```powershell
psql -v ON_ERROR_STOP=1 -f backend/sql/ops/zheng_protocol_interfaces_feature_upgrade.sql
psql -v ON_ERROR_STOP=1 -f backend/sql/ops/ministry_outbound_attempt_upgrade.sql
```

完整检查、验证和回滚约束见 [ops.md](../../../ops.md#接口-1628293031-出站状态机升级)。

## 生产密钥配置

生产启动前必须由部署系统注入 `JWT_SECRET_KEY`、`PORTAL_SECRET`、`DB_PASSWORD` 和 `SM2_PRIVATE_KEY`，不得使用代码默认值或提交到仓库；`APP_ENV=production` 时缺少任一必填项都会拒绝启动。`SM2_GROUP_PRIVATE_KEY` 仅在省侧承担集团密文解密且实际持有该私钥时注入。上线后按既有密钥托管流程轮换，并确认日志与交付证据不包含这些值。

## 上报状态

- `draft/reporting`：尚未取得确定回执。
- `completed`：部侧成功回执已持久化。
- `failed`：确定未成功，可按页面或运维流程重试。
- `rejected`：部侧明确拒绝，修改业务数据后重新发起。
- `uncertain`：请求可能已到达部侧，禁止直接重发，必须先对账。

接口矩阵与实现位置见 [INTERFACE_MATRIX.md](../INTERFACE_MATRIX.md)。
