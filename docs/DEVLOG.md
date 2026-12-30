# 开发日志（DEVLOG）

本文件由 `git log --date=iso` 重建，按本地日期（+0800）归档每次提交、当时的决策和
可复查的验证命令。完整提交清单与精确时间见 `docs/evidence/git-log-iso.txt`
（67 条，截至 `971dd53c`）；提交总数见 `docs/evidence/commit-count.txt`。

本文件不重写历史：所有条目对应仓库里已存在的提交，日期取自提交自身的 author date。

## 按日期归档

| 日期 | 提交数 | 主题与决策 | 当日/事后验证 |
| --- | --- | --- | --- |
| 2026-11-15 | 11 | 搭模块骨架（`d5a75c2`），实现 span/diagnostic/width/render_ansi/render_html，CLI 读编译器 JSON 并渲染（`9c8fa87`），写 ADR 0001 | `moon check`、`moon test`；`examples/render_demo` 输出与预期一致 |
| 2026-11-16 | 4 | 演示动画（`d224803`），CI 换成 checkout v5，README 加徽章与已发布包说明 | 本地重跑 demo 命令，输出与 `tools/demo/outputs.txt` 一致 |
| 2026-11-18 | 8 | 应用层主体：安全检查（`b0a863e`）、改用 error-report 渲染（`ab92d80`）、dry-run diff 与清单（`04c62c3`）、排序去重（`a3793e3`）、stale 与全或无事务（`b1b45ee`） | `moon test`；手工跑 `fix examples/fixes.tsv` 的 diff 与 `--write` |
| 2026-11-20 | 5 | 内容寻址锚点（`6acf5e3`）、三目标 CI（`512073f`）、发布 0.3.0（`8430b9e`） | CI 三目标 check/build/test；`moon publish` 0.3.0 |
| 2026-11-23 | 4 | 文件快照防重复应用（`e0d75ea`），FNV-1a 定标准向量（`cf68ccd`），CLI 烟测进 CI（`ba6abd4`） | `bash tools/e2e.sh`（当时的断言数）；CI 四作业 |
| 2026-11-25 | 7 | 文档补齐：需求、公开性、复杂度、依赖许可、与 moonreport 的对照；发布 0.4.2（`d7621e9`） | `moon test`；CI |
| 2026-11-27 | 1 | e2e 作业打印工具链版本（`6ff67fc`） | CI 日志确认版本行 |
| 2026-11-29 | 4 | 非 UTF-8 拒绝、写事务（`00d3e6d`），写失败单独计数（`6271cef`），demo 转录更新 | `bash tools/e2e.sh`；`moon run examples/autofix_demo` |
| 2026-11-30 | 6 | 删除语义、空替换列、路径前导空白、字节→字符区间、清单第五列快照（`8140de1`） | `moon test --deny-warn` 三目标；e2e |
| 2026-12-05 | 1 | 事务返回新文本并校验快照（`a3fb24a`） | 单测 + e2e |
| 2026-12-06 | 1 | 写失败回滚已写文件（`20b1253`） | 目录占位制造写失败，手工验证回滚行 |
| 2026-12-08 | 3 | 备份文件防截断（`3e41871`），断言备份不残留（`f0be6a1`），烟测可在 CI 与提权 runner 上跑（`b97c74b`，即 0.5.3 发布态） | `bash tools/e2e.sh`；mooncakes 0.5.3 发布（2026-12-08T11:05:01Z） |
| 2026-12-15 | 1 | README 补 rustfix 链接并刷新 demo 转录（`b6880f9`） | 手工重跑 demo 命令 |
| 2026-12-17 | 5 | 0.5.3 的 demo/来源整理（`f5f1dcc`、`e791b32`），CLI usage 补 snapshot（`ed7aab1`），功能状态与测试矩阵修正（`bd78119`），发布 0.5.4（`da7e595`） | `moon test`；CI run `50061169098`（四作业 success） |
| 2026-12-18 | 2 | 修 dry-run 不校验清单快照（`519c9df`），按修复后的 CLI 重录 demo（`7ccc486`） | 复跑 dry-run/`--write`/stale 三态 |
| 2026-12-19 | 3 | 发布 0.5.5（`1283cc0`），新增证据索引（`d05f830`），回填 CI（`057c2ee`） | CI run `50491345830` 四作业 success；mooncakes 0.5.5（2026-12-19T12:51:49Z） |
| 2026-12-20 | 1 | 场景夹具入库并指向证据索引（`971dd53c`） | CI run `50616796697` 四作业 success |

