# 有限域契约验证

- 实现提交 `04dca88012d8fb75e214abee9cf17918d2bda0f5`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 8216 HLS M3U8 播放列表解析：校验 #EXTM3U 头与 TARGETDURATION、确保每片 #EXTINF 时长不超目标上限并识别 VOD/Live。
- [独立判据及枚举](model.k) 生成 6 个观察值，期望为真的有 2 个，为假的有 4 个。
- 输入边界为合法 VOD/Live 播放列表、缺失 #EXTM3U、缺失 TARGETDURATION 及分片超长边界组合。
- 契约文件 SHA-256 为 `0c07b9dd6262c8addf95bbd8eedd27d31fa8bb6816cc9af79aba8836ba81cf56`。

## 结果

```text
states: 11 generated, 6 distinct, 0 left on queue, depth 2
actions (times enabled): Done=5 Evaluate=5
VERDICT: PASS
states: 13 generated, 7 distinct, 0 left on queue, depth 2
actions (times enabled): Done=6 Evaluate=6
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `seg_dur > target_dur` 改为 `seg_dur >= target_dur` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
