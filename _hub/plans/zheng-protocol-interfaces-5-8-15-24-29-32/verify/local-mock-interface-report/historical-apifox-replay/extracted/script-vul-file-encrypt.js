const crypto = require('crypto-js');
const buffer = require('buffer');

// console.log(buffer)
const fd = pm.request.body.formdata;
const files = fd.filter(a => a.type === 'file' && a.key !== 'fileChunk')
const fc = fd.filter(a => a.key === 'fileChunk')[0];
if (files.length < 1) throw new Error('no files')
const sm2PubKeyHex = pm.environment.get('my_pub_key');

let reqMsgCnt = fd.get('reqMsgCnt');
reqMsgCnt = JSON.parse(reqMsgCnt);
const query = pm.request.url.query;
const msg = 'ctxCode=' + query.get('ctxCode') +
    '&ispCode=' + query.get('ispCode') +
    '&orderID=' + query.get('orderID') +
    '&orgCode=' + query.get('orgCode');
console.log(msg);
reqMsgCnt.sign = crypto.HmacSHA256(msg, sm2PubKeyHex).toString();
const b64ReqBody = crypto.enc.Base64.stringify(crypto.enc.Utf8.parse(JSON.stringify(reqMsgCnt)));
const encryptedResultStr = await pm.executeAsync(
    'file_encrypt.py',          // 文件名（放在外部程序目录）
    ["'" + files.map(a => a.src).join(',') + "'", sm2PubKeyHex, b64ReqBody]
);
const encryptedResult = JSON.parse(encryptedResultStr);
// console.log(encryptedResult);

files.forEach(a => fd.remove(a.key));
fd.remove('reqMsgCnt');
fd.add({ key: 'reqMsgCnt', value: encryptedResult.b64ReqBodyCiphertext });
// console.log(fd)
fc.src = encryptedResult.encryptedFilePath;

pm.request.headers.add({ key: 'X-Enc-Auth-Tag', value: encryptedResult.b64Tag });
pm.request.headers.add({ key: 'X-Enc-Auth-Tag-File', value: encryptedResult.b64TagFile });
pm.request.headers.add({ key: 'X-Enc-Key', value: encryptedResult.b64Key });
pm.request.headers.add({ key: 'X-Enc-Nonce', value: encryptedResult.b64Nonce });

pm.environment.set('encryptedFilePath', encryptedResult.encryptedFilePath);