## 关键决策与验证命令

### 0.5.3 的基线（2026-12-08）

- `b97c74b` 是 `git log -S'version = "0.5.3"'` 命中的第一个提交，`bd78119` 仍是
  `0.5.3`，`da7e595` 起才是 `0.5.4`；因此 0.5.3 的发布内容对应 `b97c74b`。
- mooncakes 上 0.5.3 的 `created_at` 为 `2026-12-08T11:05:01.939036+00:00`
  （即 19:05:01 +0800），晚于 `b97c74b` 的提交时间 18:49:54 +0800，符合“先提交后发布”。
- 该版本当时没有打 tag；`v0.5.3` 是 2026-12-20 补打，指向 `b97c74b`，属于事后标注，
  不是发布当时的原始标签。

### 0.5.4 / 0.5.5 的 tag 也是补打的

- `v0.5.4` tagger 时间 2026-12-18 22:59:08 +0800，晚于发布时刻
  2026-12-17T13:54:23Z（21:54:23 +0800）。
- `v0.5.5` tagger 时间 2026-12-19 21:10:59 +0800，晚于发布时刻
  2026-12-19T12:51:49Z（20:51:49 +0800）。
- 三个 tag 都指向与已发布包逐文件一致（`moon.mod` 仅有 CRLF/LF 差异）的提交，
  比对输出见 `docs/evidence/package-0.5.3.txt`、`package-0.5.4.txt`、`package-0.5.5.txt`。

### 场景夹具的换行符（2026-12-20）

- 复跑场景 3 时发现：`core.autocrlf=true` 的检出会把 `examples/vignette/mig/b.mbt`
  的 LF 改成 CRLF，清单里“第 24 字节起 3 字节”因此落到空格上，产出
  `let c =newd + 2`，与预期 `let c = new + 2` 不符。
- 决策：新增 `.gitattributes`，把 `examples/**` 标记为 `-text`，让 git 不做换行转换；
  重新检出后三个场景全部按 README 复跑通过（日志见 `docs/evidence/scenario-*.txt`）。
- 这条缺陷只影响“用字节偏移的示例夹具在 Windows 默认配置下重放”，不影响库的
  安全检查逻辑；已在 README 的 Requirements 写明。

### 证据补齐第二轮（2026-12-20）

- 场景 2、3 在内容 HEAD `bb255ff` 上重跑，为不污染工作区，把工作树复制到仓库外临时目录，
  fixtures 按字节复制；日志 `docs/evidence/scenario-2-ci-bot-head.txt`、
  `scenario-3-migration-head.txt`。
- 比对 0.5.5 包与 HEAD：`crates/` + `cmd/` 23 个文件逐个 SHA-256 相同；
  `docs/evidence/package-0.5.5-vs-HEAD.txt`。随后 6 个提交只改文档、示例与工具，0.5.6
  未发布。
- 新增 `docs/submission/`（仍为空，待参赛者本人补回执与群截图）与
  `docs/evidence/official-site-check.md`（官网正文已抓取，逐栏人工核对未完成）。
- 缺口开 issue #2；上面这批文档改动走 PR #3（rebase 合并），之后 `620579a` 为内容
  HEAD，71 条提交，CI run 50636851915 四作业 success。
- 最终复跑记录 `docs/evidence/final-verification.txt`：check 0，wasm-gc/js 各 66/66，
  e2e 48/48，demo 0；本机 native 仍因缺 MSVC 失败。

### 证据补齐第三轮（2026-12-22）

- 匿名浏览器逐页打开仓库、run 50637254941、PR #3/#4、issue #2 与 mooncakes 三个版本页，
  截图与访问时间存 `docs/evidence/browser/`、`browser-check.md`；此前 `api.github.com`
  本地请求失败的问题不再影响页面级核验。
