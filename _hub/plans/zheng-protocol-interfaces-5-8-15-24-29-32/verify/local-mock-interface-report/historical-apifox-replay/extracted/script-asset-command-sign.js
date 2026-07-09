const CryptoJS = require('crypto-js');

/**
 * 构造签名参数
 * @param {Object} requestData - 请求数据对象
 * @returns {Object} 签名参数字典
 */
function constructSignParams(requestData) {
    const params = {};

    params['IspCode'] = requestData.IspCode;
    params['OrgCode'] = requestData.OrgCode;
    params['TimeStamp'] = requestData.TimeStamp;

    // 查询指令
    const taskId = requestData.TaskID;
    if (taskId && taskId.trim() !== '') {
        params['TaskID'] = taskId;
        params['TaskType'] = requestData.TaskType;
        params['AssetTime'] = requestData.AssetTime;
        if (requestData.TaskParameter !== null)
            params['TaskParameter'] = requestData.TaskParameter;
        params['TaskParameter'] = requestData.TaskParameter || '';
        if (requestData.Content !== null)
            params['Content'] = requestData.Content;

        const data = requestData.Data;
        if (data && data.length > 0) {
            params['Data'] = '[' + data.join(',') + ']';
        }
    }

    // 工单指令
    const notifyID = requestData.NotifyID;
    if (notifyID && notifyID.trim() !== '') {
        params['NotifyID'] = notifyID;
        params['Feedback'] = requestData.Feedback;
        params['Title'] = requestData.Title;
        if (requestData.Content !== null)
            params['Content'] = requestData.Content;
        if (requestData.Files !== null)
            params['Files'] = requestData.Files;

        const data = requestData.Data;
        if (data && data.length > 0) {
            params['Data'] = '[' + data.join(',') + ']';
        }
    }

    // 扫描指令
    const scanID = requestData.ScanID;
    if (scanID && scanID.trim() !== '') {
        params['ScanID'] = scanID;
        params['ScanType'] = requestData.ScanType;

        const scanIP = requestData.ScanIP;
        if (scanIP && scanIP.length > 0) {
            params['ScanIP'] = '[' + scanIP.join(', ') + ']';
        }

        const scanPort = requestData.ScanPort;
        if (scanPort && scanPort.length > 0) {
            params['ScanPort'] = '[' + scanPort.join(', ') + ']';
        }

        const scanSystem = requestData.ScanSystem;
        if (scanSystem && scanSystem.length > 0) {
            params['ScanSystem'] = '[' + scanSystem.join(', ') + ']';
        }

        params['ScanTime'] = requestData.ScanTime;
    }

    // 专题指令
    const subjectID = requestData.SubjectID;
    if (subjectID && subjectID.trim() !== '') {
        params['SubjectID'] = subjectID;
        params['AssetTime'] = requestData.AssetTime;
        if (requestData.Content !== null)
            params['Content'] = requestData.Content;

        const data = requestData.Data;
        if (data && data.length > 0) {
            params['Data'] = '[' + data.join(',') + ']';
        }
    }

    return params;
}

/**
 * 检查签名是否不通过
 * @param {string} sign - 待验证的签名
 * @param {Object} params - 签名参数对象
 * @param {string} securityKey - 安全密钥
 * @returns {boolean} 签名是否不通过
 */
function calcSign(sign, params, securityKey) {
    // 按key排序并拼接字符串
    const sortedKeys = Object.keys(params).sort();
    const str = sortedKeys.filter(a => a !== 'Sign')
        .map(key => key + '=' + params[key]).join('&') + '&securityKey=' + securityKey;

    // 计算MD5
    const ca = CryptoJS.MD5(str).toString();

    console.log('str:\t' + str);
    console.log('ca:\t' + ca);
    console.log('sign:\t' + sign);
    console.log('sign == ca = ', sign === ca);
    return ca;
}

// 1. 依赖

// 2. 读变量
const appSecret = pm.environment.get("securityKey");
if (!appSecret) {
    throw new Error("请在环境变量里配置 app_key 与 app_secret");
}

// 3. 取请求数据
const bodyRaw = pm.request.body?.raw || '';        // raw/json/form 通吃

const br = JSON.parse(bodyRaw)
const params = constructSignParams(br)
br.Sign = calcSign(br.Sign, params, appSecret);
pm.request.body.update(JSON.stringify(br))
