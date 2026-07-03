# 验证记录：验收测试套和 mock 套骨架

生成时间：2026-07-03

## 范围

- `G:\work\multi-feature_cheng\cheng-acceptance-tests`
- `G:\work\multi-feature_cheng\ministry-mock-suite`

本次只做无 PG/Redis 可跑的协议 contract 和 mock 骨架，不修改后端实现。

## 执行结果

### cheng-acceptance-tests

```powershell
python -m pytest --collect-only
```

结果：通过，收集到 15 个用例。

```powershell
python tools/run.py --suite smoke --env local
```

结果：通过，2 passed，13 deselected。

```powershell
python tools/run.py --suite contract --env local
```

结果：通过，9 passed，6 deselected。

### ministry-mock-suite

```powershell
python -m pytest
```

结果：通过，6 passed。

## Review 结论

1. `cheng-acceptance-tests` 已删除旧项目 staking/web3/actor/链上/MySQL/Redis 强依赖。
2. `cheng-acceptance-tests` 默认 suite 不需要 PG/Redis，也不要求后端正在运行。
3. 真实落库或真实后端路径只作为 `requires_pg` 或 `integration` 占位，默认跳过。
4. `ministry-mock-suite` 使用 plain envelope，后续真实 SM2/SM4 加密由 `gate-ministry-entry-contract` 的协议实现接入。
5. 本次没有修改 `features/gate-ministry-entry-contract/vul` 后端实现。

## 后续事项

1. 当前 mock 只能证明 fixture、receiver、sender、recorder 骨架可用；尚不能证明真实加密 envelope。
2. 等 `gate-ministry-entry-contract` 修完加密和分发后，再把 plain envelope 替换或扩展为真实加密 envelope。
3. 如果本地补齐 PostgreSQL，再打开 `CHENG_ACCEPT_RUN_PG=1` 增加真实落库验收。
