# 基础电信企业安全漏洞管理平台接口示例2025-V2.2 - 解析稿

- 源文件: `G:\work\multi-feature_cheng\docs\基础电信企业安全漏洞管理平台接口示例2025-V2.2.docx`
- 解析时间: 2026-07-01 09:53:41
- 说明: 本文件由 docx 正文 XML 自动抽取，适合快速阅读；示例 JSON/表格仍以原 Word 为准。

# 基础电信企业安全漏洞管理平台接口示例

## 范围及目的

本文档用于《基础电信企业安全漏洞管理平台接口规范（2025）》中对接口的具体示例。

## 接口列表

<!-- table 1, rows=28 -->
| 接口类型 | 指令类型 | 接口消息 | 请求方向 |
| --- | --- | --- | --- |
| 认证接口 | 认证 | 获取省平台认证凭证 | 部--->省 |
|  |  | 获取部平台认证凭证 | 省--->部 |
| 指令交互接口 | 工单指令 | 系统漏洞排查/验证/修复/核验工单请求 | 部--->省 |
|  |  | 系统漏洞排查/验证/修复/核验工单回传 | 省--->部 |
|  |  | 产品漏洞排查验证/修复验证工单请求 | 部--->省 |
|  |  | 产品漏洞排查验证/修复验证工单回传 | 省--->部 |
|  | 任务指令 | 产品漏洞预警任务请求 | 部--->省 |
|  |  | 产品漏洞预警任务回传 | 省--->部 |
|  |  | 产品漏洞同步任务 | 部--->省 |
|  |  | 口令字典同步任务 | 部--->省 |
|  |  | 产品漏洞上传任务 | 省--->部 |
|  |  | 口令字典上传任务 | 省--->部 |
|  |  | 跨级联动漏洞排查/验证/核验任务请求 | 部--->省 |
|  |  | 跨级联动漏洞排查/验证/核验任务回传 | 省--->部 |
| 数据传输接口 | 业务统计 | 指令统计表上报 | 省--->部 |
|  |  | 台账统计表上报 | 省--->部 |
|  |  | 系统漏洞表上报 | 省--->部 |
|  | 设备管理 | 下级平台注册 | 省--->部部--->省 |
|  |  | 下级平台策略协商 | 省--->部部--->省 |
|  |  | 下级平台事件上报 | 省--->部 |
|  |  | 下级平台状态消息上报 | 省--->部 |
|  |  | 下级平台日志上报 | 省--->部 |
|  |  | 下级平台文件上传 | 省--->部 |
|  |  | 测试数据交互 | 部--->省 |
|  |  | 平台安全设备注册 | 省--->部 |
|  |  | 平台安全设备查询 | 部--->省 |
| 文件传输接口 | 文件传输 | 二进制文件传输接口 | 省--->部部--->省 |

## 关于数据加密传输的要求

### 整体加密方案概述

对所有传输的数据及文件内容进行加密，请求与响应双向加密，采用 SM2 双公钥+ SM4-GCM 混合加密技术，对核心数据进行密文传输

密钥体系：

SM2 非对称密钥对：部省服务端生成 SM2 密钥对（公钥 PUB_ SM2，私钥 PRI_ SM2）;集团生成SM2 密钥对（公钥 PUB_ SM2_G，私钥 PRI_ SM2_G）

SM4 对称密钥（密钥 A）：客户端临时生成（每次请求不同）

加密后的密钥（密钥 B）：密钥B = SM2_ENCRYPT(PUB_ SM2, 密钥A)，密钥C = SM2_ENCRYPT(PUB_ SM2_G, 密钥A)

传输要素：

请求头/响应头携带：

X-Enc-Key：密钥 B（部与省加密后的 SM4 密钥）

X-Enc-Key-G：密钥 C（部与集团、省与集团加密后的 SM4 密钥，该密钥根据集团要求进行传输，无要求该值为空）

X-Enc-Nonce ：Nonce（SM4-GCM 所需随机数）

X-Enc-Auth-Tag：认证标签（SM4-GCM 生成的完整性校验标签，适用于json数据）

X-Enc-Auth-Tag-File：认证标签（SM4-GCM 生成的完整性校验标签，适用于文件数据）【文件传输接口该值必填，其余接口该值为空】

请求体/响应体携带：

业务数据（JSON）或文件内容加密后的密文

系统完整流程示意图

### 详细流程

#### 准备工作

#### 部、集团、省进行SM2 密钥对（PUB_ SM2 / PRI_ SM2、PUB_ SM2_G/PRI_ SM2_G）的生成和分发工作

客户端加密

<!-- table 2, rows=3 -->
| 请求头示例：POST xxxHost: api.example.comX-Enc-Key: jq82FdKx8SJjD... [Base64编码的密钥B]X-Enc-Key-G: jGsdkljfDKLJGL... [Base64编码的密钥C]X-Enc-Nonce: lk5tR+9ZbVqS... [Base64编码的12字节Nonce]X-Enc-Auth-Tag: oYh67UkJPs8G... [Base64编码的16字节认证标签]X-Enc-Auth-Tag-File: sdgkk4kkh509dfjg... [Base64编码的16字节认证标签]Content-Type: application/json  # 业务接口# ------------------文件接口---------------------Content-Type: multipart/form-data; boundary=boundary123--boundary123Content-Disposition: form-data; name="fileChunk"; filename=" f561aaf6ef0bf14d4208bb46a4ccb3ad_POC文件传输_2_1.tar.gz.bin "Content-Type: application/octet-stream |
| --- |
| 请求体示例：{    "orderID": "1-33-1690657581837721600",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "255a1130960dd9f91ee6976792589fe8"}reqMsgCnt 为加密后的密文如果是文件传输，则需要传递file参数，参数名为fileChunk，内容为加密后的二进制文件（bin格式），以原始tgz压缩文件名+“.bin”作为文件名后缀（例如：f561aaf6ef0bf14d4208bb46a4ccb3ad_POC文件传输_2_1.tar.gz.bin） |
| 加密流程：注意加密生成两个密钥，密钥B作用于部省数据加解密，密钥C作用于集团数据解密 |

服务端解密

<!-- table 3, rows=2 -->
|  |
| --- |
| 注意响应结果同样需要加密处理，加密逻辑同“客户端加密” |

### 关键技术要点说明

SM4-GCM参数

<!-- table 4, rows=5 -->
| 参数 | 要求 | 传输方式 |
| --- | --- | --- |
| 密钥A | 128位随机数（16字节） | 用SM2公钥加密后→密钥B、C |
| Nonce | 96位唯一随机数（12字节） | Base64后放请求头 |
| 认证标签 | 128位完整性签名（16字节） | Base64后放请求头 |
| AAD | 可选附加认证数据（如时间戳等） | 需客户端/服务端一致约定，当前留空即可 |

sign 加密说明：加密要求和之前保持一致，加密的参数范围限定在L2固定参数，包括请求：orderID，ispCode，orgCode，ctxCode

响应：orderID，statusCode，statusText

### 加密数据样例

<!-- table 5, rows=5 -->
| 请求头 | {    "headers": {        "X-Enc-Key": "MzhhNGE1MTZiMmQ1ZTNiNmYxYjY4OTA2ODVkYWM0YmVkYzUzYTYyM2Y3NjMxMWQwZTBjMjJkZDg1N2UyN2MxMjBjZGU0M2RkNTg0OWIwYTkzMjM3NDVkNGNlMjA4YTdlZDlmNTI5MzkyZGQzMDY3NzcyZjYwZGIwY2I1ZDZhODQ3N2NmZDAyOGNkZGU2Zjc4NzIxYmI5NDQ0ZjcyYzAwYWIwYmVlNmU3NGEzNDkzMmUxNzA2Zjk4YzRkYTUyYmVkNmE2MTE5MTA4ZTIwNzExNzdjNmY1MmI1YzUyZTMzMDlkNGRlNjY5Y2U4OGIzZWQ2ZDM0OTJjZmZlZDY5MDBlZQ==",        "X-Enc-Nonce": "U8vksWIkgndKKpzf",        "X-Enc-Auth-Tag": "z2RRDxpdESYm6//2N7aeEA=="        ...    }} |
| --- | --- |
| 请求体密文 | {    "orderID": "1-31-1945357460009263104",    "ispCode": "CMCC",    "ctxCode": 0,    "reqMsgCnt": "yC5K5Umx0nrlShC7H3rJ+BeLEZnTsJMt323X0o9cHsXIVYOtOty8MVqS41oZpgHt9Lzgk/YVH4Xk8/1/ulNh9owPhxVV1KJmkv3CTOGeSNf8lDZ3YQdNhplkfPrIYM87kVBKoTztyE6yY7pTW8ZvQaxda3MMEkgoGHAU+SCh+IYBroR8gof6nV3Nj4dzgGFFUbWQrWQZSXIlZD6gDZLOgxuBr+hwL+Mdu0POk6dNqb3J2evvJ3WusVBNs7gMNMDjWWXvo7TQ/lbPuLsUr2AK2oWKsIGKFY5fepmhG0fGMLdHBRgKRi7t1S60jcuRALSdwe6UszIHnPp3ScWS+OHqIFu7qRaHUJHEoCOrKYDqSyE/t0dwLqivc92cHfpX4KDmSXFhE+2+ujZmSvla9cZg/07czgGDueDO+qTmto5bngOsfXLqSefcDWpOlZVS/DUr42cI6PNWcvWVb2edhYlgGLIUayI511QnIa52ze/oP0OzVaRFB+htzyDT0QuJ2oIl0qC5rqP9jBftLsbvXGpHuk0YE30CeXIJ3Up9wr/9WSuEV6hAEafRV+F6zPPXV5JDlx7ke0sF1pMKQF0dPmlFLowgOMg12PJ3nzHwfBMkZMkdtr2LqsNU8z8agNAcTrA0xLmpyRNIh18bPyfgfUBazuke5GknZjtNfooMPR5aPyup++WRVFp/sRQdUgAiX4QXufINnQY9NpFqHmpkUyRH3xNssJ+xxpsizKBSnJSj4RDVxKhnDRq9XiPJs1XSiSGlo43uh2f04tU98Kl9Yo33cq33yGlV6Nm9H06t0S1I0MsldL9LgUB83TATzuVt0mVP28EprzgCKgN1qLfIXT1sDIhQczZmfKG/3mAsRkwu6UdHoOj8+8iKq5YixrKqA/vjXq8HL2Wy1FAMghNAVUI+HAK2Lg7Kad0=",    "orgCode": "610000"} |
| SM2公私钥 | {"public_key": "f0ee3cd43967855bc7d85efbcb076762291c606ebed68224f7e2fccab0c5903f23cdda03505e64337d150c035426ff2f2030bf277720506cf02a0316733a8866", "private_key": "26d46996f1cc142289e9d5d714bcc9ee578fdc03facb2cecc4d59622faacd1a3"} |
| 请求体明文(reqMsgCnt) | {    "vulInfoRange": "KHZ1bEtleXMudnVsTmFtZSBsaWtlICclJU9yYWNsZSBXZWJMb2dpYyBTZXJ2ZXIg5a6J5YWo5ryP5rSeKENWRS0yMDIxLTI3NTY4KSUlJykgQU5EICAoYXNzZXRJbmZvUmFuZ2UubmFtZSBsaWtlICclJea1i+ivlUFTU0VUJSUnKSBBTkQgKHZ1bEluZm9TdGF0PTApIEFORCAodnVsSW5mb0lEICE9Jy0xJyk=",    "orderSubType": 31,    "procTime": "20250711112440-20250718112440",    "pwDictRange": "Tm9uZQ==",    "vulInfoTktReqParams": {        "tktVulNum": 2,        "vptModID": "123",        "procMethod": 1080,        "dstTktRole": 6,        "srcTktRole": 6,        "tktPriority": 3,        "tktSLA": "30, 70",        "tktInfo": "\\u6d4b\\u8bd5\\u8bf4\\u660e",        "tktAstNum": -1    },    "sign": "67a8bb94e3db1d0823a968e3ecad0a87b5d1f29ad8f85b5adf50bb7cd40932f3",    "timePerd": {        "unit": 1,        "perd": 1    },    "orderType": 1,    "timeStamp": "1752644375"} |
| 解密步骤概述 | base64解码请求头中各项参数和reqMsgCnt，使用sm2私钥解密X-Enc-Key得到sm4密钥，利用sm4密钥+ X-Enc-Nonce+ X-Enc-Auth-Tag+ reqMsgCnt得到明文；可参考注意事项中reqMsgCnt/ rspMsgCnt 处理逻辑 |

## 接口示例信息

### 接口1 : 获取省平台认证凭证

<!-- table 6, rows=4 -->
| 请求URL | https://省平台地址/provisionOrder |
| --- | --- |
| 请求体 | {    "orgCode": "150000",    "ispCode": "CM","public_key": "13687939920db006e16c0536be6a9dfc8052c9faf6c41eb23e12d782dd3340f976706667763bf2993d95b60721ef0413ea60860e9c34da754cd44134755348a82a690476424e85e9e84323c72870c86e993a65c538af9f23452a112b0aadcce236e65ef1a3917486c7baee49e972afda366c4970fd2262f77bd84a3168f97929d8ad44c0f23bbea3b349d1c9c502a0be269b5800bdf2df657bf71ca96b9495765","ip": "1.1.1.1",    "domain": "pname.com"} |
| 响应体 | {    "access_token": "hDmRGTihRJeEigNOkfBN6g",    "expires_in": 3600,    "refresh_token": "bXTp7cPgTMmw4Pd7R2toIQ"} |
| 说明 | 本接口不做加密传输处理，有关要求请求头信息置空即可，除认证接口外，其余业务相关接口和文件传输接口均需要做传输加密处理 |

