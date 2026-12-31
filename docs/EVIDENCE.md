# 交付说明与证据索引

## 0. 本文件的定位

- **申报书仍是验收基准**：《errata 申报书 .md》原文未改动，判断“是否达标”以它为准。
- 本文件只做两件事：记录 **0.5.3 → 0.5.5** 期间申报书快照与实际交付的差异；给出每条
  差异可点开的证据（文件路径、链接、SHA、退出码、实测输出）。
- 本文件不写“已验证 / 已通过”这类结论词。凡是没拿到实际输出的，一律写“待补”，
  并在第 12 节汇总。所有命令均在仓库根目录执行，本地时间 +0800，CI 为 UTC。

## 1. 版本与提交基线

申报书《errata 申报书.md》原文未改动，仍是验收基准。它记录的是 **0.5.3 快照**：
`@0.5.3`、55 条有效提交、65 passed、烟测 41 passed、CI run `48043615952`（四作业绿）；
该 run 的 `headSha` 为 `b97c74b042a2f7f7bffa82d13a73aedcc1550d3b`，
`git rev-list --count b97c74b` = 55，与申报书数字吻合。仓库当前状态与之逐项对照：

| 项目 | 申报书快照（0.5.3） | 当前仓库 | 证据 |
| --- | --- | --- | --- |
| 版本号 | “随 @0.5.3 交付” | `moon.mod` 为 0.5.5；mooncakes 最新 0.5.5 | `moon.mod:3`；第 3 节 |
| HEAD | `b97c74b`（0.5.3） | `f951a00`（81 条，2026-12-25T19:03:20+08:00 作者时间）；相对内容基线 `99972fb` 只改文档/证据，`crates`、`cmd`、`examples` 未变 | `docs/evidence/git-log-f951a00.txt`（81 行，仅 SHA/时间/标题，不含作者邮箱）；`git diff --name-status 99972fb f951a00` |
| 提交总数 | 55（`b97c74b`） | **81**（`f951a00`） | `docs/evidence/commit-count.txt`（`f951a00 81`）；`git rev-list --count f951a00` = 81 |
| tag | 无 v0.5.3 | `v0.5.3`→`b97c74b`、`v0.5.4`→`da7e595`、`v0.5.5`→`1283cc0` | 本节下文 |
| 白盒测试 | 65 passed | 66 passed（三目标） | 第 5 节 |
| 烟测 | 41 passed | 48 assertions | 第 5 节 |
| CI | run `48043615952`（`b97c74b`，四作业 success） | 证据基线 `4d67257` 的 run `51092667117`；当前 HEAD `f951a00` 的 run `51774647620`（均四作业 success）；更早基线的 run 见第 4 节 | 第 4 节 |

本表对应已推送的 HEAD `f951a00`（81 条）。本文件本次回填自身又会生成一条新文档提交，
HEAD 再前进 1 条并生成新 run；该 run 的结论以 Actions 列表为准，本表不预先声明，
不要把 81 当成本次回填提交后的最终条数。

`b97c74b` 实测就是 55 条（`git rev-list --count b97c74b` = 55），申报书数字在快照时刻
准确。其后 `ed7aab1`、`bd78119`、`da7e595`（0.5.4）为文档/帮助文本；`519c9df` 是
0.5.3 之后唯一改运行行为的提交（dry-run 快照预检，另加 1 条白盒测试、4 条 e2e 断言）；
`7ccc486`、`1283cc0`（0.5.5）及其余提交只改文档、演示与证据。`620579a` 是 PR #3 以
rebase 合并到 main 的提交，标题里的 `(#2)` 指 issue #2（不是 PR #2）；`6723b13` 是 PR #4
合并后的主分支提交；`99972fb`（PR #5 合并）之后为 `6fa5de2`、`cfe764c`、`e908c9a`、
`a5ca63a`、`c208d73` 共 5 条文档提交。

`git diff --name-status 6723b13 99972fb` 共 20 个文件，全部是 `docs/`、`README.md`、
`CHANGELOG.md`；`git diff --name-status 6723b13 99972fb -- crates cmd examples` 输出为空。
`git diff --name-status 99972fb f951a00` 为 35 个文件，全部在 `docs/`、`README.md`、
`CHANGELOG.md` 下；`git diff --name-status 99972fb f951a00 -- crates cmd examples` 输出为空。
因此 **55 与 81、`b97c74b` 与 `f951a00` 的差别除 `519c9df` 外都只是文档与证据**，
库代码、CLI 代码和示例与 `6723b13` 相同。当前 HEAD `f951a00` 的 81 条提交清单见
`docs/evidence/git-log-f951a00.txt`（只含 SHA、作者时间与标题，不含作者邮箱）；
`git-log-cfd167f.txt`、`git-log-fe44d54.txt`、`git-log-c208d73.txt`、`git-log-4d67257.txt`、
`git-log-2786882.txt` 是此前历史状态的清单，只作历史记录保留；旧 `docs/evidence/git-log-iso.txt`
生成时停在 `6723b13`，同样只作历史记录。

### v0.5.3 的基线提交与补打 tag

- `git log -S'version = "0.5.3"'` 只命中 `b97c74b`（2026-12-08 18:49:54 +0800）与
  `da7e595`（改成 0.5.4）。`bd78119` 仍是 0.5.3，因此 0.5.3 的发布内容对应 `b97c74b`。
  直接依据：0.5.3 的包与 `b97c74b` 逐文件一致（第 3 节），与 `bd78119` 有 6 个文件不同。
- 仓库原先只有 `v0.5.4`、`v0.5.5`，没有 `v0.5.3`。申报书所称“随 @0.5.3 交付”对应的
  提交当时未打 tag。
- 2026-12-20 20:13:41 +0800 补打 annotated tag `v0.5.3`（tag 对象 `6a26020`）指向
  `b97c74b`。这是**事后标注**，不是发布当时打的；tag message 里写明了这一点。
- 若把 v0.5.3 指向 `da7e595` 会与“该提交 `moon.mod` 已是 0.5.4”自相矛盾，故没有这么做。

### 三个 tag 的补打时间与发布时刻

| tag | 指向 | tagger 时间 | mooncakes 发布时间 | 事实 |
| --- | --- | --- | --- | --- |
| `v0.5.3` | `b97c74b` | 2026-12-20 20:13:41 +0800 | 2026-12-08T11:05:01Z（19:05:01 +0800） | tag 晚 12 天，补打 |
| `v0.5.4` | `da7e595` | 2026-12-18 22:59:08 +0800 | 2026-12-17T13:54:23Z（21:54:23 +0800） | tag 晚约 25 小时，补打 |
| `v0.5.5` | `1283cc0` | 2026-12-19 21:10:59 +0800 | 2026-12-19T12:51:49Z（20:51:49 +0800） | tag 晚约 19 分钟，补打 |

发布时间来源是 mooncakes 页面内嵌的模块记录（`created_at` 字段），已逐版存成
`docs/evidence/mooncakes-page-0.5.3.json`、`-0.5.4.json`、`-0.5.5.json`。

## 2. 本地与远端 HEAD

- `dbe1dee`（2026-12-20 19:00:59 +0800）与 `971dd53c`（19:03:24 +0800）标题相同、
  父提交同为 `057c2ee`、`git diff --stat` 为空，作者同为
  `errata <cp15695540483@users.noreply.github.com>`；前者是本机重复提交，后者是远端 main。
- 为避免再一次改写已推送历史，本地执行 `git reset --hard origin/main`，现本地 HEAD =
  `971dd53cf1feab1c4cbffa31fd61c68a13242a8f`，`git status` 干净，`git rev-list --count` = 67。
- 此前的 `git ls-remote` 凭据失败，原因是 `gh` 的活动账号不是 `cp15695540483`；
  `gh auth switch --user cp15695540483` 之后 `git fetch`、`git ls-remote` 均成功。
- 证据：第 1 节的日志文件与计数文件。
- 2026-12-20 之后本地与远端再次统一：PR #3 以 rebase 方式合并，`git pull --ff-only`
  后本地 HEAD = 远端 main = `620579a293765b5ac957f8bdd09ea61cffaf7d69`，共 71 条，
  `git status` 无未提交改动。`git ls-remote` 在 `gh auth switch --user cp15695540483`
  之后可正常执行。
- 2026-12-22 再次核对：PR #4 以 rebase 合并，本地 HEAD = 远端 main =
  `6723b131bc57ebc327c9285c24982f7db21bb102`，72 条，`git status` 干净；
  `git ls-remote origin refs/heads/main` 返回同一 SHA。其后本文件的更新只改 `docs/`。