- `gh run view 50637254941` 存 `docs/evidence/ci-50637254941.json`：HEAD 6723b13，四作业
  check(wasm-gc/js/native)+e2e 均 success。提交标题 `(#2)` 是 issue 编号，PR 实际是 #3，
  已在 EVIDENCE 第 4 节对齐。
- 官网逐栏核对：17 栏对照表 + 4 条口径差异（群昵称、350/500 章程内部版本差、季度奖金、
  MoonBit365 注册），截图 `browser/official-site.png`。
- 全新目录克隆 6723b13：clone 4.9s、moon update 12.2s、check 1.6s、三目标 66/66、
  e2e 48/48（13.8s）、demo 0；native 因本机无 MSVC 失败。三个场景在同一干净目录重放，
  含 --write、unchanged、stale 与回滚。日志 `docs/evidence/clean-clone-6723b13.log`。
- 发现运行 moon run/test 会改写 3 个被跟踪的 pkg.generated.mbti，已在日志中如实记录，
  未把“工作区干净”写成无条件成立。
- 2026-12-22 收尾轮：把 EVIDENCE 第 1 节对齐到 `99972fb`（73 条），写明
  `6723b13..99972fb` 只改 docs/README/CHANGELOG、`crates/` `cmd/` `examples/` 无差异；
  补 `99972fb` 的 CI run 51020433632（四作业 success）JSON 与提交页/run 页匿名截图；
  再在全新目录克隆 `99972fb` 复跑 check、三目标 66/66、e2e 48/48、demo 与三个场景。
  日志 `docs/evidence/clean-clone-99972fb.log`、`final-verification-2026-12-22.txt`。

## 过程记录与后续流程

- Issues：2 条（#1 已关闭；#2 记录报名回执与群记录缺失，开启中）；Pull Request：
  3 条（#3、#4、#5，均已 rebase 合并）。
- 提交集中在 2026-11-15 至 2026-12-22 的 18 个日期，属于单人顺序开发。
- 后续功能修复从 issue 开始、经 PR 合并；纯证据/文档回填允许直接提交到 `main`，并在
  EVIDENCE 记录对应 CI run；本文件不追溯改写既有提交。

### Fixpoint 收敛循环（2026-12-30）

- 新增 `crates/fix/fixpoint.mbt`：`apply_fixpoint(text, producer, max_rounds)` 反复用当前文本调用
  调用方给出的 producer，直到它不再返回 fix。终止有三种：`Converged`（producer 返回空集，或返回
  的集合应用后一个字节都没变——再问只会重复，故视为不动点）、`Refused`（某轮未通过 range、
  boundary、overlap 检查，返回该轮输入文本，未被改动）、`LimitReached`（轮数用尽而 producer 仍有
  fix，返回最后一版文本）。`max_rounds` 必须由调用方给出，因此不收敛的 producer 只会耗尽上限，
  不会挂住批处理；上限为 0 时仍问一次 producer，用于区分“无事可做”和“有 fix 但被上限拦住”。
- CLI 仍保持一次应用（README 功能表写明 library-only），本轮不改 `cmd/errata/main.mbt`。
- 测试 `crates/fix/fixpoint_wbtest.mbt` 7 条：两轮收敛、上限截断、零上限、字节不变的空操作集、
  首轮拒绝、次轮拒绝（保留被拒那轮的文本）。
- 验证（2026-12-30，本机 Windows，moon `0.1.20261218`）：`moon check --deny-warn` exit 0；
  `moon test --deny-warn` 的 default / wasm-gc / js 三目标各 73 passed / 0 failed；
  `bash tools/e2e.sh` 48 passed / 48 assertions，exit 0；`moon run examples/autofix_demo` exit 0，
  输出仍为 `applied: let y = y + 1` 与 `refused: fixes 0 and 1 overlap`。
- 未做：`Per-outcome exit codes` 保持 not implemented；0.5.6 未发布（mooncakes 当前登录账号为
  `qqq66668`，不是 `cp15695540483`，没有该模块的发布授权）。