### 接口2 : 获取部平台认证凭证

<!-- table 7, rows=4 -->
| 请求URL | https://部侧地址/provisionOrder |
| --- | --- |
| 请求体 | {    "orgCode": "150000",    "ispCode": "CM",    "public_key": "13687939920db006e16c0536be6a9dfc8052c9faf6c41eb23e12d782dd3340f976706667763bf2993d95b60721ef0413ea60860e9c34da754cd44134755348a82a690476424e85e9e84323c72870c86e993a65c538af9f23452a112b0aadcce236e65ef1a3917486c7baee49e972afda366c4970fd2262f77bd84a3168f97929d8ad44c0f23bbea3b349d1c9c502a0be269b5800bdf2df657bf71ca96b9495765",    "ip": "1.1.1.1",    "domain": "pname.com"} |
| 响应体 | {    "access_token": "hDmRGTihRJeEigNOkfBN6g",    "expires_in": 3600,    "refresh_token": "bXTp7cPgTMmw4Pd7R2toIQ"} |
| 说明 | 本接口不做加密传输处理，有关要求请求头信息置空即可，除认证接口外，其余业务相关接口和文件传输接口均需要做传输加密处理 |

### 接口3：系统漏洞排查/验证/修复/核验工单请求

<!-- table 8, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | 请求参数（说明相同，以下接口不再赘述）：{    "orderID": "1-33-1690657581837721600",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "255a1130960dd9f91ee6976792589fe8"} |
|  | 请求参数中reqMsgCnt base64解密后的明文数据（说明相同，以下接口不再赘述）：{    "vulInfoRange": " KHZ1bEtleXMudnVsTmFtZSBsaWtlICIlQ1ZFJSIgKSBvciAoYXNzZXRJbmZvUmFuZ2UuYXNzZXROYW1lIGxpa2UgIiXpnbbmoIclIik",    "orderSubType": 33,    "procTime": "20230803181859-20230810181859",    "orderType": 1,    "sign": "74f33d6e7f0c88108f3139186b6874ed23b59c2a0413c60dd59125ebb53ca47f",    "timePerd": {        "unit": 1,        "perd": 1    },    "vulInfoTktReqParams": {        "vptModID": "b3ddbc502e307665f346cbd6e52cc10d",        "srcTktRole": 6,        "dstTktRole": 6,        "dstVulInfoStat": [            -1,            -1,            -1,            -1,            5,            -1,            -1,            -1,            9,            -1        ],        "procMethod": 105,        "tktPriority": 3,        "tktVulNum": 2,        "tktAstNum": 1,        "tktSLA": "30,70",        "tktInfo": "附加说明"    },    "timeStamp": "1691058006",    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 2,                "reserved": ""            }        ]    }} |
| 响应体 | 响应参数（说明相同，以下接口不再赘述）：{    "orderID": "1-33-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "9f8e135d999c422d07279dcc2ae37d8f"} |
|  | 响应参数中rspMsgCnt  base64解密后的明文数据（说明相同，以下接口不再赘述）：{    "orderType": 1,    "orderSubType": 33,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | 部平台请求中参数：pwDictRange口令字典范围与vulKeys产品漏洞范围二选一，如果pwDictRange下发且有值，则认为是口令相关；vulInfoRange下复合参数叶节点和叶子节点间使用“.”进行连接；表达式要求：连接符使用小写；一级节点支持and操作，且一级节点用英文括号进行逻辑分组；二级节点支持and、or、in、not in等常规操作；vulKeys、assetInfoRange、vulInfoStat必传，其余非必传；复合结构中需支持一级节点检索。表达式内容示例：(vulKeys.vulID = 'MVM-2019-1696145560773468160' or vulKeys.vulName like '%linux%')and (assetInfoRange.state !=3)and (vulInfoStat = 2)and (vulInfoID = 'vid_0001')vulInfoStat参数值说明：  vulInfoStat in (0,1) 表示查询状态为 0、1 的漏洞  vulInfoStat = -1 表示该条件无效，即查询全部的漏洞，包括在此之前被发现和未被发现的漏洞vulKeys参数值说明：  如果下发口令字典的查询条件，即pwDictRange存在且不为空，则不对vulKeys进行查询，表达式参考值为 (vulKeys is null)    其他接口查询条件类似，不再赘述procMethod：下发可指定【台账类别编码/处置代码】，比如 108，102；响应则需要说明具体的处置方式，比如 1020、1021srcvulInfoStat 参数不会下发，漏洞源状态的筛选根据 vulInfoStat 的要求处置timePerd：下级单位可按照指定的周期上报处置的进度其中系统漏洞回传工单中 vulInfoTktRspParams->transID 按照序号上报通过orderID,orderType,orderSubType对工单类型进行区分vptModID 在修复工单中会指定该值系统漏洞工单不同业务场景下对应的漏洞目标状态及处置方式说明参考，具体以实际下发内容为准系统漏洞工单业务系统漏洞源状态系统漏洞目标状态处置方式排查潜在预警/不指定初始发现1020 指纹插件（远程版本扫描）<br>1021 POC插件<br>1022 漏洞扫描（混合）<br>1023 （人工）线下导入<br>1024 （人工）本地发现<br>1027 登录扫描<br>1028 连通性检测<br>1030 字典组合暴破<br>1031 规则猜测暴破<br>1032 配置文件分析验证初始发现已验证有效<br>已验证误报<br>验证失败1026 交叉扫描验证<br>1040 EXP漏洞利用修复已验证有效已修复<br>修复失败1050 补丁修复<br>1051 等效防护修复<br>1052 连通性阻断(离线使用）<br>1053 资产下线核验已修复核验修复<br>核验未修复<br>核验失败1030 字典组合暴破<br>1031 规则猜测暴破<br>1032 配置文件分析<br>1060 修复核验自适应扫描<br>1061 攻击模拟漏洞扫描注：暂定BAS规范未下发前，处置方式为“修复核验自适应扫描”时，格式同系统漏洞排查、弱口令扫描日志格式。工单下发指定处置方式 106，下级单位处置漏洞上报日志格式参考【系统漏洞排查、弱口令扫描日志】，具体表现方式为台账日志logInfoReqParams- logType值为1060，其漏洞实际处置漏洞方式为102/103类，表现为系统漏洞srcMethod值为1020等；除此之外，其他处置方式下，台账日志类型与系统漏洞处置方式保持一致对应关系。 |

### 接口4：系统漏洞排查/验证/修复/核验工单回传

<!-- table 9, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "1-43-1688825291109179392",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "18950bd8e5287723a95518d72453d845"} |
|  | {    "orderType": 1,    "orderSubType": 43,    "timeStamp": "1687313363",    "sign": "7228f673f6d7a76e079031a33872b5822a62bf0a57734f823f66a7af306a6f03",    "vulInfoLst": {        "vulNum": 1,        "engLst": {            "engNum": 1,            "engDevs": [                {                    "engHash": "981079dd51f925ffb668b493a73ed51e",                    "engType": 32                }            ]        },        "comVulLst": [            {                "vulID": "MVM-2019-1696145560773468160",                "assetNum": 1,                "instVulLst": [                    {                        "vulInfoID": "15718153285797232116411",                        "vulInfoStat": 5,                        "lvRsn": 1,                        "remedTime": " 1日",                        "assetID": "56546841kk",                        "assetLclId": "lcl_i0801",                        "assetName": "资产名0801",                        "vulAddrType": 1,                        "vulNetAddr": "https://www.baidu.com",                        "vulTransProto": "TCP",                        "vulPort": 80,                        "vulSvc": "nginx",                        "transferTime": "1647530234",                        "isAccess": 0,                        "logIDLst": "9317eb0b8fe2349f6635c4282c068c63,3e8ce27a4e8d0d5d3907bd1afa36a090,64004768e9438af7a233cbf3f900da59",                        "srcMethod": 1050,                        “unitType”: “0101”,                        "vulInstCpe": "",                        "vulInstVendor": "CMCC",                        "vulInstClass": 1,                        "vulInstName": "应用软件",                        "vulInstVer": "1.0",                        "vulInstRunPath": "",                        "vulInstFilePath": "",                        "vulInstFileLoc": "",                        "vulInstOsType": "windows",                        "vulInstOsNameVer": "windows10",                        "vulInstOsVendor": "微软",                        "vulInstOsCpe": "",                        "vulInstDevNameVer": "",                        "vulInstDevVendor": "",                        "vulInstDevCpe": "",                        "assetOwnerinfo": "张三,10086",                        "vulPriorVal": 1.0,                        "vulPriorLvl": 1,                        "vulPriorMID": "64004768e9438af7a233cbf3f900da59"                    }                ]            }        ]    },    "vulInfoTktRspParams": {        "srcTktRole": 4,        "srcTktProcer": "1",        "srcTktProcerDept": "NA",        "dstTktRole": 4,        "transID": "",        "prcVulNum": 1,        "toPrcAstNum": 1,        "prcAstNum": 1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            99        ],        "exRsnNumLst": [            0,            0,            0,            0,            0,            0,            0,            1000        ],        "dstVulInfoStat": [            -1,            -1,            -1,            -1,            -1,            6,            7,            8,            9,            -1        ],        "sucVulInfoNum": [            -1,            -1,            -1,            -1,            -1,            6,            7,            8,            9,            -1        ],        "tktResult": 1,        "tktInfo": "工单说明0801 14:58",        "logNum": 1    },    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 4,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "1-43-1688825291109179392",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "ed77eefb59a7e9a311bd706b792359b1"} |
|  | {    "orderType": 1,    "orderSubType": 43,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | 返回数据中产品漏洞、口令缺陷等脆弱性个数，漏洞和口令缺陷二选一组件分类判断操作系统、应用软件或中间件通过vulInstClass字段判断orderID中19位字符使用系统漏洞工单下发的orderID中19位字符lvRsn 与 remedTime只要当前系统漏洞的状态为“修复失败、核验未修复”，则需要上报修复原因；只要当前系统漏洞的状态为“已修复、核验修复”，则需要上报修复耗时；其他情况下该字段可以为空。不必传参数无数据不携带即可（同其他接口）。回传系统漏洞列表（vulInfoLst）为空且必传传递格式如下（同其他接口）："vulInfoLst": { # 系统漏洞列表"vulNum": 0,"comVulLst": [] # 产品漏洞列表}vulPriorMID 如果如果有评分，则需要指定模型标识vulPriorVal 、vulPriorLvl 赋值需要遵循《信息安全技术—网络安全漏洞分类分级指南》（GB/T 30279-2020） |

### 接口5：产品漏洞排查验证/修复验证工单请求

<!-- table 10, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "1-11-1688853924397850624",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "b605cfddbb912a947d12b428b1df51b8"} |
|  | {    "orderType": 1,    "orderSubType": 11,    "timeStamp": "1688025016",    "sign": "d4c3e063da16a795eb8f9107ebbb5ed7e662c27fa193fa5c805c6f742e9d3c88",    "procTime": "20210515121022-20210519121022",    "vulRange": " dnVsTmFtZSBsaWtlICclJUNWRS0yMDIxJSUn",    "vulTktReqParams": {        "procMethod": 107,        "srcTktRole": 0,        "dstTktRole": 1,        "dstVulStat": 1,        "tktPriority": 1,        "tktSLA": 100,        "tktVulNum": 1,        "tktInfo": "HHHH"    },    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 1,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "1-11-1688853924397850624",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "834a301cd494c43d2fc4ef4fdedb83bc"} |
|  | {    "orderType": 1,    "orderSubType": 11,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | 通过orderID,orderType,orderSubType对工单类型进行区分不同业务场景下对应的漏洞目标状态及处置方式说明参考，具体以实际下发内容为准产品漏洞工单产品漏洞目标状态（下发）产品漏洞目标状态（回传）处置方式排查验证已验证有效已验证有效<br>已验证无效<br>已核验有效<br>已核验无效1070 本地动态核验<br>1071 静态代码审计修复验证补丁验证有效补丁验证有效<br>补丁验证无效<br>补丁核验有效<br>补丁核验无效1070 本地动态核验<br>1071 静态代码审计 |

### 接口6：产品漏洞排查验证/修复验证工单回传

<!-- table 11, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "1-21-1688853924397850624",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "3b46d64fc15bdb0e6de653322b2c3469"} |
|  | {    "orderType": 1,    "orderSubType": 21,    "timeStamp": "1661248049",    "sign": "3a94b52939055f898bdfe703ca628acd95ec595bab874920591eb7a54ee1ab11",    "vulTktRspParams": {        "srcTktRole": 1,        "srcTktProcer": "NA",        "srcTktProcerDept": "NA",        "dstTktRole": 6,        "prcVulNum": 1,        "dstVulStat": [            -1,            -1,            -1,            -1,            -1,            5,            6,            7,            8,            9,            -1        ],        "sucVulNum": [            0,            1,            1,            1,            1,            0,            0,            0,            0,            0,            0        ],        "tktResult": 1,        "tktInfo": ""    },    "vulIdLst": {        "idLst": [            "MVM-2019-1696145560773468160",            "MVM-2023-1710931130716397568"        ],        "vulNum": 2    },    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 3,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "1-21-1688853924397850624",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "6e936add44c9fff8f28d8450a0bca037"} |
|  | {    "orderType": 1,    "orderSubType": 21,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | orderID中19位字符使用产品漏洞工单下发的orderID中19位字符dstVulStat：产品漏洞验证工单请求和产品漏洞验证工单回传dstVulStat，一个是单值一个是数组；工单请求中，待处置状态只会包括一种状态（已验证有效、已核验有效）；工单响应中，需要上报当前工单覆盖的所有产品漏洞，目标状态也包括多种，同时需要反馈到达目标状态的产品漏洞个数。tktResult：如果工单响应覆盖的产品漏洞其状态全部为工单下发的dstVulStat状态，则为全部成功；如果产品漏洞状态没有一条为工单下发的dstVulStat状态，则为全部失败； |

### 接口7：产品漏洞预警任务

<!-- table 12, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-101-1690657581837721600",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "0572eacc9f8767bedbbe505d8d512110"} |
|  | {    "vulInfoRange": " KHZ1bEtleXMudnVsTmFtZSBsaWtlICIlQ1ZFJSIgKSBvciAoYXNzZXRJbmZvUmFuZ2UuYXNzZXROYW1lIGxpa2UgIiXpnbbmoIclIik",    "orderSubType": 101,    "procTime": "20230803171130-20230810171130",    "tskReqParams": {        "procMethod": 108,        "seq": 1,        "tskScn": 2,        "rng": 1,        "tskPriority": 1,        "tskInfo": "",        "astUnitNum": -1,        "transID": "Mw5I/DhpTyeq1aKD8uwtNQ"    },    "orderType": 2,    "sign": "6bea1c6ae5deeb23487e45b56eb934656b2c34c507be418a6241640fc314b4a7",    "timePerd": {        "unit": 1,        "perd": 1    },    "timeStamp": "1691053918"} |
| 响应体 | {    "orderID": "2-101-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "1806d1d544af4a28a8ef3655cec458f0"} |
|  | {    "orderType": 2,    "orderSubType": 101,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 |  |

### 接口8：预警任务回调

<!-- table 13, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-101-1688825291109179392",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "aeaa7dbfc916f0f90d39dde002e988c3"} |
|  | {    "orderType": 2,    "orderSubType": 101,    "timeStamp": "1687313363",    "sign": "f8c14b63feb90675e6d3b4afb76abe711f13e3808cf6d3a94281f485d37a17df",    "vulInfoLst": {        "vulNum": 1,        "comVulLst": [            {                "vulID": "MVM-2019-1696145560773468160",                "assetNum": 1,                "instVulLst": [                    {                        "vulInfoID": "15718153285797232116411",                        "srcMethod": 1080,                        "logIDLst": "9317eb0b8fe2349f6635c4282c068c63,3e8ce27a4e8d0d5d3907bd1afa36a090,64004768e9438af7a233cbf3f900da59",                        "vulInfoStat": 0,                        "lvRsn": 1,                        "remedTime": " 1日",                        "assetID": "56546841kk",                        "assetLclId": "lcl_i0801",                        "assetName": "资产名0801",                        "vulAddrType": 1,                        "vulNetAddr": "https://www.baidu.com",                        "vulTransProto": "TCP",                        "vulPort": 80,                        "vulSvc": "nginx",                        "transferTime": "1687317164",                        "isAccess": 0,                        “unitType”: “0101”,                        "vulInstCpe": "",                        "vulInstVendor": "CMCC",                        "vulInstClass": 1,                        "vulInstName": "应用软件",                        "vulInstVer": "1.0",                        "vulInstRunPath": "",                        "vulInstFilePath": "",                        "vulInstFileLoc": "",                        "vulInstOsType": "windows",                        "vulInstOsNameVer": "windows10",                        "vulInstOsVendor": "微软",                        "vulInstOsCpe": "",                        "vulInstDevNameVer": "",                        "vulInstDevVendor": "",                        "vulInstDevCpe": "",                        "assetOwnerinfo": "张三,10086",                        "vulPriorVal": 1.0,                        "vulPriorLvl": 1,                        "vulPriorMID": "3e8ce27a4e8d0d5d3907bd1afa36a230"                    }                ]            }        ]    },    "tskRspParams": {        "tskProcIndication": 100,        "prcVulNum": -1,        "prcPwNum": -1,        "toPrcAstNum": 1,        "prcAstNum": 1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            99        ],        "exRsnNumLst": [            0,            0,            0,            0,            0,            0,            0,            1000        ],        "logNum": 1    },    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 3,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "2-101-1688825291109179392",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "bfff25836f5ab5b246ea91d097e296bd"} |
|  | {    "orderType": 2,    "orderSubType": 101,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | orderID同预警任务下发的orderID |

### 接口9：产品漏洞同步任务

<!-- table 14, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-102-1690657581837721600",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "c6dfcb521623167e7dd7602a2a9f6d33"} |
|  | {    "orderSubType": 102,    "tskReqParams": {        "seq": 1,        "tskScn": 1,        "rng": 1,        "tskPriority": 1,        "tskInfo": "test",        "transID": "BcfaLV8vSDirkpPvDKOr5Q"    },    "timeStamp": "1691130640",    "sign": "eb57471f20bdbc871b9e913be944d80f775590510d86b051fa1caa45481ea800",    "vulLst": {        "keyLst": [            {                "bslDate": "2023-08-04",                "assetType": "cpe:2.3:a:apache:log4j:1.2:-:*:*:*:*:*:*",                "orgVulID": "CVE-2025-27817",                "vulType": 24,                "vulName": " Gauntlet防火墙溢出",                "srcMethod": 1024,                "bslVulVal": 123.0,                "numOrg": 1,                "remed": "123",                "lclID": "-1",                "fixLnk": "",                "numAfftCmpt": 1,                "rsvdDesc": "",                "vulLevel": 5,                "vulDesc": "123",                "pubOrgInfo": [                    {                        "pubVulVal": 3.0,                        "pubOrgID": "A02",                        "pubVulID": "5201314",                        "pubDate": "2023-08-08"                    }                ],                "vulID": "MVM-2023-1687323194505175040",                "vulPocDesc": "NAI Gauntlet防火墙中所带的过滤软件",                "afftCmptInfo": [                    {                        "cmptVendor": "组件厂商a",                        "cmptName": "组件名a称",                        "cmptVer": "组件版a本",                        "cmptClass": 2                    }                ],                "vulStat": 1,                "expPath": 1            }        ],        "vulNum": 1    },    "orderType": 2,    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "POC_MVM-2023-1687323194505175040.py",                "dataType": "file",                "objectID": "MVM-2023-1687323194505175040",                "svcType": 6,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "2-102-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "a7125c6db31abe3a6e94491ed21f4cd3"} |
|  | {    "orderType": 2,    "orderSubType": 102,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tskRspParams": {        "tskProcIndication": 100,        "logNum": -1,        "prcVulNum": -1,        "prcPwNum": -1,        "toPrcAstNum": 1,        "prcAstNum": 1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ],        "exRsnNumLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ]    }} |
| 说明 | 如果产品漏洞同步任务跟随部侧产品漏洞验证工单一起下发，则orderID与产品漏洞验证工单orderID中 19 位随机数保持一致。 |

### 接口10：口令字典同步任务

<!-- table 15, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-103-1688825291109179392",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "526cef5d5b89951e1b2b8b35786e4712"} |
|  | {    "orderSubType": 103,    "tskReqParams": {        "seq": 1,        "tskScn": 0,        "rng": 1,        "tskPriority": 1,        "tskInfo": "数据同步",        "transID": "uRCkC/HASIaiYLPFoxySYQ"    },    "orderType": 2,    "sign": "c1a500deede1326bb2d31768a8caa77cfe3b24b3d579c0635891bedd187eb746",    "timeStamp": "1691129348",    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 8,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "2-103-1688825291109179392",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "add81b007c6da8a2bf1eb98931217656"} |
|  | {    "orderType": 2,    "orderSubType": 103,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tskRspParams": {        "tskProcIndication": 100,        "logNum": -1,        "prcVulNum": -1,        "prcPwNum": -1,        "toPrcAstNum": 1,        "prcAstNum": 1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ],        "exRsnNumLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ]    }} |
| 说明 |  |

### 接口11：产品漏洞上传任务

<!-- table 16, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-104-1688825291109179392",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "09b4eafdf99e23b43134ad96e293f57d"} |
|  | {    "orderType": 2,    "orderSubType": 104,    "timeStamp": "1661247337",    "sign": "3eab6948f0fe3dd2c59b7de1d3e6edcbda634e2373cb876ef2669aaf00d0f24a",    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 6,                "reserved": ""            }        ]    },    "vulLst": {        "keyLst": [            {                "bslDate": "2023-08-04",                "assetType": "cpe:2.3:a:apache:log4j:1.2:-:*:*:*:*:*:*",                "orgVulID": "CVE-2025-27817",                "pubDate": "2023-08-04",                "vulType": 24,                "vulName": " Gauntlet防火墙溢出",                "bslVulVal": 123.0,                "numOrg": 1,                "remed": "123",                "lclID": "-1",                "fixLnk": "",                "numAfftCmpt": 1,                "rsvdDesc": "",                "vulLevel": 5,                "vulDesc": "123",                "pubOrgInfo": [                    {                        "pubVulVal": 3.0,                        "pubOrgID": "A02",                        "pubVulID": "5201314",                        "pubDate": "2023-08-08"                    }                ],                "vulID": "MVM-2023-1687323194505175040",                "vulPocDesc": "NAI Gauntlet防火墙中所带的过滤软件",                "afftCmptInfo": [                    {                        "cmptVendor": "组件厂商a",                        "cmptName": "组件名a称",                        "cmptVer": "组件版a本",                        "cmptClass": 2                    }                ],                "vulStat": 1,                "srcMethod": 1080,                "expPath": 1            }        ],        "vulNum": 1    },    "tskReqParams": {        "tskPriority": 1,        "transID": "1",        "rng": 2,        "seq": 1,        "tskScn": 0,        "tskVulNum": 1,        "tskInfo": "任务描述"    }} |
| 响应体 | {    "orderID": "2-104-1688825291109179392",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "73c500f4aba2336a349d245515963a11"} |
|  | {    "orderType": 2,    "orderSubType": 104,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tskRspParams": {        "tskProcIndication": 100,        "logNum": -1,        "prcVulNum": -1,        "prcPwNum": -1,        "toPrcAstNum": 1,        "prcAstNum": 1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ],        "exRsnNumLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ]    }} |
| 说明 | 下级平台请求部侧如果产品漏洞同步任务跟随部侧产品漏洞验证工单一起下发，且orderID与产品漏洞验证工单orderID中 19 位随机数保持一致。处置完该工单sql范围中的产品漏洞，将这些产品漏洞上报时，orderID与部侧下发的orderID中 19 位随机数保持一致。不是情况1的时上报产品漏洞，orderID随机且在当前省侧平台唯一即可 |