- 2026-12-25 本轮核对：已推送 HEAD `f951a002984ca1f59c351e9e9c470730187e04bd`，
  `git ls-remote origin refs/heads/main` 返回同一 SHA，`git rev-list --count HEAD` = 81；
  本轮回填只改 `README.md` 与 `docs/`，本文件本次回填提交本身尚未推送，其新 run 待 Actions
  生成（改动清单见第 3、4、9、14 节）。

## 3. mooncakes 发布（0.5.3 / 0.5.4 / 0.5.5）

> 2026-12-30 追加：0.6.0 已发布（0.5.5 之后唯一的版本，含 `apply_fixpoint`），本节标题与下表
> 只覆盖 0.5.3–0.5.5 当时的记录；0.6.0 的发布输出、时间戳与 checksum 见第 16 节。

| 版本 | 页面 | 发布时间（UTC） | checksum | 对应提交 |
| --- | --- | --- | --- | --- |
| 0.5.3 | https://mooncakes.io/docs/cp15695540483/errata@0.5.3 | 2026-12-08T11:05:01.939036Z | `b8f3d1ca1ee4f719f2733256fa489638c2da4ed7e8b7314fd3db24d44d57410b` | `b97c74b` |
| 0.5.4 | https://mooncakes.io/docs/cp15695540483/errata@0.5.4 | 2026-12-17T13:54:23.761096Z | `56b9fda74d0b0513efe9a217850995fafd5c66077b2e6c2558518309bcc07503` | `da7e595` |
| 0.5.5 | https://mooncakes.io/docs/cp15695540483/errata@0.5.5 | 2026-12-19T12:51:49.815631Z | `216f2a64511f3c57939dc9c633f1257fadaab6e3dc79daf0421f39fe1e6cbfb8` | `1283cc0` |

- 元数据来源：`https://mooncakes.io/api/v0/modules/cp15695540483/errata`（只返回最新版
  元数据，存为 `docs/evidence/mooncakes-module.json`）；三个版本的 `created_at` 与
  checksum 取自各自文档页内嵌记录，存为 `docs/evidence/mooncakes-page-0.5.x.json`，
  汇总在 `docs/evidence/mooncakes-versions.txt`。
- `build_status` = `success`，`yanked` = false。

### 包内容 vs 提交：逐文件 SHA-256

脚本 `tools/compare_package.py` 用 `git ls-tree` + `git cat-file` 读提交里的原始字节
（不用 `git archive`，因为本机 `core.autocrlf=true` 会把归档里的文本改成 CRLF，导致
47 个文件全部报差异的假结果），再把下载到的包逐文件哈希比对。

| 版本 | 包文件数 | 共同文件 | 逐字节相同 | 仅 EOL 不同 | 内容不同 | 结果 |
| --- | --- | --- | --- | --- | --- | --- |
| 0.5.3 vs `b97c74b` | 47 | 47 | 46 | 1（`moon.mod` CRLF） | 0 | MATCH |
| 0.5.4 vs `da7e595` | 45 | 45 | 44 | 1（`moon.mod` CRLF） | 0 | MATCH |
| 0.5.5 vs `1283cc0` | 48 | 47 | 47 | 0 | 0 | MATCH |

完整输出：`docs/evidence/package-0.5.3.txt`、`package-0.5.4.txt`、`package-0.5.5.txt`。
排除项固定为 `.gitignore`、`.github/**`，打包附加项为 `trace.json`。0.5.3/0.5.4 的
`moon.mod` 只有 `\r\n` 与 `\n` 的差别（486 字节 vs 468 字节），除此之外没有差异。

### 0.5.5 之后的提交不改源码（0.5.6 未发布）

0.5.5 包对应 `1283cc0`。其后直到 `f951a00` 的提交只改 README、`docs/`、`examples/`、
`tools/` 与 `.gitattributes`，`crates/` 与 `cmd/` 未动（`git diff --name-status 1283cc0
f951a00 -- crates cmd` 为空）。用同一个脚本把 0.5.5 包与证据基线 `4d67257` 再比一次：
`4d67257` 与当前 `f951a00` 的 `crates/`+`cmd/` 树逐文件相同（`git diff 4d67257 f951a00
-- crates cmd` 为空），故该比对结论对当前 HEAD 同样成立。

- 2026-12-23 实跑命令：`python tools/compare_package.py --commit 4d67257 --package <0.5.5
  包目录>`；输出存为 `docs/evidence/package-0.5.5-vs-4d67257.txt`（树 113 文件 / 包 48 文件 /
  共同 47：41 个逐字节相同、6 个不同）。
- 6 个不同文件：`README.md`、`CHANGELOG.md`、`docs/DEPENDENCIES.md`、`docs/demo.gif`、
  `tools/demo/commands.txt`、`tools/demo/outputs.txt`；其余共同文件相同。
- **`crates/` + `cmd/` 共 23 个文件，逐个字节与 `f951a00` 相同，`differences: 0`**（结果
  追加在 `docs/evidence/package-0.5.5-vs-4d67257.txt` 末尾；`crates/cmd` 自 `1283cc0` 起
  未变）。`docs/EVIDENCE.md`、`docs/DEVLOG.md`、`docs/evidence/**`、`docs/submission/`、
  `.gitattributes` 等 66 个文件是包外新增内容。
- 旧文件 `docs/evidence/package-0.5.5-vs-HEAD.txt` 的树只有 88 个文件（与 `bb255ff` 的树
  文件数一致），写 5 个差异且没有 `CHANGELOG.md`：当时包内 CHANGELOG 与树相同，之后
  CHANGELOG 才更新，所以当前为 6 个。旧文件保留它只为说明 5→6 的变化，不当作当前结论。
- **结论：包与仓库的差异仅为文档与演示文件（含 CHANGELOG），`crates/` 与 `cmd/` 一致。**
- **6 个不同文件的逐项解释**（全部是发布后对文档与演示的更新，没有源码差异）：
  - `README.md`：补 Requirements（Windows 需 Git Bash、native 需 MSVC/gcc）、三个场景的
    输入/命令/预期输出、`git checkout -- examples` 重放步骤、计数更新；
  - `CHANGELOG.md`：0.5.5 发布后累积的 Unreleased 文档/证据条目；
  - `docs/DEPENDENCIES.md`：补版本号与 `moonbitlang/x` 0.5.7 一行；
  - `docs/demo.gif`：2026-12-20 按 `d575a44` 工作树重录（47 帧，526333 字节）；
  - `tools/demo/commands.txt`、`tools/demo/outputs.txt`：随重录同步的 3 条命令与输出。
- **0.5.5 之后新增的 9 个 `examples/vignette/**` 夹具**（`demo-snapshot.tsv`、
  `linter/fixes.tsv`、`linter/src.mbt`、`mig/a.mbt`、`mig/b.mbt`、`mig/fixes.tsv`、
  `rollback/fixes.tsv`、`rollback/p.mbt`、`rollback/q.mbt`）**不在 0.5.5 包内**；
  `git diff --name-status 1283cc0 HEAD -- examples/vignette` 显示 9 个 A。它们是 README
  三个场景的可重放夹具，供仓库内复现使用。
- **0.5.6 的处置：本轮不发布**。理由：发布需要改 `moon.mod` 版本、重打包并取得
  `cp15695540483` 账号发布授权，本轮未取得；0.5.5 的库/CLI 字节已与 HEAD 相同，缺的只是
  包内文档、CHANGELOG 与演示文件。这里只声明“不发布”，不把准备发布写成已发布，也不改
  已发布包。
- **是否重发 0.5.6 的建议**：不为纯文档差异重发。`crates/` + `cmd/` 23 个文件已与 HEAD
  逐字节一致，重发只会换一个版本号并重复同源码；若赛事明确要求 mooncakes 包内 README
  与仓库同步，再在取得账号发布授权后发 0.5.6，并重新核对包内容。
- 0.5.4、0.5.5 的页面、版本号与发布时间见本节表格首三行；0.5.5 页面
  https://mooncakes.io/docs/cp15695540483/errata@0.5.5 于 2026-12-19T12:51:49Z 发布，
  0.5.4 页面 https://mooncakes.io/docs/cp15695540483/errata@0.5.4 于
  2026-12-17T13:54:23Z 发布；两页在匿名会话中均可打开，截图
  `docs/evidence/browser/mooncakes-0.5.4.png`、`browser/mooncakes-0.5.5.png`。

## 4. CI

