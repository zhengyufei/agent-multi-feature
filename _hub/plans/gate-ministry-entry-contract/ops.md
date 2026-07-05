# 运维 - gate-ministry-entry-contract

记录需要在常规 code review 之外检查或执行的部署相关变更。

## 需要部署或重启的服务

- `vul` 后端服务。

## 配置变更

| 配置 | 用途 | 当前风险 |
| --- | --- | --- |
| `SM2_PUBLIC_KEY` | 本平台公钥 | 不能当 caller public key 使用 |
| `SM2_PRIVATE_KEY` | 本平台私钥 | 解密请求和签名需要 |
| `SM2_GROUP_PUBLIC_KEY` | 集团公钥 | `X-Enc-Key-G` 应使用公钥 |
| `SM2_GROUP_PRIVATE_KEY` | 集团私钥 | 不应传到 group public key 参数 |
| caller public key 来源 | 对端公钥 | 需按 org/isp/ctx 或平台注册信息确认 |

## 数据变更

T4 新增 `ministry_message_audit`，用于统一入口原始报文、响应、错误和重复 `orderID` 审计/幂等记录。

- 代码结构：`backend/app/models/ministry_audit.py`
- SQL 结构：`backend/sql/vul.sql` 中 `17A. 工信部统一入口审计/幂等表`
- 本机状态：已在本地 PostgreSQL `vul` 库执行新增表 DDL。
- 迁移提醒：当前仓库没有 Alembic 版本目录；生产/测试/其他环境必须手动应用 `backend/sql/vul.sql` 中新增的 `ministry_message_audit` DDL，否则 T4 审计和幂等保护只能降级或失败。

```sql
-- ministry_message_audit:
-- order_id, endpoint, request_id, route_type, route_sub_type,
-- outer_body, headers, inner_message, response_body,
-- status, error_code, error_text, replay_count,
-- created_at, updated_at
```

## Runtime Tunables

| Setting | Default | Purpose |
| --- | ---: | --- |
| `MINISTRY_FILE_MAX_REQUEST_BYTES` | `12582912` | `/api/ministry/file` multipart 解析前的 ASGI 请求体上限 |
| `MINISTRY_FILE_MAX_CHUNKS` | `100` | 单次文件传输声明分片数上限 |
| `MINISTRY_FILE_MAX_CHUNK_BYTES` | `10485760` | 单个上传分片的加密字节数上限 |
| `MINISTRY_FILE_MAX_TOTAL_BYTES` | `1073741824` | 由分片数和分片大小推导的加密传输总量上限 |
| `MINISTRY_FILE_MAX_EXTRACTED_FILES` | `100` | 解密后 tar.gz 内允许的文件条目数上限 |
| `MINISTRY_FILE_MAX_EXTRACTED_ENTRY_BYTES` | `104857600` | 解密后单个 tar entry 的解压字节数上限 |
| `MINISTRY_FILE_MAX_EXTRACTED_TOTAL_BYTES` | `1073741824` | 解密后 tar.gz 总解压字节数上限 |
| `MINISTRY_AUDIT_RECEIVED_LEASE_SECONDS` | `600` | `ministry_message_audit.status=received` 的租约时间；仅在存在安全业务 fallback 时允许 stale row 被重占 |

部署时应在运行环境或 env file 中调整这些值，并重启 `vul` 后端服务。

## Jobs / Schedules

无新增定时任务。

| Job | 变更 | 备注 |
| --- | --- | --- |
| 无 | 无 | 本 feature 不引入定时任务 |

## 发布顺序

1. 部署统一入口修复。
2. 部署 contract test。
3. 用测试环境规范样例验证 `/api/ministry/receive`。
4. 用测试环境规范样例验证 `/api/ministry/file`。
5. 再让后续郑宇飞接口 feature 接入 gate 验收。

## 回滚清单

- [ ] 保留 direct API 作为内部调试路径。
- [ ] 如果统一入口修复失败，回滚 dispatcher/registry/handler 变更。
- [ ] 如果新增表，回滚 SQL 需保留审计数据导出方案。
- [ ] 回滚后标记后续接口 feature 的 unified entry 验收不可用。