### 接口12：口令字典上传任务

<!-- table 17, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-105-1688825291109179392",    "orgCode": "110000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "b66a4d530358ba8043d5625418d4476d"} |
|  | {    "orderType": 2,    "orderSubType": 105,    "timeStamp": "1661257338",    "sign": "1ab48392a2abd1daf957f83bbbbe96ab417f6b2c861037649e7e3ab76bea7118",    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 8,                "reserved": ""            }        ]    },    "tskReqParams": {        "tskPriority": 1,        "transID": "3b12034c22de11edb273000c29b8fcc7",        "rng": 2,        "seq": 1,        "tskScn": 0,        "tskInfo": "任务描述"    }} |
| 响应体 | {    "orderID": "2-105-1688825291109179392",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "ef77338cbff8bc2d2f78e71f2a34d287"} |
|  | {    "orderType": 2,    "orderSubType": 105,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tskRspParams": {        "tskProcIndication": 100,        "logNum": -1,        "prcVulNum": -1,        "prcPwNum": -1,        "toPrcAstNum": 1,        "prcAstNum": 1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ],        "exRsnNumLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ]    }} |
| 说明 | data文件传输中数据格式为：{        "pwDictNum":2,        "pwLst": [            {                "pwDictID": 45,                 "pwProto":"0",                "pwDTitle": "ACTIVEMQ默认用户",                "pwDictType": 1,                "pwData": "W3sncHdEaWN0SUQnOiA0NSwgJ3B3RFRpdGxlJzogJ0FDVElWRU1RXHhlOVx4YmJceDk4XHhlOFx4YWVceGE0XHhlN1x4OTRceGE4XHhlNlx4ODhceGI3JywgJ3B3RGljVHlwZSc6IDF9XQ=="            },            {                "pwDictID": 48,                 "pwProto":"0",                "pwDTitle": "SFTP默认用户",                "pwDictType": 1,                "pwData": "W3sncHdEaWN0SUQnOiA0OCwgJ3B3RFRpdGxlJzogJ1NGVFBceGU5XHhiYlx4OThceGU4XHhhZVx4YTRceGU3XHg5NFx4YThceGU2XHg4OFx4YjcnLCAncHdEaWNUeXBlJzogMX1d"            }        ]    } |

### 接口13：跨级联动漏洞排查/验证/核验任务请求

