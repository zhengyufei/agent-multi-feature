# Apifox 旧指令数据说明

来源文件：[raw-apifox-export.json](../source/raw-apifox-export.json)

## 1. 这个文件是什么

这是对方发来的 Apifox 项目导出，项目名为 `资管下发 copy`。导出里包含：

- 1 个接口定义：`POST /api/v1/miit/command`
- 2 条历史调试用例，也就是聊天里说的“去年部侧下发的指令数据”
- 3 段 Apifox common script，也就是聊天里说的“apifox脚本”
- 1 个环境：`开发环境`，baseUrl 为 `http://localhost:8000`

Apifox 历史执行记录中，两条 case 实际打到的是旧路径 `/receiveOrder`，返回 HTTP 200 且 Apifox 标记 `passed=true`。

## 2. 已抽取文件

| 类型 | 名称 | 文件 |
| --- | --- | --- |
| 原始 Apifox 导出 | `资管下发 copy` | [raw-apifox-export.json](../source/raw-apifox-export.json) |
| 抽取索引 | index | [index.json](index.json) |
| 历史指令数据 | 口令字典同步任务，`orderType=2, orderSubType=103` | [case-password-dict-sync-103.json](case-password-dict-sync-103.json) |
| 历史指令数据 | 系统工单排查请求，`orderType=1, orderSubType=3` | [case-system-workorder-check-3.json](case-system-workorder-check-3.json) |
| Apifox 脚本 | 漏管下发指令加密 | [script-vul-command-encrypt.js](script-vul-command-encrypt.js) |
| Apifox 脚本 | 资管下发指令签名计算 | [script-asset-command-sign.js](script-asset-command-sign.js) |
| Apifox 脚本 | 漏管下发文件加密 | [script-vul-file-encrypt.js](script-vul-file-encrypt.js) |

## 3. 历史指令数据摘要

| case | orderID | 路由 | 主要内容 | Apifox 历史记录 |
| --- | --- | --- | --- | --- |
| 成功 | `2-103-1688825291109179392` | `orderType=2, orderSubType=103` | 口令字典同步任务，包含 `tskReqParams` 和 `data` 文件数据 | `/receiveOrder` HTTP 200, passed=true |
| 系统工单排查请求 | `1-3-1690657581837721600` | `orderType=1, orderSubType=3` | 系统工单排查请求，包含 `vulInfoRange`、`vulInfoTktReqParams`、`data` 文件数据 | `/receiveOrder` HTTP 200, passed=true |

## 4. 和当前 feature 的关系

这份 Apifox 文件用于“用去年部侧下发的历史指令数据做回归/冒烟测试”，不是本次 feature 的主交付接口清单。

当前 feature 主交付接口是：

- 3-8、11-12、15、17-19、21-22、24、26-27、29-32

本次本地复测回归接口是：

- 16、20、23、25、28、33；399为负向保护

Apifox 里这两条历史数据对应的是旧指令路由：

- `2-103`：口令字典同步任务
- `1-3`：系统工单排查请求

因此它们适合作为“合主分支后的历史兼容冒烟数据”，但不能替代当前 feature 接口3-8、11-12、15、17-19、21-22、24、26-27、29-32的最终验证结论；最终口径以 [EVIDENCE.md](../../../EVIDENCE.md) 为准。

## 5. 使用时需要注意

1. Apifox 导出接口定义是 `POST /api/v1/miit/command`，历史执行记录是 `/receiveOrder`。
2. 当前本 feature 报告里的部侧入口是 `/api/ministry/receive` 和 `/api/ministry/file`。
3. 直接拿历史 case body 打当前入口之前，需要确认是否要：
   - 继续走旧兼容入口；
   - 或按当前入口信封封装为 `orderID/orgCode/ispCode/ctxCode/reqMsgCnt`；
   - 或使用 Apifox 脚本重新计算签名/加密后再发送。
4. 这份导出里的 common script 已单独抽取，方便在 Apifox 中复制/核对。

## 6. 对聊天内容的理解

对方那段话的意思可以拆成三件事：

1. 代码合并到主分支后，需要用历史部侧下发指令数据做 Apifox 回归测试。
2. `ZnSO4` 需要把去年部侧下发的指令数据给出来，也就是本目录抽取出的两个 case JSON。
3. `ZnSO4` 还需要把 Apifox 脚本给出来，也就是本目录抽取出的三个 script JS。

所以给测试/运维时，可以直接打包 `local-mock-interface-report` 目录，并提示他们重点看：

- [OPS_INTERFACE_GUIDE.md](../../OPS_INTERFACE_GUIDE.md)
- [REPORT.md](../../REPORT.md)
- [本 Apifox 说明](APIFOX_IMPORT_NOTES.md)
- [Apifox 原始导出](../source/raw-apifox-export.json)
