const crypto = require('crypto-js');               // Node 原生随机数
//console.log(crypto)

/* 2. 读取环境变量 & 请求体 */
const sm2PubKeyHex = pm.environment.get('my_pub_key');   // 130 位 04||X||Y
const bodyRaw = pm.request.body.raw || '{}';
const bodyJson = JSON.parse(bodyRaw);

/* 3. 生成 16 字节 SM4 密钥 & 16 字节随机数 */
const sm4Key = crypto.lib.WordArray.random(16);   // Buffer
const nonce = crypto.lib.WordArray.random(12);   // Buffer
// console.log('sm4Key', sm4Key)
// console.log('nouce', nonce)


/* 4. SM2 加密密钥（C1C3C2 顺序，输出 hex） */
console.log('nonceHex', nonce.toString(crypto.enc.Hex))
console.log('sm4KeyHex', sm4Key.toString(crypto.enc.Hex))
console.log('sm4KeyBase64:', sm4Key.toString(crypto.enc.Base64))

const encryptedKeyHex = await pm.executeAsync(
    'sm2_pk_jm.py',          // 文件名（放在外部程序目录）
    [ sm2PubKeyHex, sm4Key.toString(crypto.enc.Hex)],{
        command: 'python',
    }
);
console.log('encryptedKeyHex:', encryptedKeyHex)
encryptedKeyBase64 = crypto.enc.Base64.stringify(crypto.enc.Utf8.parse(encryptedKeyHex))

const reqRaw = JSON.stringify(bodyJson.reqMsgCnt || {})
console.log('reqRaw', reqRaw)
console.log(crypto.enc.Utf8.parse(reqRaw))
const sm4Encrypted = await pm.executeAsync(
    'sm4_encrypt.py',          // 文件名（放在外部程序目录）
    [crypto.enc.Utf8.parse(reqRaw), sm4Key.toString(crypto.enc.Hex), nonce.toString(crypto.enc.Hex)]
);
const cipherB64=JSON.parse(sm4Encrypted)
console.log('cipherB64',cipherB64)

/* 6. 回填加密结果 & 设置请求头 */
bodyJson.reqMsgCnt = cipherB64.b64Ciphertext;   // 密文 hex 写回
console.log('bodyJson', bodyJson)
pm.request.body.raw = JSON.stringify(bodyJson);

pm.request.headers.add({key: 'X-Enc-Auth-Tag', value: cipherB64.b64Tag});
pm.request.headers.add({key: 'X-Enc-Key', value: encryptedKeyBase64});
pm.request.headers.add({key: 'X-Enc-Nonce', value: nonce.toString(crypto.enc.Base64)});