| run | commit | 时间（UTC） | 结论 | 四作业 |
| --- | --- | --- | --- | --- |
| https://github.com/cp15695540483/errata/actions/runs/48043615952 | `b97c74b` | 2026-12-08T10:49:23Z | success | check (js)/(wasm-gc)/(native)、e2e 全部 success（申报书 0.5.3 快照基线） |
| https://github.com/cp15695540483/errata/actions/runs/50061169098 | `da7e595` | 2026-12-17T13:13:32Z | success | check (native)/(js)/(wasm-gc)、e2e 全部 success |
| https://github.com/cp15695540483/errata/actions/runs/50616796697 | `971dd53c` | 2026-12-20T11:03:28Z | success | 同上，全部 success |
| https://github.com/cp15695540483/errata/actions/runs/50624964892 | `d575a44` | 2026-12-20T12:26:31Z | success | 同上，全部 success（本证据提交） |
| https://github.com/cp15695540483/errata/actions/runs/50625130671 | `a3595c1` | 2026-12-20 | success | 同上，全部 success（CI 回填提交） |
| https://github.com/cp15695540483/errata/actions/runs/50636851915 | `620579a` | 2026-12-20T14:22:13Z | success | check (js)/(native)/(wasm-gc)、e2e 全部 success |
| https://github.com/cp15695540483/errata/actions/runs/50637254941 | `6723b13` | 2026-12-20T14:26:04Z | success | check (js)/(native)/(wasm-gc)、e2e 全部 success（上一内容基线） |
| https://github.com/cp15695540483/errata/actions/runs/51020433632 | `99972fb` | 2026-12-22T09:18:39Z | success | check (js)/(native)/(wasm-gc)、e2e 全部 success（内容基线） |
| https://github.com/cp15695540483/errata/actions/runs/51058288253 | `e908c9a` | 2026-12-22T15:05:00Z | success | check (wasm-gc)/(js)/(native)、e2e 全部 success（#60；匿名页面截图 `docs/evidence/browser/ci-run-51058288253.png`） |
| https://github.com/cp15695540483/errata/actions/runs/51092667117 | `4d67257` | 2026-12-22T15:13:53Z | success | check (native)/(wasm-gc)/(js)、e2e 全部 success（证据基线，树与当前 HEAD 相同） |
| https://github.com/cp15695540483/errata/actions/runs/51731120520 | `2786882` | 2026-12-25T05:20:56Z | success | check (native)/(wasm-gc)/(js)、e2e 全部 success（amend 前的中间提交） |
| https://github.com/cp15695540483/errata/actions/runs/51732096943 | `c208d73` | 2026-12-25T05:28:44Z | success | check (js)/(native)/(wasm-gc)、e2e 全部 success（前一提交） |
| https://github.com/cp15695540483/errata/actions/runs/51773450809 | `fe44d54` | 2026-12-25T10:52:20Z | success | check (native)/(wasm-gc)/(js)、e2e 全部 success（前一提交） |
| https://github.com/cp15695540483/errata/actions/runs/51774065247 | `cfd167f` | 2026-12-25T10:57:32Z | success | check (js)/(wasm-gc)/(native)、e2e 全部 success（前一提交） |
| https://github.com/cp15695540483/errata/actions/runs/51774647620 | `f951a00` | 2026-12-25T11:02:16Z | success | check (wasm-gc)/(native)/(js)、e2e 全部 success（已推送 HEAD `f951a00`） |

- 内容基线 `99972fb` 的 run 是 `51020433632`（第 57 号运行）；`gh run view 51020433632
  --json status,conclusion,headSha,jobs` 原始结果存为 `docs/evidence/ci-51020433632.json`，
  `status=completed`、`conclusion=success`、`headSha=99972fb…`，四个作业分别为
  `check (wasm-gc)`、`check (native)`、`check (js)`、`e2e`，均为 `completed/success`。
  匿名浏览器打开同一页面：`docs/evidence/browser/ci-run-51020433632.png`（显示 `#57`、
  `99972fb`、`Success`、`49s`）。
- 最终文档提交 `e908c9a` 的 run 为 `51058288253`（#60）：匿名浏览器页面显示 `e908c9a`、`Status Success`、`46s`、`check (wasm-gc)` / `check (js)` / `check (native)` / `e2e` 四项均绿（截图 `docs/evidence/browser/ci-run-51058288253.png`）。
- 证据基线 `4d67257` 的 run 为 `51092667117`（第 62 号运行）：`gh run view 51092667117
  --json status,conclusion,headSha,createdAt,event,url,jobs` 原始结果存为
  `docs/evidence/ci-51092667117.json`，字段为 `status=completed`、`conclusion=success`、
  `headSha=4d67257d32a1ff16f0f504525699f9f32f28e58a`、`createdAt=2026-12-22T15:13:53Z`、
  `event=push`，四个作业 `check (native)`、`check (wasm-gc)`、`check (js)`、`e2e` 均为
  `completed/success`。`4d67257` 与当前 `f951a00` 的 `crates/`+`cmd/` 相同，该结论对当前 HEAD 同样成立。
- 2026-12-25 五次 run（原始 JSON：`docs/evidence/ci-51731120520.json`、
  `ci-51732096943.json`、`ci-51773450809.json`、`ci-51774065247.json`、
  `ci-51774647620.json`）：
  - `51731120520`：`headSha=2786882067d494f53c739e6b2d1468ec87f8fb1c`、
    `createdAt=2026-12-25T05:20:56Z`、`event=push`，四作业 `check (native)`、
    `check (wasm-gc)`、`check (js)`、`e2e` 均 `completed/success`；`2786882` 后被 amend
    为 `c208d73`，两者树相同。
  - `51732096943`：`headSha=c208d73d0efff6aa0fb3ec1e44fbfad223d84895`、
    `createdAt=2026-12-25T05:28:44Z`、`event=push`，四作业 `check (js)`、`check (native)`、
    `check (wasm-gc)`、`e2e` 均 `completed/success`。
  - `51773450809`（第 65 号运行）：`headSha=fe44d547b292199458bc8671196ddc37534b00d1`、
    `createdAt=2026-12-25T10:52:20Z`、`event=push`，四作业 `check (native)`、
    `check (wasm-gc)`、`check (js)`、`e2e` 均 `completed/success`。
  - `51774065247`（第 66 号运行）：`headSha=cfd167fec74bc4ab47c3bd6c781d0a64de51b73c`、
    `createdAt=2026-12-25T10:57:32Z`、`event=push`，四作业 `check (js)`、
    `check (wasm-gc)`、`check (native)`、`e2e` 均 `completed/success`。
  - `51774647620`（第 67 号运行）：`headSha=f951a002984ca1f59c351e9e9c470730187e04bd`、
    `createdAt=2026-12-25T11:02:16Z`、`event=push`，四作业 `check (wasm-gc)`、
    `check (native)`、`check (js)`、`e2e` 均 `completed/success`。
- 本文件本次回填提交在 `f951a00` 之后，其新 run 由 Actions 在推送后生成；运行列表见
  https://github.com/cp15695540483/errata/actions?query=branch%3Amain ，该 run 结论以
  Actions 列表为准，本文件不预先声明。
- 其后的文档提交 `6fa5de2` 与 `cfe764c` 各生成一次 run：`51057452050` 与 `51057902839`，
  原始结果分别存为 `docs/evidence/ci-51057452050.json`、`ci-51057902839.json`，
  `status=completed`、`conclusion=success`，四个作业
  `check (native)`、`check (js)`、`check (wasm-gc)`、`e2e` 全部 success；两提交只改
  `docs/`、`README.md`、`CHANGELOG.md`。本文件所在的更新提交之后仍会有一次新的 run，
  结论以 Actions 列表为准，本文件不预先声明。
- 上一内容基线 `6723b13` 的 run 是 `50637254941`；同类 JSON 存为
  `docs/evidence/ci-50637254941.json`，四个作业同样为 `completed/success`。匿名浏览器页面：
  `docs/evidence/browser/ci-run-50637254941.png`。
- 两个 run 的差别只对应 `6723b13..99972fb` 的文档提交（见第 1 节）；代码与示例未变。
- 本文件本次更新提交在 `99972fb` 之后，同样只改 `docs/`、`README.md` 与 `CHANGELOG.md`；
  它的 CI 由 Actions 在推送后生成，本文件不预先声明其结论。运行列表见
  https://github.com/cp15695540483/errata/actions?query=branch%3Amain 。

### PR / Issue 链接清单（编号对齐）