<!-- table 18, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-1061-1690657581837721600",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "1d0d3b7ee39d5129bb27ed76e05d5647"} |
|  | {    "vulInfoRange": " KHZ1bEtleXMudnVsTmFtZSBsaWtlICIlQ1ZFJSIgKSBvciAoYXNzZXRJbmZvUmFuZ2UuYXNzZXROYW1lIGxpa2UgIiXpnbbmoIclIik",    "orderSubType": 1061,    "procTime": "20230804160018-20230811160018",    "tskReqParams": {        "seq": 1,        "tskScn": 4,        "rng": 1,        "tskPriority": 1,        "tskInfo": "",        "procMethod": 108,        "astUnitNum": 2,        "tskVulNum": 1,        "tskAstNum": 1,        "transID": "bIpS9O3hTcOSQcWdYpfHMg"    },    "orderType": 2,    "engLst": {        "engNum": 2,        "engDevs": [            {                "engHash": "981079dd51f925ffb668b493a73ed51e",                "engType": 1            }        ]    },    "sign": "7b463a3644762f5826a749f204ffeb6af7a01d27c0bc648948b38b60e4d284b4",    "timePerd": {        "unit": 1,        "perd": 1    },    "timeStamp": "1691136064"} |
| 响应体 | {    "orderID": "2-1061-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "0da9d6e066d16ea1664e8043d8c649e6"} |
|  | {    "orderType": 2,    "orderSubType": 1061,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | 通过orderID,orderType,orderSubType对工单类型进行区分不同业务场景下对应的漏洞目标状态及处置方式说明参考，具体以实际下发内容为准跨级任务系统漏洞目标状态处置方式排查初始发现1020 指纹插件（远程版本扫描）<br>1021 POC插件<br>1022 漏洞扫描（混合）<br>1023 （人工）线下导入<br>1024 （人工）本地发现<br>1027 登录扫描<br>1028 连通性检测<br>1030 字典组合暴破<br>1031 规则猜测暴破<br>1032 配置文件分析验证已验证有效<br>已验证误报<br>验证失败1026 交叉扫描验证<br>1040 EXP漏洞利用核验核验修复<br>核验未修复<br>核验失败1030 字典组合暴破<br>1031 规则猜测暴破<br>1032 配置文件分析<br>1060 修复核验自适应扫描<br>1061 攻击模拟漏洞扫描astUnitNum：指定结果为2 表示按照扫描资产的范围要求扫描的总IP数为10，以IP的粒度对扫描资产进行拆分，单次扫描的资产数为 2，则下级单位需划分5个扫描任务，同时记录5个扫描台账日志 |

### 接口14：跨级联动漏洞排查/验证/核验任务回传

<!-- table 19, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-1061-1690657581837721600",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "b8b7ee33c65508c1e206e3451c3e47d1"} |
|  | {    "orderType": 2,    "orderSubType": 1061,    "timeStamp": "1687313363",    "sign": "f8c14b63feb90675e6d3b4afb76abe711f13e3808cf6d3a94281f485d37a17df",    "vulInfoLst": [        {            "vulNum": 1,            "engLst": {                "engNum": 1,                "engDevs": [                    {                        "engHash": "981079dd51f925ffb668b493a73ed51e",                        "engType": 32                    }                ]            },            "comVulLst": [                {                    "vulID": "MVM-2019-1696145560773468160",                    "assetNum": 1,                    "instVulLst": [                        {                            "vulInfoID": "15718153285797232116411",                            "vulInfoStat": 0,                            "lvRsn": 1,                            "logIDLst": "9317eb0b8fe2349f6635c4282c068c63,3e8ce27a4e8d0d5d3907bd1afa36a090,64004768e9438af7a233cbf3f900da59",                            "remedTime": " 1日",                            "assetID": "56546841kk",                            "assetLclId": "lcl_i0801",                            "srcMethod": 1080,                            "assetName": "资产名0801",                            "vulAddrType": 1,                            "vulNetAddr": "https://www.baidu.com",                            "vulTransProto": "TCP",                            "vulPort": 80,                            "vulSvc": "nginx",                            "transferTime": "1687317164",                            "isAccess": 0,                            “unitType”: “0101”,                            "vulInstCpe": "",                            "vulInstVendor": "CMCC",                            "vulInstClass": 1,                            "vulInstName": "应用软件",                            "vulInstVer": "1.0",                            "vulInstRunPath": "",                            "vulInstFilePath": "",                            "vulInstFileLoc": "",                            "vulInstOsType": "windows",                            "vulInstOsNameVer": "windows10",                            "vulInstOsVendor": "微软",                            "vulInstOsCpe": "",                            "vulInstDevNameVer": "",                            "vulInstDevVendor": "",                            "vulInstDevCpe": "",                            "assetOwnerinfo": "张三,10086",                            "vulPriorVal": 1.0,                            "vulPriorLvl": 1,                            "vulPriorMID": "3e8ce27a4e8d0d5d3907bd1afa36a230"                        }                    ]                }            ]        },        {            "vulNum": 1,            "comVulLst": [                {                    "vulID": "MVM-2019-1696145560773468160",                    "assetNum": 1,                    "instVulLst": [                        {                            "vulInfoID": "15718153285797232116411",                            "vulInfoStat": 0,                            "lvRsn": 1,                            "logIDLst": "9317eb0b8fe2349f6635c4282c068c63,3e8ce27a4e8d0d5d3907bd1afa36a090,64004768e9438af7a233cbf3f900da59",                            "remedTime": " 1日",                            "assetID": "56546841kk",                            "assetLclId": "lcl_i0801",                            "srcMethod": 1080,                            "assetName": "资产名0801",                            "vulAddrType": 1,                            "vulNetAddr": "https://www.baidu.com",                            "vulTransProto": "TCP",                            "vulPort": 80,                            "vulSvc": "nginx",                            "transferTime": "1687317164",                            "isAccess": 0,                            “unitType”: “0101”,                            "vulInstCpe": "",                            "vulInstVendor": "CMCC",                            "vulInstClass": 1,                            "vulInstName": "应用软件",                            "vulInstVer": "1.0",                            "vulInstRunPath": "",                            "vulInstFilePath": "",                            "vulInstFileLoc": "",                            "vulInstOsType": "windows",                            "vulInstOsNameVer": "windows10",                            "vulInstOsVendor": "微软",                            "vulInstOsCpe": "",                            "vulInstDevNameVer": "",                            "vulInstDevVendor": "",                            "vulInstDevCpe": "",                            "assetOwnerinfo": "张三,10086",                            "vulPriorVal": 1.0,                            "vulPriorLvl": 1,                            "vulPriorMID": "3e8ce27a4e8d0d5d3907bd1afa36a230"                        }                    ]                }            ]        }    ],    "tskRspParams": {        "tskProcIndication": 100,        "prcVulNum": -1,        "prcPwNum": -1,        "toPrcAstNum": 1,        "prcAstNum": 1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            99        ],        "exRsnNumLst": [            0,            0,            0,            0,            0,            0,            0,            1000        ],        "logNum": 1    },    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 3,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "2-1061-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "ed4aa81f5be3f8900088c59a0c3b6434"} |
|  | {    "orderType": 2,    "orderSubType": 1061,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | 组件分类判断操作系统、应用软件或中间件通过vulInstClass字段判断vulInfoLst是list，基于扫描器hash进行区分；不同于系统漏洞排查处置工单回传，工单不基于扫描器hash进行区分 |

### 接口15：部侧发起策略协商

<!-- table 20, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-302-1690657581837721600",    "orgCode": "370000",    "ispCode": "CM",    "ctxCode": 0,    "reqMsgCnt": "ac036392566cf6288278d10cf80d669f"} |
|  | {    "dataSubType": 302,    "dataType": 2,    "sign": "eae53855c842ae9771c1b775a5ddcaabeadc9ac79c2837023079ac55bfe6dffe",    "timeStamp": "1661256722",    "polyReqParams": {        "reptPerd": 888,        "sycPerd": 888,        "devHash": "3627950af9a7fd40526676dd92",        "sycNum": 888,        "decIp": "10.65.128.150",        "reptNum": 888,        "perdType": 0    }} |
| 响应体 | {    "orderID": "2-302-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "5f9f6f874ad826a907191c1fc0010ebc"} |
|  | {    "dataSubType": 302,    "dataType": 2,    "sign": "ae6393f8d5ea3eb972628bd41ced029f9ce45a5e195aa77f210b160ac89ec93f",    "basicRspParams": {        "reptPerd": 1000,        "sycPerd": 1000,        "reptNum": 1000,        "sycNum": 1000,        "perdType": 0    },    "timeStamp": 1661862039} |
| 说明 |  |

### 接口16：下级平台策略协商

<!-- table 21, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-302-1690657581837721600",    "orgCode": "370000",    "ispCode": "CM",    "ctxCode": 0,    "reqMsgCnt": "d05196eb5ec91b1f48951c5141a741f2"} |
|  | {    "dataSubType": 302,    "dataType": 2,    "sign": "eae53855c842ae9771c1b775a5ddcaabeadc9ac79c2837023079ac55bfe6dffe",    "timeStamp": "1661256722",    "polyReqParams": {        "reptPerd": 888,        "sycPerd": 888,        "devHash": "3627950af9a7fd40526676dd92",        "sycNum": 888,        "decIp": "10.65.128.150",        "reptNum": 888,        "perdType": 0    }} |
| 响应体 | {    "orderID": "2-302-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "38ea02c1c2b1a06c9db7803e92ffa5ec"} |
|  | {    "dataSubType": 302,    "dataType": 2,    "sign": "ae6393f8d5ea3eb972628bd41ced029f9ce45a5e195aa77f210b160ac89ec93f",    "basicRspParams": {        "reptPerd": 1000,        "sycPerd": 1000,        "reptNum": 1000,        "sycNum": 1000,        "perdType": 0    },    "timeStamp": 1661862039} |
| 说明 | 基于业务场景区分协商结果 |

### 接口17：测试数据：1-预警资产数据下发

<!-- table 22, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-307-1690657581837721600",    "orgCode": "CT",    "ispCode": "500000",    "ctxCode": 7,    "reqMsgCnt": "b4d657aa461e7e9b98df09f930eb58ed"} |
|  | {    "dataSubType": 307,    "dataType": 2,    "sign": "a9698c0e2a007c9bf8ca4774906cec429255b3620b9095b15d4295d297829a00",    "tstReqParams": {        "logType": 1,        "orderIDLst": "2-104-1690657581837721600",        "tstType": 1    },    "timeStamp": "1690960414",    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 9,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "2-307-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "9be5e4beae0433ebd894d2d1c1eeabbe"} |
|  | {    "dataType": 2,    "dataSubType": 307,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tstResParams": {        "tstProcRslt": 0    }} |
| 说明 | data【支持文件业务类型9】其中文件内容的前两个字节为整型资产数量文件携带数据格式为：2[    {        "objectName": "",        "deviceLevel": "1",        "state": 1,        "assetName": "测试资产1",        "id": "500000CTC01012022110900006",        "lclID": "500000-CTC-745627512356485",        "ip": "10.8.100.7",        "isAccess": 0,        "os": "CentOS,7",        "middleware": "Redis,5.0\|Tomcat,8.0",        "db": "MySQL,5.7",        "comApp": "Jenkins,1.38.1",        "hwSys": "XH0163,1\|XH0162,1",        "protocol": "HTTP\|HTTP",        "port": "80\|9200",        "svc": "Nginx,1.18.0\|Elasticsearch,7.14.0",        "cpu": "AMD,Ryzen5",        "memory": "Samsung,DDR4-2133",        "chip": "NVIDIA,GeForce RTX 3080",        "brand": "Dell EMC,R740",        "openSource": 1,        "language": "简体中文",        "hwArch": "x86_64",        "swToolChain": "CentOS Stream 10",        "url": "",        "nete": "100001",        "org": "110000",        "isp": "CMCC",        "start_time": "20230802084952",        "end_time": "20230802084952",        "assetType": "0101",        "assetTag": "03",        "location": "150000"    },    {        "objectName": "",        "deviceLevel": "1",        "state": 1,        "assetName": "测试资产2",        "id": "500000CTC01012022110900007",        "lclID": "500000-CTC-745627512356486",        "ip": "10.8.100.8",        "isAccess": 0,        "os": "CentOS,7",        "middleware": "Redis,5.0\|Tomcat,8.0",        "db": "MySQL,5.7",        "comApp": "Jenkins,1.38.1",        "hwSys": "",        "protocol": "HTTP\|HTTP",        "port": "80\|9200",        "svc": "Nginx,1.18.0\|Elasticsearch,7.14.0",        "cpu": "AMD,Ryzen5",        "memory": "Samsung,DDR4-2133",        "chip": "NVIDIA,GeForce RTX 3080",        "brand": "Dell EMC,R740",        "openSource": 1,        "language": "简体中文",        "hwArch": "x86_64",        "swToolChain": "CentOS Stream 10",        "url": "",        "nete": "100001",        "org": "110000",        "isp": "CMCC",        "start_time": "20230802084952",        "end_time": "20230802084952",        "assetType": "0101",        "assetTag": "0101",        "location": "150000"    }] |

### 接口18：测试数据：2-VPT系统漏洞定级数据下发

<!-- table 23, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-307-1690657581837721600",    "orgCode": "CT",    "ispCode": "500000",    "ctxCode": 7,    "reqMsgCnt": "0214f998dfdcb7852fe560cab3644bef"} |
|  | {    "dataSubType": 307,    "dataType": 2,    "sign": "a9698c0e2a007c9bf8ca4774906cec429255b3620b9095b15d4295d297829a00",    "tstReqParams": {        "logType": 1,        "orderIDLst": "111",        "tstType": 2,        "opCode": 1    },    "timeStamp": "1690960414",    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 10,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "2-307-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "704a327145190473f52cc23a378d78db"} |
|  | {    "dataType": 2,    "dataSubType": 307,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tstResParams": {        "tstProcRslt": 0    }} |
| 说明 | data【支持文件业务类型10】中文件携带数据格式：[{xxx},{xxx}] 其中 {} 内容为系统漏洞列表数据 |

### 接口19：测试数据：3-漏管台账日志查询请求

<!-- table 24, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-307-1690657581837721600",    "orgCode": "CT",    "ispCode": "500000",    "ctxCode": 7,    "reqMsgCnt": "c3b7de4d6143119ec0886522c3eb2100"} |
|  | {    "dataSubType": 307,    "procTime": "20230802161410-20230809161410",    "dataType": 2,    "sign": "bae8cd7bbf946ba08f2fd8e21d82cbee96b6debb1abe7e9d0f700d22ec6b2e66",    "tstReqParams": {        "logType": 1,        "orderIDLst": "11",        "tstType": 3,        "opCode": 1    },    "timeStamp": "1690964073"} |
| 响应体 | {    "orderID": "2-307-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "3f8e17dbaf1d7ebaaeca12cf1c8c9b09"} |
|  | {    "dataType": 2,    "dataSubType": 307,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tstResParams": {        "tstProcRslt": 0    },    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 11,                "reserved": ""            }        ]    }} |
| 说明 | data【支持文件业务类型11】其中文件内容的前两个字节为整型日志数量中传输数据格式为：2[{xxx},{xxx}] 其中 {} 内容为台账日志 |

### 接口20：测试数据：4-VPT文件下发

<!-- table 25, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-307-1690657581837721600",    "orgCode": "CT",    "ispCode": "500000",    "ctxCode": 7,    "reqMsgCnt": "fc3f07e57da8a54c620fda475b5b33cf"} |
|  | {    "dataSubType": 307,    "dataType": 2,    "sign": "2029eaaa5bebec5d8cfb7fb4d3370402838830fc29a558530b2373f9f8df1244",    "tstReqParams": {        "logType": 1,        "orderIDLst": "11",        "tstType": 4,        "opCode": 1    },    "timeStamp": "1690964017",    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 5,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "2-307-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "16fe2f5b7ddab92b4d7fc6c7fb1bb0e1"} |
|  | {    "dataType": 2,    "dataSubType": 307,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tstResParams": {        "tstProcRslt": 0    }} |
| 说明 | data【支持文件业务类型5】中传输的数据VPT文件格式：[{"modelID":"6845456164","numRules":100,"ruleItem":{	"queryString":"KHZ1bEtleXMudnVsTmFtZSBsaWtlICIlQ1ZFJSIgKSBvciAoYXNzZXRJbmZvUmFuZ2UuYXNzZXROYW1lIGxpa2UgIiXpnbbmoIclIik",	"vulPriorLvl":7,	"resdTime":240,	"monTime":24}] |

### 接口21：测试数据：5-系统漏洞查询

<!-- table 26, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-307-1690657581837721600",    "orgCode": "CT",    "ispCode": "500000",    "ctxCode": 7,    "reqMsgCnt": "c5249efee751de4b16dab17e0aa801c5"} |
|  | {    "vulInfoRange": "KHZ1bEtleXMudnVsTmFtZSBsaWtlICIlQ1ZFJSIgKSBvciAoYXNzZXRJbmZvUmFuZ2UuYXNzZXROYW1lIGxpa2UgIiXpnbbmoIclIik",    "dataSubType": 307,    "procTime": "20230802161548-20230809161548",    "dataType": 2,    "sign": "71618a61212f210baa682bb7102c52dc147b974458ad2d55c5fe2f71db20cdf1",    "tstReqParams": {        "logType": 1,        "orderIDLst": "11",        "tstType": 5,        "opCode": 1    },    "timeStamp": "1690964361"} |
| 响应体 | {    "orderID": "2-307-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "f5ad83a12c2eca5f2b9f64f096769a66"} |
|  | {    "dataType": 2,    "dataSubType": 307,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tstResParams": {        "tstProcRslt": 0    },    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 10,                "reserved": ""            }        ]    }} |
| 说明 |  |

### 接口22：测试数据：6-系统漏洞组合查询

<!-- table 27, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-307-1690657581837721600",    "orgCode": "CT",    "ispCode": "500000",    "ctxCode": 7,    "reqMsgCnt": "9258dee5094b1408f3af9509fcd4b359"} |
|  | {    "vulInfoRange": "KHZ1bEtleXMudnVsTmFtZSBsaWtlICIlQ1ZFJSIgKSBvciAoYXNzZXRJbmZvUmFuZ2UuYXNzZXROYW1lIGxpa2UgIiXpnbbmoIclIik",    "dataSubType": 307,    "procTime": "20230802161548-20230809161548",    "dataType": 2,    "sign": "71618a61212f210baa682bb7102c52dc147b974458ad2d55c5fe2f71db20cdf1",    "tstReqParams": {        "logType": 1,        "orderIDLst": "11",        "tstType": 6,        "opCode": 1    },    "timeStamp": "1690964361"} |
| 响应体 | {    "orderID": "2-307-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "7dbd786be450ac614e1c113eb4e5f5f9"} |
|  | {    "dataType": 2,    "dataSubType": 307,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "tstResParams": {        "tstProcRslt": 0    },    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "{orderID}_系统漏洞数据集合_20250331.json",                "dataType": "json",                "objectID": "logID【日志ID】",                "svcType": 10,                "reserved": ""            },            {                "name": "{orderID}_平台日志文件_20250331.json",                "dataType": "json",                "objectID": "orderID【产生日志的orderID】",                "svcType": 11,                "reserved": ""            }        ]    }} |
| 说明 | tstType的值是6 – 组合3与5方式，响应的文件需要包括 tstType 为 3 和 5 的结果 |

### 接口23：平台安全设备注册

<!-- table 28, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-308-1690657581837721600",    "orgCode": "110000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "ec6f00268d1e83cdc7dd5047fda018dd"} |
|  | {    "dataSubType": 308,    "dataType": 2,    "timeStamp": "1661256722",    "sign": "9aaa45b9dead0a23a9e217560bd681dbf15eabaa6660eaee13a07d2594364b26",    "engLst": {        "engNum": 2,        "engDevs": [            {                "engHash": "981079dd51f925ffb668b493a73ed51e",                "engType": 1            },            {                "engHash": "981079dd51f925ffb668b493a73ed51e",                "engType": 2            }        ]    },    "engRegParams": {        "engNum": 1,        "engRegInfo": [            {                "vendor": "111",                "engName": "111",                "engVer": "111",                "devIp": "111",                "rngIp": "192.168.0.1",                "plugInsVer": "111",                "timeStamp": "1647530234",                "engVulNum": 1,                "plugIns": 1,                "pocs": 1,                "exps": 1,                "reqAct": 0,                "status": 0,                "engDev": {                    "engHash": "981079dd51f925ffb668b493a73ed51e",                    "engType": 1                }            }        ]    }} |
| 响应体 | {    "orderID": "2-308-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "522de9239a3712e099e2d83f6ec2c5c3"} |
|  | {    "dataType": 2,    "dataSubType": 308,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "engRegParams": {        "engNum": 1,        "engRegInfo": [            {                "engHash": "981079dd51f925ffb668b493a73ed51e",                "regRslt": 0            }        ]    }} |
| 说明 |  |

### 接口24：平台安全设备指令注册

<!-- table 29, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-309-1690657581837721600",    "orgCode": "320000",    "ispCode": "CT",    "ctxCode": 0,    "reqMsgCnt": "a8ff5b23844880bc6fce294539e1572d"} |
|  | {    "dataSubType": 309,    "dataType": 2,    "timeStamp": "1661767676",    "sign": "25f705ddcb4972253f4834b1462a274524f1c7847244ac79836ac47dd1e78422",    "registerReqParams": {        "devHash": "10.8.100.7",        "devIp": "10.8.100.7"    }} |
| 响应体 | {    "orderID": "2-309-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "8b101bee28a79cc2017c6e4de1a7e06c"} |
|  | {    "dataType": 2,    "dataSubType": 309,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "engLst": {        "engNum": 2,        "engDevs": [            {                "engHash": "981079dd51f925ffb668b493a73ed51e",                "engType": 1            },            {                "engHash": "981079dd51f925ffb668b493a73ed51e",                "engType": 2            }        ]    },    "engRegParams": {        "engNum": 1,        "engRegInfo": [            {                "vendor": "111",                "engName": "111",                "engVer": "111",                "devIp": "111",                "rngIp": "111",                "plugInsVer": "111",                "timeStamp": "1647530234",                "engVulNum": 1,                "plugIns": 1,                "pocs": 1,                "exps": 1,                "reqAct": 0,                "status": 1,                "engDev": {                    "engHash": "981079dd51f925ffb668b493a73ed51e",                    "engType": 1                }            }        ]    }} |
| 说明 |  |

### 接口25：指令统计表上报

<!-- table 30, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "1-201-1690657581837721600",    "orgCode": "110000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "abb807bfb4afb96b149ceae3a7a55ee2"} |
|  | {    "staReqParams": {        "workOrderDataObj": {            "localTotal": "1-0:20, 3-1:15, 33-5:8"        },        "numVulInfo": -1,        "astNum": -1,        "vulNum": -1,        "pwdNum": -1,        "prcAstNum": -1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ],        "exRsnNumLst": [            0,            0,            0,            0,            0,            0,            0,            0        ]    },    "dataSubType": 201,    "dataType": 1,    "timeStamp": "1661257485",    "sign": "888d63a48599d11e0d0a150daf6c0291481225e5c4ce834f1b127ea50a3bdc3d",    "procTime": "20210515121022-20210519121022"} |
| 响应体 | {    "orderID": "1-201-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "266410b98f5a017e0ef54c26d4cd3e7f"} |
|  | {    "dataType": 1,    "dataSubType": 201,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | procTime 根据策略协商的结果，上报该周期内的数据tasStaObj 不传 |

### 接口26：台账统计表上报

<!-- table 31, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "1-202-1690657581837721600",    "orgCode": "110000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "ef9ef500078760cfef4c5cdd69852e3b"} |
|  | {    "staReqParams": {        "tasStaObj": {            "taskType": "108:20, 103:45, 110:3",            "logType": "108:234, 103:135, 110:150"        },        "numVulInfo": -1,        "astNum": -1,        "vulNum": -1,        "pwdNum": -1,        "prcAstNum": -1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            -1        ],        "exRsnNumLst": [            0,            0,            0,            0,            0,            0,            0,            0        ]    },    "dataSubType": 202,    "dataType": 1,    "timeStamp": "1661257493",    "sign": "8bd7c9b8ce840d7d073d3b36468bb154d1adca825aaa16a134f3048f5b209ee3",    "procTime": "20210515000000-20210519000000"} |
| 响应体 | {    "orderID": "1-202-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "f6f727b3f9914ce4e279e78536f6c49d"} |
|  | {    "dataType": 1,    "dataSubType": 202,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | procTime 根据策略协商的结果，上报该周期内的数据workOrderDataObj 不传 |

### 接口27：系统漏洞表上报(常态化上报)

<!-- table 32, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "1-203-b273-000c29b8fcc7",    "orgCode": "110000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "c4cac38067d689ed686da294afac395a"} |
|  | {    "staReqParams": {        "numVulInfo": 1,        "astNum": 1,        "vulNum": 1,        "pwdNum": -1,        "prcAstNum": 1,        "exRsnLst": [            -1,            -1,            -1,            -1,            -1,            -1,            -1,            99        ],        "exRsnNumLst": [            0,            0,            0,            0,            0,            0,            0,            1000        ]    },    "dataSubType": 203,    "dataType": 1,    "timeStamp": "1661307688",    "sign": "65ce2e0ce2ddd752a465a2d7c144057f0038d874f4f07ccf3c344e22a9059824",    "procTime": "20210515121022-20210519121022",    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 12,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "1-203-b273-000c29b8fcc7",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "46789d1757412300e09c7e84591d63e8"} |
|  | {    "dataType": 1,    "dataSubType": 203,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | 如果常态化上报的系统漏洞关联的产品漏洞的漏洞id不是部侧统一编码，在常态化上报之前先进行该产品漏洞的主动上报，注意两个接口的 orderId 19 位随机数需要保持一致不必传参数无数据不携带。tasStaObj、workOrderDataObj不传procTime 根据策略协商的结果，上报该周期内的数据，举例协商周期为48H，则要求每隔48H上报当前周期内的数据，procTime处置时间范围同样为48H如果协商场景为【2-自主防控常态化数据上报、5-漏洞管理能力达标考核、6-漏洞管理数据质量考核】，则需要携带文件进行系统漏洞常态化上报，其他协商场景无特殊说明只需要上报统计数据 |

### 接口28：下级平台注册

<!-- table 33, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-301-1690657581837721600",    "orgCode": "320000",    "ispCode": "CT",    "ctxCode": 0,    "reqMsgCnt": "0ee0ac77861494867228a101907050ff"} |
|  | {    "dataSubType": 301,    "dataType": 2,    "timeStamp": "1661767676",    "sign": "25f705ddcb4972253f4834b1462a274524f1c7847244ac79836ac47dd1e78422",    "registerReqParams": {        "devHash": "10.8.100.7",        "devIp": "10.8.100.7"    }} |
| 响应体 | {    "orderID": "2-301-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "7c28a763a1c9dcb87657f0d8fef975ba"} |
|  | {    "dataType": 2,    "dataSubType": 301,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031",    "registerResParams": {        "devHash": "59288981fe687b03773ff023699d ",        "devIp": "192.168.0.10",        "devType": "data_platform",        "status": "0",        "curVer": "2.0",        "vulVer": "2.0",        "updateTime": "1692003304"    }} |
| 说明 | 该接口支持省侧发起请求，也支持部侧发起请求。 |

### 接口29：下级平台事件上报

<!-- table 34, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-303-1690657581837721600",    "orgCode": "110000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "9f41c0e7d03a6bfb7aad839691e45ed7"} |
|  | {    "dataSubType": 303,    "dataType": 2,    "timeStamp": "1661256722",    "sign": "b8cee6b040997c022f339589e37c4d29112a979ea73d575c432ca765764f0fbf",    "eventInfoReqParams": {        "eventId": 2001,        "devHash": "59288981fe687b03773ff023699d",        "eventSource": "e9381fe687b03773ff023699d",        "eventDescription": "time: 2022-06-27 19:39:53, msg: 证书过期！",        "eventArgs": "下级平台事件上报。"    }} |
| 响应体 | {    "orderID": "2-303-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "417d3eee83af2ec7b1fe09e0c48dbfc2"} |
|  | {    "dataType": 2,    "dataSubType": 303,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 |  |

### 接口30：下级平台状态消息上报

<!-- table 35, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-304-1690657581837721600",    "orgCode": "110000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "39acb524cbfc27b0e60994bfbc9b1879"} |
|  | {    "dataSubType": 304,    "dataType": 2,    "timeStamp": "1661256723",    "sign": "06f9c327334cd0b920a3be9a4808ced8f980fac0a223f2b068df62d5a186ac3d",    "devInfoReqParams": {        "devInfoObj": {            "product": "TVM",            "devModel": "111",            "installTime": "111",            "factoryVersion": "111",            "devHash": "592889896c06796bdeb3d",            "devName": "bsa150",            "updateTime": "111",            "curVersion": "111",            "isVirtual": 1,            "versionType": "111",            "loginUrl": "111"        },        "monitDataObj": {            "resourceLoadObj": {                "cpuInfo": "111",                "memInfo": "111",                "otherInfo": "111",                "cfInfo": "111",                "flowInfo": "1111",                "diskInfo": "111"            },            "devStatus": 1,            "devHash": "592889896c06796bdeb32ad",            "devType": "111"        },        "devHash": "592889896c0023699d",        "devType": 1,        "token": "xKOPDOwOTkujbV4E7uQKbg",        "netTrafficObj": {            "obps": "77511bits",            "obytes": "1354972661",            "procTime": "20210515121022-20210519121022",            "ipps": "39bits",            "name": "ens192",            "ibps": "3492bits",            "ipackets": "684324",            "opps": "15bits",            "opackets": "266104",            "ibytes": "61057678"        },        "devIp": "10.65.128.150"    }} |
| 响应体 | {    "orderID": "2-304-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "2d0f55fd30e8e47446236cb252048a98"} |
|  | {    "dataType": 2,    "dataSubType": 304,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 |  |

### 接口31：下级平台日志上报

<!-- table 36, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-305-1690657581837721600",    "orgCode": "320000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "17ec690cc6bc21edab1bf99f93ee8800"} |
|  | {    "dataSubType": 305,    "dataType": 2,    "timeStamp": "1661256723",    "sign": "780b7fef31eb43b69825d5ecb84daa0acd70c8024edd461856f68f838be20323",    "procTime": "20210515121022-20210519121022",    "logInfoReqParams": {        "logReqSeq": 1,        "logReqNote": "测试上传",        "dataFileID": "2-305-1690657581837721601",        "numLogs": 1,        "logInfo": [            {                "timeStamp": "1661256723",                "devHash": "592889896c09d",                "loginAccount": "111",                "loginIp": "10.65.10.214",                "devIp": "10.65.128.150",                "orderID": "123456",                "l2Code": 1,                "bkItemID": "123456",                "logID": "123456",                "logType": 1010,                "logLvl": 1,                "opCode": 1,                "opRslt": 1,                "content": {},                "hash": "144a9dfa675b71be72628cefaeccdd8e94e7d49afdeed6f219283563d273cf1b",                "chainHash": "144a9dfa675b71be72628cefaeccdd8e94e7d49afdeed6f219283563d273cf1b"            }        ]    },    "data": {        "numFiles": 2,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 13,                "reserved": ""            },            {                "name": "xxx.json",                "dataType": "json",                "objectID": "",                "svcType": 11,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "2-305-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "0650350a86993822bd1ae3d7efd29bca"} |
|  | {    "dataType": 2,    "dataSubType": 305,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | 如果采用data传递日志信息（即logInfo），则业务接口中logInfo为[];如果上报日志内容数量较少，可直接在业务接口中进行日志信息上传。如果本次上传携带数据文件，则dataFileID必传且值为本次接口携带的orderID，数据文件内容通过文件传输通道进行上传。content 无内容要求，比如漏管平台维护该值为 {}targetVulInfo、outVulLst、outVulInfoLst如果值必填的情况下，且结果为空，则响应结构示例如下：{    "vulNum": 0,    "comVulLst": []}procTime 根据策略协商的结果，上报该周期内的数据hash：如果首条日志，则chainHash值为SHA256(hash)；chainHash按时间轴（该日志timeStamp）进行计算，如果两条日志timeStamp一样则比较两条日志hash首位字符（规则：数字先于字母；字母表顺序排列），比如 9as8g… 先于 acg5s…，acg5s… 先于 ad83s… |

#### 下级平台日志上报-数据文件上传(采用文件传输通道)

<!-- table 37, rows=1 -->
| data 支持 【文件业务类型13】数据文件内容：{    "numLogIDs": 10,    "numKeys": 30,    "logInfo": [        {            "10000000001-target": "192.168.0.1"        },        {            "10000000001-targetPort": "TCP:*; UDP: 51,52"        },        {            "10000000001-onlineAddr": "[TCP:*; UDP: 51,52]@{192.168.0.1}"        },        {            "10000000002-target": "192.168.0.1"        },        {            "10000000002-targetPort": "TCP:*; UDP: 51,52"        },        {            "10000000002-onlineAddr": "[TCP:*; UDP: 51,52]@{192.168.0.1}"        }        ...    ]} |
| --- |

#### 下级平台日志上报-content系统漏洞排查、弱口令扫描类型

<!-- table 38, rows=1 -->
| {    "engHash": "981079dd51f925ffb668b493a73ed51e",    "tskName": "tskName",    "tskId": "tskId",    "tskProgress": 100,    "targetFileLoc": "10000000001-target ",    "targetPortFileLoc": "10000000001-targetPort ",    "vulNum": 1,    "pwNum": 0,    "prcAstNum": 1,    "prcVulNum": 1,    "vulInfo": 1,    "vulPocInfo": 1,    "onlineAddrFileLoc": "10000000001-onlineAddr "} |
| --- |

#### 下级平台日志上报-content系统漏洞利用类型

<!-- table 39, rows=1 -->
| {    "vulInfoID": "vulInfoID1234",    "vulInfoStat": 0,    "engHash": "981079dd51f925ffb668b493a73ed51e",    "tskName": "tskName",    "tskId": "tskId",    "seqNum": 2,    "vulReqMsg": [        "vulReqMsg",        "vulReqMsg12321"    ],    "vulResMsg": [        "vulResMsg",        "vulResMsg23423"    ],    "customKey": [        "whoami",        "ssh 192.168.10.10"    ]} |
| --- |

#### 下级平台日志上报-content系统漏洞修复类型

<!-- table 40, rows=1 -->
| {    "srcTktRole": 1,    "srcTktPrsn": "srcTktPrsn",    "dstTktRole": 1,    "dstTktPrsn": "dstTktPrsn",    "tktName": "tktName",    "tktId": "tktId",    "nums": 1,    "remedInfo": [        {            "vulInfoID": "vulInfoID",            "vulInfoStat": 1,            "method": 1,            "remedDesc": "1. 准备漏洞补丁文件，ssh执行wget https//a.com/package.patch",            "fixLnk": "https://www.foxmail.com/",            "defDev": "启明星辰_天清汉马USG_USG-FW-2000DP-ZG4_V2.6_20250321:172.16.3.10"        }    ]} |
| --- |

#### 下级平台日志上报-content产品漏洞预警类型

<!-- table 41, rows=1 -->
| {    "tskName": "tskName",    "tskId": "tskId",    "tskProgress": 1,    "vulNum": 1,    "astNum": 1,    "vulAstNum": 1,    "vulInfoNum": 1} |
| --- |

#### 下级平台日志上报-content产品漏洞验证类型

<!-- table 42, rows=1 -->
| {    "srcTktRole": 1,    "srcTktPrsn": "srcTktPrsn",    "dstTktRole": 1,    "dstTktPrsn": "dstTktPrsn",    "tktName": "tktName",    "tktId": "tktId",    "nums": 1,    "vulConfirmInfo": [        {            "vulID": "MVM-2020-1606932434140667904",            "vulStat": 1,            "targetType": 1,            "method": 1,            "targetVulInfo": {                "vulNum": 1,                "engLst": {                    "engNum": 1,                    "engDevs": [                        {                            "engHash": "981079dd51f925ffb668b493a73ed51e",                            "engType": 32                        }                    ]                },                "comVulLst": [                    {                        "vulID": "MVM-2019-1696145560773468160",                        "assetNum": 1,                        "instVulLst": [                            {                                "assetID": "56546841kk",                                "assetLclId": "资产lcl_id测试0801 14:58",                                "assetName": "资产名测试0801 14:58",                                "assetOwnerinfo": "张三,10086",                                "isAccess": 0,                                "logIDLst": "9317eb0b8fe2349f6635c4282c068c63,3e8ce27a4e8d0d5d3907bd1afa36a090,64004768e9438af7a233cbf3f900da59",                                "lvRsn": 101,                                "remedTime": "",                                "srcMethod": 1080,                                "transferTime": "1687317164",                                “unitType”: “0101”,                                "vulAddrType": 1,                                "vulInfoID": "15718153285797232116411",                                "vulInfoStat": 0,                                "vulInstClass": 1,                                "vulInstCpe": "",                                "vulInstDevCpe": "",                                "vulInstDevNameVer": "",                                "vulInstDevVendor": "",                                "vulInstFileLoc": "",                                "vulInstFilePath": "",                                "vulInstName": "应用软件",                                "vulInstOsCpe": "",                                "vulInstOsNameVer": "windows10",                                "vulInstOsType": "windows",                                "vulInstOsVendor": "微软",                                "vulInstRunPath": "",                                "vulInstVendor": "CMCC",                                "vulInstVer": "1.0",                                "vulNetAddr": "https://www.baidu.com",                                "vulPort": 80,                                "vulPriorLvl": 1,                                "vulPriorMID": "3e8ce27a4e8d0d5d3907bd1afa36a230",                                "vulPriorVal": 1.0,                                "vulSvc": "nginx",                                "vulTransProto": "TCP"                            }                        ]                    }                ]            }        }    ]} |
| --- |

#### 下级平台日志上报-content网络渗透测试类型

<!-- table 43, rows=1 -->
| {    "srcTktRole": 1,    "srcTktPrsn": "srcTktPrsn",    "dstTktRole": 1,    "dstTktPrsn": "dstTktPrsn",    "tktName": "tktName",    "tktId": "tktId",    "tskProgress": 1,    "targetFileLoc": "10000000001-target ",    "targetPortFileLoc": "10000000001-targetPort ",    "targetVulInfo": {        "vulNum": 1,        "engLst": {            "engNum": 1,            "engDevs": [                {"engHash": "981079dd51f925ffb668b493a73ed51e","engType": 32                }            ]        },        "comVulLst": [            {                "vulID": "MVM-2019-1696145560773468160",                        "assetNum": 1,                "instVulLst": [{    "assetID": "56546841kk",    "assetLclId": "资产lcl_id测试0801 14:58",    "assetName": "资产名测试0801 14:58",    "assetOwnerinfo": "张三,10086",    "isAccess": 0,    "logIDLst": "9317eb0b8fe2349f6635c4282c068c63,3e8ce27a4e8d0d5d3907bd1afa36a090,64004768e9438af7a233cbf3f900da59",    "lvRsn": 101,    "remedTime": "",    "srcMethod": 1080,    "transferTime": "1687317164",    “unitType”: “0101”,    "vulAddrType": 1,    "vulInfoID": "15718153285797232116411",    "vulInfoStat": 0,    "vulInstClass": 1,    "vulInstCpe": "",    "vulInstDevCpe": "",    "vulInstDevNameVer": "",    "vulInstDevVendor": "",    "vulInstFileLoc": "",    "vulInstFilePath": "",    "vulInstName": "应用软件",    "vulInstOsCpe": "",    "vulInstOsNameVer": "windows10",    "vulInstOsType": "windows",    "vulInstOsVendor": "微软",    "vulInstRunPath": "",    "vulInstVendor": "CMCC",    "vulInstVer": "1.0",    "vulNetAddr": "https://www.baidu.com",    "vulPort": 80,    "vulPriorLvl": 1,    "vulPriorMID": "3e8ce27a4e8d0d5d3907bd1afa36a230",    "vulPriorVal": 1.0,    "vulSvc": "nginx",    "vulTransProto": "TCP"}                ]            }        ]    },    "onlineAddrFileLoc": "10000000001-onlineAddr "} |
| --- |

#### 下级平台日志上报-content产品漏洞挖掘类型

<!-- table 44, rows=1 -->
| {    "srcTktRole": 1,    "srcTktPrsn": "srcTktPrsn",    "dstTktRole": 1,    "dstTktPrsn": "dstTktPrsn",    "tktName": "tktName",    "tktId": "tktId",    "targetAstLst": "kasbjdgkjhabweg",    "outVulLst": {        "keyLst": [            {                "vulName": "Gauntlet防火墙溢出-戴铮4",                "vulID": "MVM-2023-32123123333",                "lclID": "68349",                "bslDate": "2001-06-01",                "orgVulID": "CVE_ID_phfffj114",                "numOrg": 1,                "pubOrgInfo": [{    "pubVulVal": 3.0,    "pubOrgID": "A02",    "pubVulID": "5201314",    "pubDate": "2023-08-08"}                ],                "vulStat": 0,                "bslVulVal": 0.11,                "vulType": 3,                "vulLevel": 1,                "assetType": "cpe:2.3:a:apache:log4j:1.2:-:*:*:*:*:*:*",                "numAfftCmpt": 1,                "afftCmptInfo": [{    "cmptVendor": "组件厂商a",    "cmptName": "组件名a称",    "cmptVer": "组件版a本",    "cmptClass": 2}                ],                "vulDesc": "NAI Gauntlet防火墙（4.1/4.2/5.0/5.5）中所带的过滤软件Cyber Patrol存在一个溢出问题，导致一个远程攻击者获得防火墙的root访问权限",                "vulPocDesc": "111",                "expPath": 1,                "remed": "修复建议说明",                "fixLnk": "漏洞修复补丁链接",                "srcMethod": 1080,                "rsvdDesc": "其他相关信息"            }        ],        "vulNum": 1    },    "outVulInfoLst": {        "vulNum": 1,        "engLst": {            "engNum": 1,            "engDevs": [                {"engHash": "981079dd51f925ffb668b493a73ed51e","engType": 32                }            ]        },        "comVulLst": [            {                "vulID": "MVM-2019-1696145560773468160",                        "assetNum": 1,                "instVulLst": [{    "assetID": "56546841kk",    "assetLclId": "资产lcl_id测试0801 14:58",    "assetName": "资产名测试0801 14:58",    "assetOwnerinfo": "张三,10086",    "isAccess": 0,    "logIDLst": "9317eb0b8fe2349f6635c4282c068c63,3e8ce27a4e8d0d5d3907bd1afa36a090,64004768e9438af7a233cbf3f900da59",    "lvRsn": 101,    "remedTime": "",    "srcMethod": 1080,    "transferTime": "1687317164",    “unitType”: “0101”,    "vulAddrType": 1,    "vulInfoID": "15718153285797232116411",    "vulInfoStat": 0,    "vulInstClass": 1,    "vulInstCpe": "",    "vulInstDevCpe": "",    "vulInstDevNameVer": "",    "vulInstDevVendor": "",    "vulInstFileLoc": "",    "vulInstFilePath": "",    "vulInstName": "应用软件",    "vulInstOsCpe": "",    "vulInstOsNameVer": "windows10",    "vulInstOsType": "windows",    "vulInstOsVendor": "微软",    "vulInstRunPath": "",    "vulInstVendor": "CMCC",    "vulInstVer": "1.0",    "vulNetAddr": "https://www.baidu.com",    "vulPort": 80,    "vulPriorLvl": 1,    "vulPriorMID": "3e8ce27a4e8d0d5d3907bd1afa36a230",    "vulPriorVal": 1.0,    "vulSvc": "nginx",    "vulTransProto": "TCP"}                ]            }        ]    },   "inputParam": "xxx"} |
| --- |

### 接口32：下级平台文件上传

<!-- table 45, rows=6 -->
| 请求URL | —— |
| --- | --- |
| 请求体 | {    "orderID": "2-306-1690657581837721600",    "orgCode": "110000",    "ispCode": "CM",    "ctxCode": 1,    "reqMsgCnt": "31db3a31a005958661e0d55752d83417"} |
|  | {    "dataSubType": 306,    "dataType": 2,    "timeStamp": "1661256722",    "sign": "26cb04e8b12ccce9c554f50647d83223558a0a5324b6fcff61b32e3ea95629e5",    "data": {        "numFiles": 1,        "numTgzs": 1,        "fileInfoLst": [            {                "name": "filename.json",                "dataType": "json",                "objectID": "",                "svcType": 13,                "reserved": ""            }        ]    }} |
| 响应体 | {    "orderID": "2-306-1690657581837721600",    "statusCode": 0,    "statusText": "success.",    "rspMsgCnt": "99e61d99f22048f0d86e856c9ff1041f"} |
|  | {    "dataType": 2,    "dataSubType": 306,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 |  |

### 接口33：文件传输通道

<!-- table 46, rows=7 -->
| 请求URL | https://xxx /file |
| --- | --- |
| 请求体 | {    "orderID": "0-0-1690657581837721600",    "orgCode": "150000",    "ispCode": "CM",    "ctxCode": 8,    "reqMsgCnt": "c491c0f8dc94cd9cc0f48b064859d78e"}FormData对象以键值对的形式进行传递, 由于FormData不支持传递整型，默认整型会以字符串进行传输，服务端在校验ctxCode时需要注意请求示例：<br>Python示例：import requestsurl = "https://xxx /file"# 文本数据payload = {'orderID': '0-0-1690657581837721600','orgCode': '150000','ispCode': 'CM','ctxCode': '1','reqMsgCnt': 'c491c0f8dc94cd9cc0f48b064859d78e'}# 文件数据files=[  ('fileChunk',('xxx.tgz.bin',open('xxx.tgz.bin','rb'),'application/octet-stream'))]headers = {  'X-Enc-Key': 'xxx',  'X-Enc-Key-G': 'xxx',  'X-Enc-Nonce': 'xxx',  'X-Enc-Auth-Tag': 'xxx', 'X-Enc-Auth-Tag-File': 'xxx',…}response = requests.request("POST", url, headers=headers, data=payload, files=files)print(response.text)Curl 示例：curl --location 'https://xxx /file' \--header 'X-Enc-Key: xxx' \--header 'X-Enc-Key-G: xxx' \--header 'X-Enc-Nonce: xxx' \--header 'X-Enc-Auth-Tag: xxx' \--header 'X-Enc-Auth-Tag-File: xxx' \--header …--form 'orderID="0-0-1690657581837721600"' \--form 'orgCode="150000"' \--form 'ispCode="CM"' \--form 'ctxCode="1"' \--form 'reqMsgCnt="c491c0f8dc94cd9cc0f48b064859d78e"' \--form 'fileChunk=@"xxx.tgz.bin"' |
|  | {    "dataType": 0,    "dataSubType": 0,    "sign": "74f33d6e7f0c88108f3139186b6874ed23b59c2a0413c60dd59125ebb53ca47f",    "timeStamp": "1691058006"} |
|  | fileChunk: 加密后的文件内容 |
| 响应体 | {    "orderID": "0-0-1690657581837721600",    "statusCode": 0,    "statusText": "{\n    \"fileTotalChunk\": 5,\n    \"fileChunkID\": 5,\n    \"receivedChunks\": [\n        1,\n        2,\n        3,\n        4,\n        5\n    ],\n    \"unpackStatus\": \"completed\",\n    \"unpackMessage\": \"Unpacking completed successfully.\"\n}",    "rspMsgCnt": "536de5b9c440f9584cbc487303811f23"} |
|  | {    "dataType": 0,    "dataSubType": 0,    "timeStamp": "1692003304",    "sign": "d74cec6d7e8c6f60623e102e26b07793953590e4a97b452b794293d2d4506031"} |
| 说明 | data传输压缩文件只支持.tar.gz格式，压缩对象为文件目录，目录名为{fileID}_{fileName}，目录下具体的文件名需要和fileInfoLst.name相对应压缩包名称规范：{fileID}_{fileName}_{fileTotalChunk}_{fileChunkID}.tar.gz；文件加密后需要增加.bin后缀采用分卷压缩的机制：先压缩成单个文件，如果压缩包超过100M则需要分卷，分卷后每个文件不得超过100M，按压缩序号依次传输，确保收到部侧的接收成功的响应后进行下一次传输，部侧在所有的文件传递全部完成后（即fileTotalChunk= fileChunkID）统一解压得到源压缩文件dataType、dataSubType值为0X-Enc-Auth-Tag 加解密业务数据，X-Enc-Auth-Tag-File 加解密文件数据自定义相关字段说明字段属性说明fileIDString文件唯一标识（同一文件所有分块相同），采用32位hash，注意别使用下划线fileNameString原始文件名，注意别使用下划线fileTotalChunkInt总分块数fileChunkIDInt当前分块序号（从1开始）fileChunkFile经过分割的.tgz压缩文件的二进制分块内容receivedChunksList已接受的分块数，内容为fileChunkIDunpackStatusString解压状态：成功-completed失败-failedunpackMessageString解压状态说明响应中statusText 中响应的结果为object格式数据经过json序列化，数据内容示例：响应成功：{    "fileTotalChunk": 5,    "fileChunkID": 5,    "receivedChunks": [1,2,3,4,5],    "unpackStatus": "completed",    "unpackMessage": "解压成功"}响应失败：{    "fileTotalChunk": 5,    "fileChunkID": 5,    "receivedChunks": [1,2,3,4,5],    "unpackStatus": "failed",    "unpackMessage": "文件损坏，无效格式"} |

## 注意事项

### procTime（解释性问题）

解释：格式统一遵循接口规范，例如："procTime": "20210515121022-20210519121022"

procTime作用描述解释：

* 工单接口的回调的时间应该在 procTime 这个时间段内

* 针对周期上报及处置的场景， procTime 开始时间为上次周期上报的结束时间

### assetType（解释性问题）

解释：产品漏洞上传任务中assetType中CPE是cpe 2.3 版本

### pwDictInstID（解释性问题）

解释：系统漏洞工单回调中pwDictInstID是口令字典实例的id，格式为 (32769:1) ，注意所有符号都是英文状态，中间没有空格；对于字典组合的场景，格式为(32701:34,32702:6)。对于多个口令实例对应的系统漏洞，作为一条系统漏洞进行处理。

### 系统漏洞资产（解释性问题）

解释：系统漏洞工单回调：

一个资产有多个相同的产品漏洞，需要将该资产上相同的产品漏洞进行去重

### 指令统计表/台账统计表/系统漏洞表上报（解释性问题）

解释：指令统计表中workOrderDataObj必填，其余参数参考示例；台账统计表tasStaObj必填，其余参数参考示例；系统漏洞表workOrderDataObj、tasStaObj非必填，其余参数必填。

### 签名（解释性问题）

解释：数据签名：

下级平台请求部侧，使用部侧公钥签名数据，部侧使用自己私钥进行认证检验

部侧请求下级平台，使用下级平台公钥签名，下级平台用自己私钥进行认证检验

### vulInfoRange（解释性问题）

解释：

vulInfoRange的一级字段，如vulKeys，assetInfoRange，vulInfoStat等，之间只支持AND

引入条件组合，在vulInfoStat为有效值（0-3，5-10）时用于筛选企业侧已有的系统漏洞范围，为无效值（-1）时指代符合其他条件的全部（含未知）系统漏洞。

vulInfoRange台账检索需支持最小检索条件如下（其他情况需支持一级节点的条件检索）：

系统漏洞ID、系统漏洞状态

产品漏洞基线化编号、部侧编号、漏洞评级、原理类型

资产ID、资产IP范围、端口号范围、资产大类、资产TAG、是否暴露面、网元类型

其中资产Tag对应资管接口规范中的assetTag字段，对应纳管资产的资源名称属性：已定义如下码表：

资产类型0701操作系统、0702数据库、0703中间件；

资产类型为0199、0299、0399、0499、0599、0699、0799其他类型时，填写资产型号

其他类型，自定义标签

资产型号、厂商、品牌字段在资产的assetInfo参数中，参考资管规范定义

### 产品漏洞上传（解释性问题）

下级平台进行产品漏洞上传

解释：产品漏洞上传有两种情况：

情况1、产品漏洞同步任务跟随部侧产品漏洞验证工单一起下发，且orderID与产品漏洞验证工单orderID中19位随机数一致。下级平台处置完该工单范围中的产品漏洞后，将这些产品漏洞上报时，orderID中19位随机数使用部侧下发的orderID中19位随机数

情况2、不是情况1的时上报产品漏洞，orderID在当前下级平台唯一即可

### 策略协商（解释性问题）

解释：策略协商的协商规则

平台中有内设的周期阈值与数量阈值。当对方发起请求时，请求中携带的参数应当具备以下两个条件：

1、请求参数中的周期应该大于等于平台阈值中的周期

2、请求参数中的数量应该小于等于平台阈值中的数量

注意事项：当下级平台进行注册的时候，部侧为每个下级平台的相关场景单独制定了策略协商的任务，每个策略协商的结果仅在当前场景下有效。每个下级平台根据协商的业务类型和相关场景，有且仅有一个策略协商orderid。在联调时由策略协商由部侧先进行发起，下级平台响应或者再次发起策略协商也是使用该orderid。

### orderID（解释性、规范性问题）

使用orderID = 一级指令+二级指令+19位随机整数，通过“-”链接

### 规范中exRsnLst、exRsnNumLst、dstVulInfoStat、sucVulInfoNum、dstVulStat、sucVulNum等说明（解释性、规范性问题）

请求或者响应中参数：

1、exRsnLst：未排查原因定义 附录编码全部值为：0，1，2，3，4，5，6，99

在exRsnLst列表中0固定为第一元素位

1固定为第二元素位

2固定为第三元素位

类推

无效使用-1，全部无效全部使用-1

2、exRsnNumLst：未排查原因的资产数量分布 附录编码全部值为：0，1，2，3，4，5，6，99

在exRsnNumLst列表中0固定为第一元素位

1固定为第二元素位

2固定为第三元素位

以此类推

无效使用-1，全部无效全部使用-1

3、dstVulInfoStat： 系统漏洞工单待处置目标状态

附录编码全部值为：0，1，2，3，5，6，7，8，9，10

在dstVulInfoStat列表中0固定为第一元素位

1固定为第二元素位

2固定为第三元素位

3固定为第四元素位

以此类推

无效使用-1，全部无效全部使用-1

4、sucVulInfoNum： 处置到达目标状态的系统漏洞实例个数

附录编码全部值为：0，1，2，3，5，6，7，8，9，10

在sucVulInfoNum列表中0固定为第一元素位：元素上数字表示为状态为0的个数

1固定为第二元素位：元素上数字表示状态为1的个数

2固定为第三元素位：元素上数字表示状态为2的个数

3固定为第四元素位：元素上数字表示状态为3的个数

以此类推

5、dstVulStat： 产品漏洞工单待处置目标状态

附录编码全部值为：0，1，2，3，4，5，6，7，8，9，10

在dstVulStat列表中0固定为第一元素位

1固定为第二元素位

2固定为第三元素位

3固定为第四元素位

以此类推

无效使用-1，全部无效全部使用-1

6、sucVulNum： 处置到达目标状态的产品漏洞个数

附录编码全部值为：0，1，2，3，4，5，6，7，8，9，10

在sucVulNum列表中0固定为第一元素位：元素上数字表示为状态为0的个数

1固定为第二元素位：元素上数字表示状态为1的个数

2固定为第三元素位：元素上数字表示状态为2的个数

3固定为第四元素位：元素上数字表示状态为3的个数

以此类推

### vulId 格式（解释性、规范性问题）

如果是部侧下发的漏洞，格式为：MVM + 2023 + 19位随机数 ，通过“-”链接

如果是常态化上报的情况中，上报未经过部侧核准的漏洞 vulId，其格式为：运营商code（大写）+省code（大写） + 年份 + 19位数 ，通过“-”链接，如：CMCC-100000-2023-0000000000000000001，需要保证下级单位内该 vulId 唯一

### 接口（解释性、规范性问题）：

常态化上报接口与业务统计中系统漏洞表统计走的是一个接口，一个接口的两种业务

### monitDataObj字段（解释性、规范性问题）：

说明：其中devType设备类型由省侧自定义

### 文件传输说明

data非必填参数，如果不传文件则data值为空，不携带即可；如果传递文件则在业务接口描述文件传递的业务信息，具体文件实例通过文件上传通道进行传输

业务接口要求传输文件的情况下，业务接口交互和文件接口交互共同组成一个事务，具有一致性（即组成orderID的数字部分保持一致）。主动请求类接口（比如产品漏洞同步接口），先进行文件交互，对端响应成功后进行业务接口交互；被动响应类接口（比如测试数据交互接口-类型3），可先完成业务接口交互，随后进行文件交互（一般情况下业务接口回调完成，文件需要在8H之内完成上传）。目前符合第二种情况的接口只有测试数据交互接口。

不同消息接口对应文件传输类型说明，根据实际业务情况进行文件上报

<!-- table 47, rows=20 -->
| 消息 | 文件信息 |
| --- | --- |
| 产品漏洞验证/排查验证/修复验证工单请求 | 1 产品漏洞验证回传-POC文件【可选】 |
| 产品漏洞验证排查验证/修复验证工单回传 | 1 产品漏洞验证回传-POC文件【可选】 |
| 系统漏洞排查处置/排查/验证/修复/核验工单请求 | 2 系统漏洞排查请求-POC文件【可选】<br>5 系统漏洞排查-VPT文件【修复工单且部侧未备案则必选】 |
| 系统漏洞排查处置/排查/验证/修复/核验工单回传 | 3 扫描任务佐证材料【可选】4 系统漏洞排查回传-人工核验材料【可选】<br>5 系统漏洞排查-VPT文件【修复工单且部侧未备案则必选】<br>11 日志采集场景 – 平台日志文件【触发记录日志则必选】13 日志配套数据文件【有排查、渗透类日志必选】 |
| 产品漏洞预警任务-回传 | 12 常态化上报本地系统漏洞【可选】 |
| 产品漏洞同步任务 | 6 产品漏洞上传同步-POC文件【可选】 |
| 口令字典同步任务 | 8 口令字典上传-口令字典JSON数据文件 |
| 产品漏洞上传任务 | 6 产品漏洞上传同步-POC文件【可选】 |
| 口令字典上传任务 | 8 口令字典上传-口令字典JSON数据文件【必选】 |
| 跨级联动漏洞扫描/排查/验证/核验任务-回传 | 11 日志采集场景 – 平台日志文件【触发记录日志则必选】 |
| 系统漏洞数据表 | 12 常态化上报本地系统漏洞【可选】 |
| 下级平台日志上报 | 11 日志采集场景 – 平台日志文件【可选】<br>13 日志上传配套的数据文件【有排查、渗透类日志必选】 |
| 平台文件上传 | 支持靶标部署信息上传以及其他文件上传的场景，svcType为-1，在reserved进行标注说明【必选】 |
| 测试数据交互-类型1 | 9 预警测试专用资产信息数据集合【必选】 |
| 测试数据交互-类型2 | 10 VPT测试专用系统漏洞数据集合【必选】 |
| 测试数据交互-类型3 | 11 日志采集场景 – 平台日志文件【必选】 |
| 测试数据交互-类型4 | 5 系统漏洞排查-VPT文件【必选】 |
| 测试数据交互-类型5 | 12 常态化上报本地系统漏洞【必选】 |
| 测试数据交互-类型6 | 11 日志采集场景 – 平台日志文件【必选】<br>12 常态化上报本地系统漏洞【必选】 |

不同场景下传递文件参数说明

name：文件名称，格式省侧可自行定义，建议根据以下表格内的规范对文件进行命名，所有的文件名需要携带后缀的格式

dataType：非json/xml/txt 的文件格式均为 file

objectID：关联对象ID, 不同场景下该值的描述不同

<!-- table 48, rows=15 -->
| 场景 | name | dataType | objectID | objectID填写说明 | svcType | reserved |
| --- | --- | --- | --- | --- | --- | --- |
| POC文件 | {orderID}_{POC名称} _{orgVulID}.py | file | CVE-2025-0002 | 必填，orgVulID | 1 |  |
| 扫描任务佐证材料 | {orderID}_工单扫描任务佐证材料_20250331.zip | file | 1-43-1688825291109179392 | 必填，该任务对应的orderID，如果是有多个证明材料，可放同一个文件内，该文件可以是压缩包或其他格式 | 3 |  |
| 人工核验材料 | {orderID}_人工核验材料_20250331.word | file | 1-43-1688825291109179392 | 必填，该任务对应的orderID，如果是有多个证明材料，可放同一个文件内，该文件可以是压缩包或其他格式 | 4 |  |
| VPT文件 | {orderID}_部侧VPT文件_20250331.json | json | 2-307-1690657581837721600 | 必填，该任务对应的orderID | 5 |  |
| 口令字典 | {orderID}_弱口令_20250331.json | json | 2-103-1688825291109179392 | 必填，该任务对应的orderID | 8 |  |
| 资产信息数据集合 | {orderID}_资产信息数据集合_20250331.txt | txt | 2-307-1690657581837721600 | 必填，该任务对应的orderID | 9 |  |
| 平台日志文件、配套数据文件 – 日志周期上报 | {orderID}_平台日志文件_20250331.json、{orderID}_日志配套数据文件_20250331.json | json | 2-305-1346893412389499 | 必填，日志文件、配套数据文件：2-305-1346893412389499（同时传输都填本次上传指令orderID，分开传输配套数据文件时数据文件orderID19位数字部分与日志文件保持一致） | 日志文件：11日志配套文件：13 |  |
| 系统漏洞数据集合 – 常态化上报（按台账日志拆分的多个系统漏洞列表文件，每个文件与日志关联） | {orderID}_系统漏洞数据集合_台账日志ID.json | json | 12EE34DDWDW3EW2341215ECDF | 必填，该系统漏洞列表file对应的台账日志ID.说明：压缩包内一般是N个文件，N为同期的回传结果类型的台账日志数量，例如1538个 | 12 |  |
| 日志文件集合 – 测试交互查询类型3 | {orderID}_平台日志文件_20250331.json、{orderID}_日志配套数据文件_20250331.json | json | 2-307-1346893412389499 | 必填，日志文件、配套数据文件：2-307-1346893412389499（本次查询指令orderID，配套数据文件另外指令传输时填写日志文件的orderID）说明：压缩包内一般是2个文件 | 日志文件：11日志配套文件：13 |  |
| 系统漏洞数据集合 – 测试交互查询类型5 | {orderID}_系统漏洞数据集合_20250331.json | json | 2-307-1368393412389479 | 必填，对应测试交互指令orderID说明：压缩包内一般是1个文件 | 12 |  |
| 日志文件集合、系统漏洞数据集合 – 测试交互查询类型6（3+5） | {orderID}_平台日志文件_20250331.json、{orderID}_日志配套数据文件_20250331.json、{orderID}_系统漏洞数据集合_台账日志ID.json | json | 2-307-1346893412389499 | 日志文件、配套数据文件：2-307-1346893412389499（本次查询指令orderID）系统漏洞文件：该系统漏洞列表file对应的台账日志ID说明：压缩包内一般是N+2个文件，N为同期的回传结果类型的台账日志数量，例如1538+2个 | 日志文件：11日志配套文件：13系统漏洞文件：12 |  |
| 平台日志文件 – 任务/工单指令回传 | {orderID}_平台日志文件_20250331.json、{orderID}_日志配套数据文件_20250331.json | json | 2-305-1690657581837721600 | 日志文件、配套数据文件：2-305-1690657581837721600（本次回传指令orderID）说明：压缩包内一般是2个文件 | 日志文件：11日志配套文件：13 |  |
| 数据文件 | {orderID}_数据文件_20250331.json | json | 2-305-1690657581837721600 | 日志文件的orderID | 13 |  |
| 靶标部署信息 | {orderID}_北京移动_靶标部署信息_20250901.xlsx | file | 2-306-1690657581837721600 | 本次回传指令orderID | -1 | bsxx（注意该值必传） |

### 参数中关于 -1、null、N/A、"" 的说明

对于字符型中空值定义说明：

空字符串（""）：表示该字段有一个值，但这个值是一个空字符串。
null：表示该字段没有值，或者值未知/未设置。
N/A：是一个字符串值，用于表示该字段的值是“不可用”或“不适用”，它是一个有意义的字符串，而不是真正的空。

对于整型中无效值的定义说明：

对于必填参数没有实际的业务意义的情况下，如果值类型为整型，则可通过 -1 代表该值无效

对于复合参数类型中空值的定义说明：

采用当前类型的空值表示，包括 {}、[] 等

### 参数中关于 pwDictID 值范围的说明

pwDictID 采用16 位整型，取值范围 [0 : 65535] ，其中 [1 : 32767] 为省侧定义口令字典可使用的 pwDictID 范围，[32768 : 65535] 为部侧定义口令字典可使用的 pwDictID 范围。

### 参数中关于 pwData 值的说明

以行为单位，如果类型是 0-userPwd，则 用户名和密码之间使用 一个空格 分隔，例如：admin 123456；如果用户密码为空格，则值为空格，非空；注意区分空、空字符、空格的区别。

### 字段注意事项的说明

engRegParams中devIp长度为255，支持传递ipv6

logType 支持的长度为 2，支持查询全部的日志类型

所有字段默认全部驼峰命名

所有请求数据和响应数据严格遵守规范说明，字段错误、缺失或者多余均会导致接口交互失败

transferTime系统漏洞时间戳，该时间戳是系统漏洞的当前状态，不随着工单要求进行改变；比如某系统漏洞发现时间为1647530234，接收到系统漏洞排查工单，响应工单的时候该漏洞如果还是初始发现状态，则时间仍然为1647530234。

bkItemID 省平台记录台账ID，推荐按台账类型处置编码+天进行划分，比如108020250511

unitType 取值为网络单元类型代码的后四位值，比如 “0101”，且 1012 只代表 “运维管理网”

reqMsgCnt/ rspMsgCnt 处理逻辑：

序列化：将 JSON 对象序列化为字符串，得到jsonBytes。指定明确的字符集（UTF-8）。

加密：使用 SM4-GCM（使用之前通过 SM2 密钥交换协商好的密钥 key 和随机生成的 nonce），直接加密 jsonBytes，得到加密结果和认证标签。

传输：对加密结果进行 Base64 编码，作为 reqMsgCnt/ rspMsgCnt 的值；认证标签，密钥，nonce值在请求/响应头中传递。

解密：

从收到的消息中(reqMsgCnt/ rspMsgCnt)提取 Base64 编码字符串。

进行 Base64 解码，得到二进制数据 ciphertext。

从请求/响应头中提取X-Enc-Key、X-Enc-Nonce、X-Enc-Auth-Tag、X-Enc-Auth-Tag-File

对 ciphertext 进行解密验证操作。

如果验证成功，得到解密后的二进制字节流 decryptedBytes。

对decryptedBytes进行解码和JSON 反序列化，得到原始 JSON 明文对象。
