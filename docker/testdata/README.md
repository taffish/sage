# Sage MGF smoke fixture 说明

`CaseSensitive/Fixture.MGF` 由 Sage `v0.14.7` 源码仓库中的官方极小测试谱图
`tests/LQSRPAAPPAPGPGQLTLR.mzML` 等价转换而来：保留同一 precursor、charge、
retention time、299 个 m/z 值和强度值，只把表示形式改为纯文本 MGF。

该路径有意同时包含大小写敏感目录名和大写 `.MGF` 后缀，用于验证
`v0.14.7` 修复的“打开 MGF 前错误地小写整个路径”回归。fixture SHA-256 为：

`065980dbff29ddc1cebe79c0574549f336bf311b60b8d855bb369dffb0fe15f6`

原始 mzML 和 FASTA 来自 <https://github.com/lazear/sage/tree/v0.14.7/tests>；
对应源码归档及这些测试资源遵循上游 MIT License。这个 fixture 只用于确定性的
离线 smoke，不代表生产质谱数据或科学正确性基准。