| 编号 | 类型 | 标题 | 状态 | 链接 |
| --- | --- | --- | --- | --- |
| #1 | Issue | Record the directory-occupied backup path as the portable write-failure construct | CLOSED（2026-12-18T15:01:08Z） | https://github.com/cp15695540483/errata/issues/1 |
| #2 | Issue | docs(submission): 报名回执与赛事群记录仍缺失（验收阻断项） | OPEN（2026-12-20T14:21:04Z） | https://github.com/cp15695540483/errata/issues/2 |
| #3 | PR | docs: re-run scenarios at HEAD and prove the 0.5.5 package sources | MERGED（2026-12-20T14:22:10Z） | https://github.com/cp15695540483/errata/pull/3 |
| #4 | PR | docs: record the latest CI run and final local verification | MERGED（2026-12-20T14:26:01Z） | https://github.com/cp15695540483/errata/pull/4 |
| #5 | PR | docs: verify page access, CI, official-site rules and clean-clone replay | MERGED（2026-12-22T09:18:36Z），合并提交 `99972fb` | https://github.com/cp15695540483/errata/pull/5 |

- 编号说明：`620579a` 的提交标题末尾是 `(#2)`，这是 GitHub squash/rebase 时**按 PR 正文
  里的 `Refs #2` 自动带上的 issue 编号**，不是 PR 编号；该提交实际由 **PR #3** 合并。
  `6723b13` 由 PR #4 合并，标题不带编号；`99972fb` 由 PR #5 合并。三个 PR 的页面截图在
  `docs/evidence/browser/pr-3.png`、`pr-4.png`、`pr-5.png`，issue #2 在 `browser/issue-2.png`。
- 匿名可访问性：上述 PR #3/#4/#5 页面、issue #2 与仓库首页在 2026-12-22 的匿名会话中
  均能打开，记录见 `docs/evidence/browser-check.md`。
- 上表每个 run 的 `status`/`conclusion`/`headSha` 与四作业结果均存为
  `docs/evidence/ci-<run>.json`（`gh run view --json
  status,conclusion,headSha,createdAt,event,url,jobs`；`ci-d575a44.json` 对应 run
  `50624964892`），文件清单以 `docs/evidence/` 目录为准。
- 申报书引用的 `48043615952` 现在可访问，结论 success；当时 HEAD 是 `b97c74b`（0.5.3 快照）。

## 5. 测试计数

本机（Windows，`moon 0.1.20261104`，`_build` 已预热）：

| 命令 | 退出码 | 实测输出 | 耗时 | 原始日志 |
| --- | --- | --- | --- | --- |
| `moon check --deny-warn` | 0 | `Finished. moon: no work to do` | 0.21s | `docs/evidence/moon_check_--deny-warn.txt` |
| `moon test --deny-warn` | 0 | `Total tests: 66, passed: 66, failed: 0.` | 0.37s | `moon_test_default.txt` |
| `moon test --target wasm-gc --deny-warn` | 0 | 同上 | 0.32s | `moon_test_--target_wasm-gc.txt` |
| `moon test --target js --deny-warn` | 0 | 同上 | 0.50s | `moon_test_--target_js.txt` |
| `bash tools/e2e.sh` | 0 | `48 passed, 0 failed, 0 skipped (48 assertions)` | 11.49s | `bash_tools_e2e_sh.txt` |
| `moon run examples/autofix_demo` | 0 | `applied: let y = y + 1` / `refused: fixes 0 and 1 overlap` | 0.25s | `moon_run_examples_autofix_demo.txt` |
| `moon build --target native` | 255 | `Windows native backend requires MSVC Build Tools...` | 0.21s | `moon_build_--target_native.txt` |

- 申报书写的 65 passed / 烟测 41 passed 对应 0.5.3 快照 `b97c74b`；多出的 1 条白盒测试是
  `519c9df` 新增的 stale 分支用例，烟测从 41 增到 48 是同一提交补充的 dry-run 快照断言。
  也就是说这些数字对应**不同提交**，不是同一版本上的矛盾；当前三目标 66/66、e2e 48 断言
  的实测日志见上表与本节后续复跑记录。
- 本机没有 MSVC，`native` 只在 CI 与第 10 节的 Linux 云主机上跑；上面最后一行是如实记录
  的失败输出，不是“已验证”。
- 2026-12-20 的最终复跑（内容 HEAD `620579a`）与上表一致：`moon check --deny-warn`
  exit 0；`moon test --target wasm-gc --deny-warn` 与 `--target js` 各 66 passed /
  0 failed；`bash tools/e2e.sh` 48 passed / 48 assertions，exit 0；`moon run
  examples/autofix_demo` exit 0；`moon test --target native --deny-warn` 在本机 exit
  -1，报缺 MSVC。原始记录 `docs/evidence/final-verification.txt`。
- 2026-12-22 在**全新目录**重新克隆 `6723b13`（`git clone` exit 0，4.9s，HEAD 一致）后
  重跑，结果与上表相同：check 1.6s exit 0；default/wasm-gc/js 各 1.6/1.6/2.1s，66/66/0；
  e2e 13.8s，48/48；demo 0.4s exit 0；native 0.3s exit -1（缺 MSVC）。完整命令、耗时、
  退出码与输出见 `docs/evidence/clean-clone-6723b13.log`。注意：该环境运行 `moon run` /
  `moon test` 会改写 3 个被跟踪的 `pkg.generated.mbti`（工具链生成文件差异，不是场景造成），
  日志末尾已如实记录。
- 2026-12-22 20:20 起在**另一个全新目录**克隆当前 HEAD `99972fb`（73 条，clone exit 0，
  131.1s，克隆后 `git status` 为空），`moon update` exit 0（9.2s）后重跑：check 0.3s
  exit 0；default/wasm-gc/js 各 1.8/1.7/1.7s，均 `Total tests: 66, passed: 66, failed: 0.`；
  e2e 13.0s，`48 passed, 0 failed, 0 skipped (48 assertions)`；demo 0.4s exit 0；native
  0.2s exit -1，报 `Windows native backend requires MSVC Build Tools with C++ tools and
  Windows SDK`（本机缺 MSVC，不是代码失败；native 由 CI 的 Ubuntu 作业覆盖）。完整命令、
  耗时、退出码与输出见 `docs/evidence/clean-clone-99972fb.log`。
- 本轮改动完成后再在主仓库复跑一次（2026-12-22 17:52，HEAD `6723b13` + 未提交的文档改动）：
  check 0.6s exit 0；wasm-gc 0.5s、js 0.6s 各 66/66；e2e 13.7s 48/48；demo 0.3s exit 0。
  原始记录 `docs/evidence/final-verification-2026-12-22.txt`。
- 2026-12-23 12:26 在**全新目录**克隆证据基线 `4d67257`（clone 21.7s，`git status` 为空，
  `moon update` 6.8s）后重跑：check 1.9s exit 0；default/wasm-gc/js 各 2.0/1.8/1.9s，
  均 `66 passed / 0 failed`；e2e 16.2s，`48 passed, 0 failed, 0 skipped (48 assertions)`；
  demo 0.6s exit 0；native 0.3s exit -1，报 `Windows native backend requires MSVC`（本机缺
  MSVC，由 CI Ubuntu 作业覆盖）。运行后工作区只多出 3 个 `pkg.generated.mbti` 生成文件差异，
  `git status` 已记录。完整命令、耗时、退出码与输出见
  `docs/evidence/final-verification-2026-12-23.txt`。

## 6. 三个场景（`bb255ff` 重跑，2026-12-23 在 `4d67257` 干净克隆复现）

每个场景的完整日志（含输入、命令、退出码、输出）：

| 场景 | 首次记录（`971dd53c`） | `bb255ff` 重跑（2026-12-20） | `6723b13` 干净克隆（2026-12-22） | `99972fb` 干净克隆（2026-12-22） | `4d67257` 干净克隆（2026-12-23） |
| --- | --- | --- | --- | --- | --- |
| 1 linter 自动修复 | `docs/evidence/scenario-1-linter.txt` | 同左（再次实跑，输出一致） | `clean-clone-6723b13.log` 场景 1 | `clean-clone-99972fb.log` 场景 1 | `final-verification-2026-12-23.txt` 场景 1 |
| 2 CI 修复机器人（dry-run / `--write` / unchanged / stale） | `docs/evidence/scenario-2-ci-bot.txt` | `scenario-2-ci-bot-head.txt` | `clean-clone-6723b13.log` 场景 2 | `clean-clone-99972fb.log` 场景 2 | `final-verification-2026-12-23.txt` 场景 2 |
| 3 批量迁移 + 失败回滚 | `docs/evidence/scenario-3-migration.txt` | `scenario-3-migration-head.txt` | `clean-clone-6723b13.log` 场景 3 | `clean-clone-99972fb.log` 场景 3 | `final-verification-2026-12-23.txt` 场景 3 |

`971dd53c..4d67257` 之间 `crates/`、`cmd/`、`examples/` 没有代码改动（只改
README/docs/tools/CHANGELOG），所以各次日志的判定输出相同；`6723b13`、`99972fb` 与
`4d67257` 的三个场景都在全新克隆里从 `git checkout -- examples` 起跑，场景 2 的 `--write`、
`unchanged`、stale 与场景 3 的回滚都在日志内。`4d67257` 这轮另按 README 的 rollback 步骤
先创建 `q.mbt.errata-backup` 目录阻塞备份写入，得到
`0 applied, 0 refused, 1 failed (rolled back 1 file(s))`；随后删除该目录并
`git checkout -- examples`，日志末尾的 `git status` 只剩 3 个 `pkg.generated.mbti`。
`99972fb` 这次场景 3 的回滚另用 git 对象哈希核对：
回滚后 `p.mbt` 的 `git hash-object` 与 `HEAD:examples/vignette/rollback/p.mbt` 同为
`9b09bdde6793038018b5f0df8020c860307861ab`，`q.mbt` 同为
`767be2bede9da4f47ae2a69c6af068b43c982ea4`（失败文件未被改动）。各次运行的共同结果：
`1 applied` / `unchanged` / `refused ... changed since this fix set was produced` /
`2 applied` / `0 applied, 0 refused, 1 failed (rolled back 1 file(s))`，退出码均为 0。

关键输出：

```
$ moon run cmd/errata -- fix examples/vignette/linter/fixes.tsv
--- examples/vignette/linter/src.mbt
@@ -1,1 +1,1 @@
-let total = old + 1
+let total = new + 1

1 applied, 0 refused, 0 failed
[exit 0]
```

```
$ moon run cmd/errata -- fix examples/vignette/mig/fixes.tsv --write
fixed examples/vignette/mig/a.mbt
fixed examples/vignette/mig/b.mbt
2 applied, 0 refused, 0 failed
[exit 0]
```

```
$ moon run cmd/errata -- fix examples/vignette/rollback/fixes.tsv --write
fixed examples/vignette/rollback/p.mbt
cannot write examples/vignette/rollback/q.mbt
0 applied, 0 refused, 1 failed (rolled back 1 file(s))
[exit 0]
```

### 复跑时发现并修掉的缺陷：CRLF 会挪动字节偏移

- 第一次复跑场景 3 得到 `+let c =newd + 2`（应为 `let c = new + 2`）。原因：
  `core.autocrlf=true` 检出把 `examples/vignette/mig/b.mbt` 的 LF 转成 CRLF，文件从 32
  字节变成 34 字节，清单里的“第 24 字节起 3 字节”落到空格上。
- 修法：新增 `.gitattributes`，`examples/** -text`，git 不再转换这些文件的换行；重新检出
  后 `b.mbt` 为 32 字节 LF，三个场景按 README 原样复跑全部符合预期。
- 影响面：只影响用字节偏移的示例夹具在 Windows 默认配置下的重放，不影响库的安全检查；
  README 的 Requirements 已写明。复跑前 `git checkout -- examples` 是必要步骤。

## 7. 来源披露与许可

| 上游 | 名称 / 链接 | 许可证 | 参考范围 |
| --- | --- | --- | --- |
| error-report | `marianoguerra/error-report`，https://github.com/marianoguerra/shrubbery-mb | Apache-2.0 | 依赖使用：`Report`/`Label`/`Span`/`Source`/`Sources`/`Fix` 与全部渲染（rich/short/json），含显示宽度、制表符展开、CJK 对齐 |
| rustfix | `rustfix`（rust-lang/cargo 的一部分），https://github.com/rust-lang/cargo | MIT OR Apache-2.0 | 语义参考：应用建议必须不重叠、不过期、不半写；**未复制代码** |
| moonbitlang/x | `moonbitlang/x`，mooncakes 包 | Apache-2.0（`moon.mod` 字段与 `licenserc.toml`） | 依赖使用：`x/fs` 读写文件（CLI） |

- 四项（名称、链接、许可证、参考范围）在 `docs/PORTING.md` 与 `docs/DEPENDENCIES.md`
  中逐项齐全；README 的 Documentation 一节直接链接这两份文档，并写明“未复制代码、仅语义
  参考”。
- `moon.mod` 的两条依赖是 `marianoguerra/error-report@0.1.2` 与 `moonbitlang/x@0.5.7`，
  与 `docs/DEPENDENCIES.md` 的版本号一致；两包均未 vendor。
- `.mooncakes/` 在 `.gitignore` 中，`git ls-files` 没有该目录；仓库内只保留
  `docs/evidence/mooncakes-*.json` 这类抓取记录。
- 兼容性：本项目 `LICENSE` 为 MIT；Apache-2.0 与 MIT 兼容，`MIT OR Apache-2.0` 可选 MIT
  一侧；未复制上游代码，因此不需要额外 `NOTICE`。第三方许可清单在
  `docs/DEPENDENCIES.md`。

## 8. 演示材料

- 文件：`docs/demo.gif`（526333 字节，47 帧——帧数来自生成日志 `docs/evidence/demo.txt`；
  独立按 F9 控制块解析为 48，一帧之差未深究，帧数以生成器日志为准，SHA-256
  `EF9794CF479C7EFDE20E3F339E6CFEF00C00E464AF368E81A9FA58D37BA97045`）。
- 重录时间：2026-12-20 20:20:54 +0800；录制针对代码树 `971dd53c`，gif 与命令稿随
  `d575a44`（`971dd53c` 的下一条提交，20:27:32）入库；`git diff d575a44 HEAD --
  tools/demo docs/demo.gif` 为空，说明录制后演示脚本与 gif 没再变。
- 命令：`python tools/make_demo.py`，输入 `tools/demo/commands.txt` 与
  `tools/demo/outputs.txt`；三帧为 `fix examples/fixes.tsv`（预览）、同一清单 `--write`、
  `moon test --deny-warn`。当前树实测三帧输出与 `outputs.txt` 一致（`1 applied`、
  `fixed`、`66 passed`），见 `docs/evidence/demo.txt`。
- 生成前逐条重跑并比对输出：`docs/evidence/demo.txt`（含退出码）。旧版 `519c9df` 的录像
  已被本次替换，仓库内不再保留旧录像。

## 9. 报名与群记录（待补，未提供）

- 目录：`docs/submission/`，说明见 `docs/submission/README.md`。**该目录当前只有说明文件，
  没有任何截图**；2026-12-25 再次检查 `docs/submission/` 与工作区 png/jpg/pdf，仍为空。
  本轮截图由参赛者本人后续补齐，未取得前本节保持“待补”，不伪造回执。
- 需要的文件（由参赛者本人补齐，放入 `docs/submission/`；登记位置为本节表格与第 12 节第 1 行）：
  - `feishu-submission-receipt.png`：飞书问卷提交成功页，含提交日期时间与项目名；
  - `wechat-group-join.png`：赛事群成员列表，带时间戳，能看到本人群昵称等于 GitHub ID
    `cp15695540483` 与群名；
  - `submission-record.md`：拍摄/导出日期、文件名与一句话说明。
- 个人信息风险：截图可能含姓名、手机号、微信号。公开仓库入库前必须打码；无法公开的，
  只在本节写文件名与日期并注明“仅线下提供”，不上传原图。
- 留痕：该缺口已开 issue https://github.com/cp15695540483/errata/issues/2
  （2026-12-20T14:21:04Z）。补齐前本节保持“待补”，申报书与 README 都不写“已提供”。

## 10. 干净环境复现（Linux 云主机）

- 环境：Ubuntu 22.04.5 LTS，内核 6.6.95，gcc 11.4.0，`moon 0.1.20261207`；`git clone
  --depth 1` 得到 `971dd53c`。
- 过程与结果：`docs/evidence/vm-run.log`。`moon check --deny-warn` exit 0；三目标
  `moon test --deny-warn` 各 66/66/0；`bash tools/e2e.sh` 48/48；`moon run
  examples/autofix_demo` exit 0。失败的第一次尝试也记在日志头部：全新工具链的 registry 是
  空的，必须先 `moon update`，否则 `moon check` 报
  `module was not found in the registry`。
- README 的 Requirements 已写明：`native` 需要 gcc / MSVC，Windows 上跑 `tools/e2e.sh`
  需要 Git Bash，以及首次安装后先 `moon update`。
- 2026-12-22 另做一次 **Windows 全新目录克隆** `6723b13`：clone 4.9s，`moon update` 12.2s，
  其余结果与 Linux 云主机一致（66/66、48/48、demo 0；native 因本机无 MSVC 失败）。
  完整日志 `docs/evidence/clean-clone-6723b13.log`。同日再克隆当前 HEAD `99972fb`：
  clone 131.1s，`moon update` 9.2s，check 0.3s，三目标 66/66，e2e 13.0s 48/48，demo 0.4s，
  native 0.2s exit -1（缺 MSVC）；日志 `docs/evidence/clean-clone-99972fb.log`。两次复现都
  记录首次依赖解析问题：全新 registry/缓存必须 `moon update`（或等价解析）后再 check。
- 2026-12-23 第三次 Windows 全新目录克隆 `4d67257`：clone 21.7s，`moon update` 6.8s，
  check 1.9s，三目标 66/66，e2e 16.2s 48/48，demo 0.6s，native 0.3s exit -1（缺 MSVC）；
  日志 `docs/evidence/final-verification-2026-12-23.txt`。

## 11. 开发过程记录

- `docs/DEVLOG.md`：按日期记录每次提交、当时的决策与验证命令；0.5.3/0.5.4/0.5.5 三个 tag
  的补打与发布时间证明也写在其中。该文件头部仍写“67 条，截至 `971dd53c`”，是当时的快照；
  当前 81 条见第 1 节与 `commit-count.txt`。按是否触及 `crates/`/`cmd/` 统计：81 条中 34 条
  触及代码、47 条只改文档/证据；最后一次代码提交是 `519c9df`（2026-12-18），其后 19 条
  全部是文档/证据/演示，原始统计见 `docs/evidence/commit-distribution.txt`。建议在 DEVLOG
  补一段这组数字的“代码冻结”说明，本轮未改 DEVLOG。
- 提交集中在 2026-11-15 至 2026-12-22 的 18 个日期；Issues 2 条（#1 关闭、#2 开启）、
  PR 3 条（#3、#4、#5 均已 rebase 合并）。本轮起把缺口写成 issue（如 #2），修复走 PR，
  不拆空提交、不补写历史。链接清单见第 4 节。
- 本文件首次随提交 `d575a44fc9a963ff73ff9c2b6c5d7d41067930c8` 入库；该提交的 CI：
  https://github.com/cp15695540483/errata/actions/runs/50624964892，结论 success
  （check (native)/(js)/(wasm-gc)、e2e 四个作业均 success），原始 JSON 为
  `docs/evidence/ci-d575a44.json`。

## 12. 本轮整改 0–9 状态

| 编号 | 事项 | 状态与位置 |
| --- | --- | --- |
| 0 | 提交作者元数据 | 已核对：当前 main 全部提交作者/提交者均为 `cp15695540483@users.noreply.github.com`（`git log --pretty=%ae` 去重后仅一个邮箱）；旧 `5521646`/`4d67257` 已被 amend 移出历史，无需 force-push |
| 1 | 报名回执与群记录 | **待补：缺飞书问卷提交成功回执、缺赛事群成员截图（昵称=GitHub ID、带时间戳）；需参赛者本人提供打码图**。目录与命名见 `docs/submission/README.md`，issue #2，第 9 节 |
| 2 | 匿名浏览器核验 | 已提供：13 张页面截图 + 访问时间，`docs/evidence/browser-check.md`、`browser/`（第 4 节）；证据基线 `4d67257` 的 run 51092667117、当前 HEAD `f951a00` 的 run 51774647620 页面截图待补，两 run 以 `gh run view` 原始 JSON 记录 |
| 3 | HEAD 的 CI | 已提供：当前 HEAD `f951a00` 的 run `51774647620` 四作业 success，JSON `docs/evidence/ci-51774647620.json`；前一提交 `cfd167f` 的 `51774065247`、`fe44d54` 的 `51773450809`、`c208d73` 的 `51732096943`、amend 前提交 `2786882` 的 `51731120520` 同样四作业 success；证据基线 `4d67257` 的 `51092667117`、内容基线 `99972fb` 的 `51020433632` 等历史 run 见第 4 节；PR #3 标题 `(#2)` 是 `Refs #2` 的 issue 引用，不是 PR 编号，已说明 |
| 4 | 官网逐栏核对 | 已填：17 栏对照表 + 4 条口径差异，`docs/evidence/official-site-check.md`（第 14 节）；Token 条款、额度使用方法、组织单位/联合高校/合作社区名称 2026-12-25 已补录到该文件末尾 |
| 5 | 版本差异对照 | 已提供：第 1 节表覆盖 0.5.3/`b97c74b`/55 条/65/41/`48043615952` → 0.5.5/`f951a00`/81 条/66/48/`51092667117`→`51774647620`，并写明 `b97c74b`→`f951a00` 的增量除 `519c9df` 外只差文档/证据、`crates` 与 `cmd` 相同；三个 tag 均标注为事后补打 |
| 6 | 0.5.5 包与仓库 | 已提供：6 个差异文件逐项说明（含 `CHANGELOG.md`；旧记录在 `bb255ff` 树 88 文件时生成，当时 CHANGELOG 相同、只有 5 个差异）、`crates`+`cmd` 23 文件差异 0、9 个 vignette 夹具未随包发布、0.5.6 明确不发布（第 3 节） |
| 7 | 全新干净目录复现 | 已提供：`6723b13`、`99972fb`、`4d67257` 三次 clone + check/test/e2e/demo/三场景，含耗时与退出码，`clean-clone-6723b13.log`、`clean-clone-99972fb.log`、`final-verification-2026-12-23.txt`（第 5、6、10 节） |
| 8 | README 四要素与 demo | README 目标/安装/使用/示例齐全；demo.gif 录制于代码树 `971dd53c`、随 `d575a44` 入库，之后未变（第 8 节） |
| 9 | 合规项 | 已确认：MIT LICENSE、error-report 0.1.2 Apache-2.0、moonbitlang/x 0.5.7 Apache-2.0、rustfix MIT OR Apache-2.0 仅语义参考、`.mooncakes/` 已忽略（第 7 节） |

### 剩余待补清单（与上表编号对应）

| 编号 | 待补项 | 需要谁提供什么 |
| --- | --- | --- |
| 1 | 报名回执、赛事群截图 | 参赛者本人：飞书问卷提交成功页（含时间戳）+ 群成员列表（群昵称=GitHub ID），打码姓名/手机号 |
| 3 | 本文件本次更新提交的 CI | 推送后由 Actions 生成；运行列表 `actions?query=branch%3Amain`，完成后回填新 SHA、run 号与四作业结论 |
| 7 | native 目标本机结果 | 本机缺 MSVC；已由 CI `check (native)` 与 Linux 云主机覆盖，不再要求本机通过 |

## 13. 状态总表

| 证据 | 状态与位置 |
| --- | --- |
| 版本口径（moon.mod / CHANGELOG / README 均 0.5.5） | 已提供：第 1 节 |
| 三版 tag 与提交 | 已提供：第 1 节（三个均为事后补打） |
| mooncakes 三版页面 / 时间 / checksum | 已提供：第 3 节，页面可直接点开 |
| 包内容与提交逐文件一致 | 已提供：`docs/evidence/package-0.5.x.txt` |
| CI run 与四作业 | 已提供：第 4 节（当前 HEAD `51774647620`；前一提交 `51774065247`、`51773450809`、`51732096943`、中间提交 `51731120520`；历史基线 `51092667117`/`51020433632`/`50637254941`/`51058288253`） |
| 本地测试 / e2e / 示例 | 已提供：第 5 节，原始日志在 `docs/evidence/` |
| 三个场景 | 已提供：第 6 节（`6723b13`、`99972fb`、`4d67257` 三次干净克隆复现） |
| 来源披露四项与许可 | 已提供：第 7 节 |
| 演示 | 已提供：第 8 节（代码树 `971dd53c`，gif/稿随 `d575a44` 入库，之后未变） |
| 干净环境 | 已提供：第 10 节（Linux 云主机 + Windows 全新目录） |
| 匿名页面访问 | 已提供：`docs/evidence/browser-check.md` + 13 张截图；当前 HEAD run 截图待补 |
| 0.5.5 包与 HEAD 的 `crates/`+`cmd/` | 已提供：第 3 节（23 文件 differences: 0） |
| 0.5.5 后新增的 9 个夹具 | 已登记：第 3 节，未随包发布 |
| 官网必读核对 | 已提供 17 栏对照：第 14 节；Token 条款、额度使用方法、组织单位/高校/社区名称已补录到 `official-site-check.md` |
| 报名表回执、群加入记录 | 待补：第 9 节，issue #2 |
| Windows 本机 native 构建 | 待补：本机缺 MSVC；native 由 CI 与 Linux 云主机覆盖（第 4、10 节） |
| 0.5.6 | 不发布：第 3 节已写明 |

## 14. 官网必读信息核对（逐栏填表，部分条目待补）

- 页面：https://moonbitlang.github.io/Hackathon2026/，2026-12-22 17:11 +0800 用匿名浏览器
  读取渲染后正文，截图 `docs/evidence/browser/official-site.png`。
- 逐栏结果：17 行对照表（覆盖赛季/资格/报名/群/流程/审核/开发/验收/必读/奖励/年历/
  申报/方向/组织/MVP/Token）已写入 `docs/evidence/official-site-check.md`，每行都引用页面原文
  要点与章程行号。
- **口径差异**（以章程原文为准）：
  - 群昵称：官网要求必须入群并把昵称改为 GitHub ID，章程第 113 行只要求加入通知群；
  - 完成支持：章程 5.1 第 231、264 行写 350 元，章程“六、激励机制”第 266–268 行注明
    “26 年 12 月起”调整为 300 元 Token + 500 元；官网写 500 元、总价值 800 元。这是章程
    自身前后文版本差，官网与“六”一致；
  - 季度/半年度/年度奖金、MVP、赛事年历只见官网，章程未列，登记备查；
  - MoonBit365 注册：官网要求，章程未写，按官网执行。
- 状态：逐栏已填表（本 agent 读取渲染后正文 + 逐条对照），**未经第三方复核**；2026-12-25
  再次读取官网正文，Token 条款、额度使用方法与组织单位/联合高校/合作社区名称已补录到
  `docs/evidence/official-site-check.md` 末尾，逐条引自当次页面正文；申报材料不引用具体
  奖励金额。2026-12-25 本次重读未另存截图，旧截图 `browser/official-site.png` 为
  2026-12-22 会话留存。


## 15. 2026-12-30 增量整改记录（P4 / P1 / P2 / P3）

本节只追加本轮（2026-12-30，+0800）的事实；上面的历史章节与 `docs/evidence/` 里的旧日志
不改写、不删除。当前 HEAD 为 `43c0dab`，`git rev-list --count HEAD` = 85（本文件这次提交
之后再加 1 条，其 run 以 Actions 列表为准，本节不预先声明）。

### 15.1 GitHub 仓库 description（P4）

- 命令：`gh repo edit cp15695540483/errata --description "Apply machine-applicable fixes safely
  in MoonBit: refuse overlap, snapshot guard, transactional writes, diff before writing"`。
  执行前 `gh api repos/cp15695540483/errata` 显示 `permissions.admin=true`，账号为
  `cp15695540483`（`gh auth switch --user cp15695540483` 之后；此前活动账号是 `LL728`，
  `git push` 一度被凭据助手里缓存的 `Xcsa-ee` 拒绝，切回后 `gh auth git-credential` 返回
  `cp15695540483`，推送恢复）。
- 回读：`gh repo view cp15695540483/errata --json description --jq .description` 返回与上面
  逐字相同的字符串；GitHub 首页原描述（“Readable source diagnostics for MoonBit: …”）
  已替换。
- **与 `moon.mod` 不一致，属遗留问题**：`moon.mod` 的 description 仍是
  “Apply machine-applicable fixes safely: refuse overlap, keep order independent, diff before
  writing. Rendering is delegated to marianoguerra/error-report.”。差异有三处：GitHub 版多
  “in MoonBit”、把“keep order independent”换成“snapshot guard, transactional writes”、
  少了 error-report 那句。本轮没有改 `moon.mod`（改包元数据需要重新发布才在 mooncakes 生效，
  而发布授权不在手，见 15.4），因此两处文案暂时不一致；两种收口方式见 15.5。
- 本节不产生提交：仓库首页描述不在 git 里。

### 15.2 README 的首次 `moon update` 说明（P4）

- 改动：`README.md` 的 Requirements 增加一条：全新环境首次 `moon check` 可能停在
  `module was not found in the registry`，先跑一次 `moon update`；并指向本文第 10 节。
- 提交 `6804c63`（`docs:` 单条，1 文件 +1 行）。推送后 CI run `52662948502`：
  `status=completed`、`conclusion=success`，四作业 `check (js)`、`check (wasm-gc)`、
  `check (native)`、`e2e` 均 `completed/success`；原始 JSON `docs/evidence/ci-52662948502.json`。
- 复现情况：本轮在全新克隆里先跑 `moon check` 得到 exit 0，因为本机 registry 缓存里已有
  `moonbitlang/x@0.5.7` 与 `marianoguerra/error-report@0.1.2`（日志显示 `Using cached ...`）。
  第 10 节记录的失败来自当时**空 registry 的全新工具链**（Linux 云主机）；两者不矛盾，
  本机这次只是没有复现该失败，日志 `docs/evidence/clean-clone-43c0dab.log` 头部写明了这一点。

### 15.3 Fixpoint 循环（P1，选项②）

- 新增 `crates/fix/fixpoint.mbt`：`apply_fixpoint(text, producer, max_rounds)`，反复用当前
  文本调用调用方给出的 producer，直到它不再返回 fix。三种终止：
  - `Converged(text, rounds)`：producer 返回空集，或返回的集合应用后一个字节都没变（再问
    只会重复，视为不动点）；`rounds` 是改变过文本的轮数。
  - `Refused(text, reason, rounds)`：某轮未通过 range / boundary / overlap 检查，返回该轮
    输入文本（未被改动）与理由。
  - `LimitReached(text, rounds)`：轮数用尽而 producer 仍有 fix，返回最后一版文本；调用方
    自行决定保留、加大上限或判定 producer 不收敛。
  - `max_rounds` 必填；为 0 时仍问一次 producer，用于区分“无事可做”和“有 fix 但被上限拦住”，
    因此不收敛的 producer 不会挂住批处理。
- CLI 未接线，`cmd/errata/main.mbt` 未改；README 功能表该行改为 implemented 并写明
  “library-only, the CLI is still one pass”。`Per-outcome exit codes` 仍是 not implemented，
  本轮没有做选项①。
- 测试 `crates/fix/fixpoint_wbtest.mbt` 7 条：两轮收敛、上限截断、零上限、字节不变的空操作集、
  首轮拒绝、次轮拒绝（保留被拒那轮的文本）。
- 本机实测（2026-12-30，Windows，`moon 0.1.20261218`）：`moon check --deny-warn` exit 0；
  `moon test --deny-warn` default / wasm-gc / js 各 `Total tests: 73, passed: 73, failed: 0.`；
  `bash tools/e2e.sh` `48 passed, 0 failed, 0 skipped (48 assertions)`；`moon run
  examples/autofix_demo` 输出 `applied: let y = y + 1` 与 `refused: fixes 0 and 1 overlap`，
  exit 0。
- 文档同步：`README.md`（功能表 + 库用法一段）、`CHANGELOG.md`（Unreleased `### Added`，
  测试数 66 -> 73）、`docs/TEST-MATRIX.md`（`apply_fixpoint` 7 处引用，总数 73）、
  `docs/DEVLOG.md`（2026-12-30 一节）。申报书未改。
- 提交 `43c0dab`（`feat:` 一条，7 文件）。`crates/fix/pkg.generated.mbti` 由当前工具链重新
  生成，除新增 `apply_fixpoint` / `FixpointOutcome` 外，文件头注释同时被工具链改写为
  “Generated file, DON'T EDIT IT”；另外 3 个包的同类头注释改动已回退，未混入本提交。
- 推送后 CI run `52663842852`：`status=completed`、`conclusion=success`，四作业
  `check (wasm-gc)`、`check (native)`、`check (js)`、`e2e` 均 `completed/success`；原始 JSON
  `docs/evidence/ci-52663842852.json`。

### 15.4 包发布（P3，未执行）

- `moon whoami` 返回 `Logged in as qqq66668`；`~/.moon/credentials.json` 只有该账号的 token。
  `cp15695540483` 的 mooncakes 发布授权未取得，故**不发布**。
- 即使有授权，本轮也不宜按“0.5.6 只同步 README/CHANGELOG/demo/9 个 vignette 夹具”的说法
  发布：第 15.3 节改了 `crates/fix`（新增公共 API），`crates/` 与 `cmd/` 已不再是“无源码差异”，
  把它写成 0.5.6 补丁版会与语义化版本和事实都不符；要发也应是带 `feat` 条目的新版本。
- 因此 `moon.mod` 保持 `version = "0.5.5"`，本文第 3 节“0.5.6 不发布”的表述保持有效，
  README Install 仍是 `@0.5.5`；没有 `--dry-run`、`publish`、`moon add` 实拉记录，不写“已发布”。

### 15.5 报名回执与群截图（P3，仍待补）

- `docs/submission/` 只有 `README.md`（1503 字节），没有任何 png/jpg/pdf；本轮未取得参赛者
  本人提供的打码图。第 9 节与第 12 节第 1 行的“待补”保持不变，issue #2 仍 OPEN；不伪造回执。

### 15.6 全新目录复现（第 7 项）

- `git clone https://github.com/cp15695540483/errata.git` 到 `E:\errata-verify-2026-12-30\repo`：
  exit 0，2.9s，HEAD `43c0dab`，`git status` 为空。
- 按 README 顺序实跑（完整命令、输出、退出码见 `docs/evidence/clean-clone-43c0dab.log`）：
  `moon check --deny-warn`（更新前）exit 0（缓存命中，见 15.2）；`moon update` exit 0；
  `moon check --deny-warn` exit 0；`moon build --target wasm-gc` exit 0；
  `moon test --deny-warn`、`--target wasm-gc`、`--target js` 各 73/73 exit 0；
  `moon fmt --check` exit 0；`bash tools/e2e.sh` 48/48 exit 0；
  `moon run examples/autofix_demo` 两行输出 exit 0。
- 三个 vignette 场景同日志：场景 1 预览 `1 applied`、`--write` 打 `fixed`、再跑
  `refused ... changed since this fix set was produced`；场景 2 预览 diff、`--write` 打
  `fixed examples/demo.mbt`、再跑 `unchanged`，`snapshot` 打印哈希，带第五列的清单预览与
  `--write` 都是 `refused ...`；场景 3 预览/写入 `2 applied`，用目录占位的回滚得到
  `0 applied, 0 refused, 1 failed (rolled back 1 file(s))`。全部 exit 0，跑完
  `git checkout -- examples` 后 `git status` 为空（本机这次没有出现生成接口文件的残留差异）。

### 15.7 第 10 节一处表述的更正

第 10 节原句写“README 的 Requirements 已写明……以及首次安装后先 `moon update`”。当时
README 实际并未写这一句（本轮补上，见 15.2）。原句保留不改，以本节为准。

## 16. 2026-12-30 发布 0.6.0（更正 15.4 与第 3 节）

- 授权：mooncakes 账号已切换为 `cp15695540483`（`moon whoami` 返回该账号，`~/.moon/credentials.json` 的 `username` 同步），因此 15.4 记的“发布授权未取得、故不发布”只对当时成立，不再是当前状态。
- 版本口径：按 15.4 的判断用 `feat` 版本、不发 0.5.6 补丁版，`moon.mod` 由 0.5.5 升到 0.6.0，提交 `350a581`（3 文件 +5/−7：`moon.mod`、README 功能表与 Install、CHANGELOG 的 `## 0.6.0 - 2026-12-30`）。`467094d` 里写的“unreleased on main”措辞随发布删除。
- 提交前实跑：`moon check --deny-warn` 0；`moon test --deny-warn` default / wasm-gc / js 各 73/73；`moon fmt --check` 0；`bash tools/e2e.sh` 48 passed / 0 failed / 0 skipped。工具链改写的三个 `pkg.generated.mbti` 已还原到 HEAD 字节，提交只含上述 3 个文件。
- CI：`350a581` 的 run `52768365455` 四作业（check js/native/wasm-gc、e2e）均 success，之后才发布。
- 发布：`moon publish --dry-run` exit 0（打包 zip 解包后再 `moon check` 通过，`Server status: 202 Accepted`）；`moon publish` exit 0（`Server status: 200 OK`）。原始输出与退出码见 `docs/evidence/release-0.6.0.log`。
- mooncakes 现状（API 原始响应存 `docs/evidence/mooncakes-module-0.6.0.json`）：`latest_version` 0.6.0，共 15 个版本，`build_status=success`，`created_at` 2026-12-30T22:19:56+08:00（14:19:56Z），checksum `59e256b67112fa435da17953f0c243d376cfa1b52c25a928baa19bfec82e6029`。
- 实拉验证：`%TEMP%\errata-consumer-0601\consumer` 中 `moon add cp15695540483/errata@0.6.0`，`moon check --deny-warn` exit 0，`.mooncakes` 内 `crates/fix/pkg.generated.mbti` 含 `pub fn apply_fixpoint(...)`，即该 API 真在 0.6.0 包里、不只存在于 main。`moon new` 报的符号链接警告是本机 Windows 账号无 Developer Mode 所致，与包无关。
- 第 3 节标题的“0.5.3 / 0.5.4 / 0.5.5”与其中“0.5.6 不发布”按原文保留：0.5.6 确实没发，本次发的是 0.6.0；口径以本节为准。
- 本节只记录这次发布，不补写任何历史提交或截图。

## 17. 2026-12-31 验收前收口（0.6.0 口径、CI fmt、tag）

- 申报书数字口径：申报书写的是 55 条有效提交 / 65 测试 / 41 烟测 / CI run
  `48043615952` / `@0.5.3`，这组数字对应 v0.5.3 基线（第 1、5 节已有
  0.5.3→0.5.5 的对照）；申报书未修改。当前 main 为 0.6.0：91 条提交（本节
  所在提交之后为 92）、73 条白盒测试、48 条 e2e 断言、CI run `52952225067`。
  第 3 节里 0.5.5 之前的 66/67 条是历史快照，口径以第 16 节与本节为准。
- README：Requirements 里 2026-12-20/2026-12-22 的计数标明为 0.6.0 之前的
  基线；新增 2026-12-31 在 `e4497ce`（与发布提交 `350a581` 的 `crates/`、
  `cmd/`、`examples/` 相同）重测的一条：default/wasm-gc/js 各 73/73、
  `moon fmt --check` exit 0、`bash tools/e2e.sh` 48/48、demo exit 0，
  日志 `docs/evidence/clean-clone-e4497ce.log`。
- CI：`.github/workflows/ci.yml` 的 check 作业在 `moon check` 前增加
  `moon fmt --check`；提交 `5de5d21` 的 run `52952225067` 四作业
  `check (wasm-gc)`、`check (js)`、`check (native)`、`e2e` 均
  completed/success。该 run 日志里的工具链为 moon `0.1.20261218`、
  moonc `1.0.0-rc3+59b6157b9`、moonrun `0.1.20261218`，fmt 步骤已执行。
- tag：annotated tag `v0.6.0` 指向 0.6.0 发布提交 `350a581`，已推送到
  origin；未移动 v0.5.3–v0.5.5。mooncakes 0.6.0（2026-12-30T14:19:56+08:00
  发布，checksum `59e256b67112fa435da17953f0c243d376cfa1b52c25a928baa19bfec82e6029`，
  见 `docs/evidence/mooncakes-module-0.6.0.json`）与仓库版本号一致。
- 最终 HEAD 干净克隆复跑（`5de5d21`，2026-12-31）：`moon update`、
  `moon check --target wasm-gc --deny-warn`、`moon build --target wasm-gc`、
  `moon test --deny-warn`、`moon test --target wasm-gc --deny-warn`、
  `moon test --target js --deny-warn`、`moon fmt --check`、
  `bash tools/e2e.sh`、`moon run examples/autofix_demo` 全部 exit 0，三目标各
  73/73，e2e 48/48，运行后 `git status --short` 为空；日志
  `docs/evidence/clean-clone-5de5d21.log`。本机 native 仍缺 MSVC，由 CI 的
  `check (native)` 覆盖。
- 报名材料：`docs/submission/` 仍待参赛者本人补齐回执与群截图；该目录记录
  的是赛事报名环节材料，不是验收指南第 1–9 条验收项，按指南「审核通过的
  选手验收前不需要再提交任何表格」，不影响验收结论，不伪造任何回执。
- 本轮之后不再改 `crates/`、`cmd/`、`examples/` 与 `moon.mod`。