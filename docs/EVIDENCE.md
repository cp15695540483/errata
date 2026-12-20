# 交付说明与证据索引

## 0. 本文件的定位

- **申报书仍是验收基准**：《errata 申报书 .md》原文未改动，判断“是否达标”以它为准。
- 本文件只做两件事：记录 **0.5.3 → 0.5.5** 期间申报书快照与实际交付的差异；给出每条
  差异可点开的证据（文件路径、链接、SHA、退出码、实测输出）。
- 本文件不写“已验证 / 已通过”这类结论词。凡是没拿到实际输出的，一律写“待补”，
  并在第 12 节汇总。所有命令均在仓库根目录执行，本地时间 +0800，CI 为 UTC。

## 1. 版本与提交基线

申报书写的基线（2026-12-17 快照）：`HEAD da7e595`、61 条提交、随 `@0.5.3` 交付、
`0.5.4` 尚未发布。仓库当前状态与之逐项对照：

| 项目 | 申报书快照 | 当前仓库 | 证据 |
| --- | --- | --- | --- |
| 版本号 | “随 @0.5.3 交付” | `moon.mod` 为 0.5.5；mooncakes 最新 0.5.5 | `moon.mod:3`；第 3 节 |
| HEAD | `da7e595` | 内容 HEAD `620579a`（71 条，2026-12-20T14:22Z）；其后只有文档/证据提交 | `docs/evidence/git-log-iso.txt`；`620579a` 是 PR #3 合并后的主分支提交 |
| 提交总数 | 61 | **71**（`620579a`） | `docs/evidence/commit-count.txt`；`git rev-list --count 620579a` = 71 |
| tag | 无 v0.5.3 | `v0.5.3`→`b97c74b`、`v0.5.4`→`da7e595`、`v0.5.5`→`1283cc0` | 本节下文 |
| 白盒测试 | 65 passed | 66 passed（三目标） | 第 5 节 |
| 烟测 | 41 passed | 48 assertions | 第 5 节 |
| CI | run `50061169098`（`da7e595`） | 同 run 结论 success；最新完整运行为 `50636851915`（`620579a`，四作业 success） | 第 4 节 |

`da7e595` 实测就是 61 条（`git rev-list --count da7e595` = 61），申报书数字在快照时刻
准确；其后 `519c9df`、`7ccc486`、`1283cc0`、`d05f830`、`057c2ee`、`971dd53c`、
`d575a44`、`a3595c1`、`bb255ff`、`620579a` 各 +1，共 71 条。最后一条 `620579a` 是
PR #3 合并后的证据提交；只改 `docs/`、`examples/` 与 `CHANGELOG.md`，`crates/`、`cmd/`
未改。本文件自身的后续更新同样只改文档，不改代码，也不改上面的结论数字。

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

## 3. mooncakes 发布（0.5.3 / 0.5.4 / 0.5.5）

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

### 0.5.5 之后的六个提交不改源码（0.5.6 未发布）

0.5.5 包对应 `1283cc0`。其后的 `d05f830`、`057c2ee`、`971dd53c`、`d575a44`、`a3595c1`、
`bb255ff` 只改 README、`docs/`、`examples/`、`tools/` 与 `.gitattributes`，`crates/` 与
`cmd/` 未动。用同一个脚本把 0.5.5 包与当前代码 HEAD 再比一次：

- 命令：`python tools/compare_package.py --commit HEAD --package <0.5.5 包目录>`
- 输出：`docs/evidence/package-0.5.5-vs-HEAD.txt`
  - 共同文件 47：42 个逐字节相同，5 个不同，全部是 `README.md`、
    `docs/DEPENDENCIES.md`、`docs/demo.gif`、`tools/demo/commands.txt`、
    `tools/demo/outputs.txt`；
  - **`crates/` + `cmd/` 共 23 个文件，逐个 SHA-256 与 HEAD 相同，差异 0**；
  - `docs/EVIDENCE.md`、`docs/DEVLOG.md`、`docs/evidence/**`、`.gitattributes` 是包里
    没有的新增文件。
- 结论：已发布的 0.5.5 包中库与 CLI 源码等于当前 HEAD；落后的是包内 `README.md`。
- 0.5.6 **没有发布**。发布需要改 `moon.mod` 版本、跑发布流程并取得账号授权，本轮没有做，
  也不把“准备发布”写成“已发布”。0.5.5 的 README 与当前 HEAD 的差异属于文档差异，
  由本节记录，不改写已发布包。

## 4. CI

| run | commit | 时间（UTC） | 结论 | 四作业 |
| --- | --- | --- | --- | --- |
| https://github.com/cp15695540483/errata/actions/runs/50061169098 | `da7e595` | 2026-12-17T13:13:32Z | success | check (native)/(js)/(wasm-gc)、e2e 全部 success |
| https://github.com/cp15695540483/errata/actions/runs/50616796697 | `971dd53c` | 2026-12-20T11:03:28Z | success | 同上，全部 success |
| https://github.com/cp15695540483/errata/actions/runs/50624964892 | `d575a44` | 2026-12-20T12:26:31Z | success | 同上，全部 success（本证据提交） |
| https://github.com/cp15695540483/errata/actions/runs/50625130671 | `a3595c1` | 2026-12-20 | success | 同上，全部 success（CI 回填提交） |
| https://github.com/cp15695540483/errata/actions/runs/50636851915 | `620579a` | 2026-12-20T14:22:13Z | success | check (js)/(native)/(wasm-gc)、e2e 全部 success |

- 最新一次完整运行是 `50636851915`（`620579a`）：`gh run view --json
  status,conclusion,headSha,jobs` 返回 `completed/success`，四个作业
  `check (js)`、`check (native)`、`check (wasm-gc)`、`e2e` 均为 `completed/success`。
  该 run 的作业列表见 https://github.com/cp15695540483/errata/actions/runs/50636851915。
- 本文件在此之后还有一次只改文档的提交；它的 CI 由 Actions 在推送后生成，本文件不预先
  声明其结论，运行列表见 https://github.com/cp15695540483/errata/actions?query=branch%3Amain。
- 两个 run 的 `status`/`conclusion`/`headSha` 与四个作业的逐步结果存为
  `docs/evidence/ci-50061169098.json`、`docs/evidence/ci-50616796697.json`（`gh run view
  --json status,conclusion,headSha,jobs`）。
- 申报书引用的 `50061169098` 现在可访问，结论 success；`971dd53c` 的 run 是当前 HEAD 的
  最新完整运行。
- 本文件所在提交的 CI 运行：https://github.com/cp15695540483/errata/actions/runs/50624964892
  （`d575a44`，2026-12-20T12:26:31Z，结论 success，四个作业全部 success；原始 JSON 为
  `docs/evidence/ci-d575a44.json`）。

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

- 申报书写的 65 passed / 烟测 41 passed 对应 `da7e595` 快照；多出的 1 条白盒测试是
  `519c9df` 新增的 stale 分支用例，烟测从 41 增到 48 是同一提交补充的 dry-run 快照断言。
  也就是说这些数字对应**不同提交**，不是同一版本上的矛盾。
- 本机没有 MSVC，`native` 只在 CI 与第 10 节的 Linux 云主机上跑；上面最后一行是如实记录
  的失败输出，不是“已验证”。
- 2026-12-20 的最终复跑（内容 HEAD `620579a`）与上表一致：`moon check --deny-warn`
  exit 0；`moon test --target wasm-gc --deny-warn` 与 `--target js` 各 66 passed /
  0 failed；`bash tools/e2e.sh` 48 passed / 48 assertions，exit 0；`moon run
  examples/autofix_demo` exit 0；`moon test --target native --deny-warn` 在本机 exit
  -1，报缺 MSVC。原始记录 `docs/evidence/final-verification.txt`。

## 6. 三个场景（在 HEAD `bb255ff` 重跑，2026-12-20）

每个场景的完整日志（含输入、命令、退出码、输出）：

| 场景 | 首次记录（`971dd53c`） | 本次 HEAD 重跑（`bb255ff`） |
| --- | --- | --- |
| 1 linter 自动修复 | `docs/evidence/scenario-1-linter.txt` | 同左（本轮再次实跑，输出一致） |
| 2 CI 修复机器人（dry-run / `--write` / unchanged / stale） | `docs/evidence/scenario-2-ci-bot.txt` | `docs/evidence/scenario-2-ci-bot-head.txt` |
| 3 批量迁移 + 失败回滚 | `docs/evidence/scenario-3-migration.txt` | `docs/evidence/scenario-3-migration-head.txt` |

场景 2、3 的本次重跑把仓库工作树复制到仓库外的临时目录执行，fixtures 从仓库按字节
复制（`demo.mbt` 14 字节 LF、`mig/b.mbt` 32 字节 LF），没有用 `git checkout --` 覆盖
工作区；日志首行写明 HEAD `bb255ff` 与日期。三次运行的共同结果：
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

- 四项（名称、链接、许可证、参考范围）在 `docs/PORTING.md` 与 `docs/DEPENDENCIES.md`
  中逐项齐全；README 的 Documentation 一节直接链接这两份文档，并写明“未复制代码、仅语义
  参考”。
- 兼容性：本项目 `LICENSE` 为 MIT；Apache-2.0 与 MIT 兼容，`MIT OR Apache-2.0` 可选 MIT
  一侧；未复制上游代码，因此不需要额外 `NOTICE`。第三方许可清单在
  `docs/DEPENDENCIES.md`。

## 8. 演示材料

- 文件：`docs/demo.gif`（526333 字节，47 帧）。
- 重录时间：2026-12-20 20:20:54 +0800；代码树为 `971dd53c`。
- 命令：`python tools/make_demo.py`，输入 `tools/demo/commands.txt` 与
  `tools/demo/outputs.txt`；三帧为 `fix examples/fixes.tsv`（预览）、同一清单 `--write`、
  `moon test --deny-warn`。
- 生成前逐条重跑并比对输出：`docs/evidence/demo.txt`（含退出码）。旧版 `519c9df` 的录像
  已被本次替换，仓库内不再保留旧录像。

## 9. 报名与群记录（待补，未提供）

- 目录：`docs/submission/`，说明见 `docs/submission/README.md`。**该目录当前只有说明文件，
  没有任何截图**；本机与仓库里都找不到带时间戳的报名回执或群成员截图。
- 需要的文件（由参赛者本人补齐）：
  - `feishu-submission-receipt.png`：飞书问卷提交成功页，含提交时间与项目名；
  - `wechat-group-join.png`：赛事群成员列表，能看到本人昵称与群名（群昵称应为 GitHub ID）；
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

## 11. 开发过程记录

- `docs/DEVLOG.md`：按日期记录每次提交、当时的决策与验证命令；0.5.3/0.5.4/0.5.5 三个 tag
  的补打与发布时间证明也写在其中。
- 提交集中在 2026-11-15 至 2026-12-20 的 16 个日期；Issues 2 条（1 关闭、1 开启）、
  PR 0 条。本轮起把缺口写成 issue（如 #2），修复提交引用 issue 编号，不拆空提交、不补写
  历史。
- 本文件首次随提交 `d575a44fc9a963ff73ff9c2b6c5d7d41067930c8` 入库；该提交的 CI：
  https://github.com/cp15695540483/errata/actions/runs/50624964892，结论 success
  （check (native)/(js)/(wasm-gc)、e2e 四个作业均 success），原始 JSON 为
  `docs/evidence/ci-d575a44.json`。

## 12. 待补清单（与整改项 1–13 对应）

| 编号 | 事项 | 状态 |
| --- | --- | --- |
| 1 | 0.5.3 基线 tag | 已补：`v0.5.3`→`b97c74b`（事后标注，已说明）；差异表见第 1 节 |
| 2 | 本地/远端 HEAD 统一 | 已统一到 `971dd53c`（第 2 节） |
| 3 | 本文件定位与差异表 | 已改（第 0、1 节） |
| 4 | mooncakes 三版本证据 | 已提供：页面、时间、checksum、包比对（第 3 节） |
| 5 | 报名表回执、群加入记录 | **待补**：缺回执与群截图（第 9 节） |
| 6 | README 三个场景与运行日志 | 已提供：README 三场景小节 + `docs/evidence/scenario-*.txt`（第 6 节） |
| 7 | 测试数字 66/48 | 已按实测更新 README 与本节（第 5 节），差异原因已说明 |
| 8 | CI 证据 | 已提供：`50061169098`、`50616796697`、`50636851915`（`620579a`，四作业 success）的 JSON/链接（第 4 节） |
| 9 | 干净环境复现 | 已提供：Linux 云主机日志（第 10 节）；首次依赖解析失败也已记录 |
| 10 | 演示材料 | 已重录并标注日期与 commit（第 8 节） |
| 11 | 过程记录 | 已提供 `docs/DEVLOG.md`；Issues 2（1 关闭、1 开启）/ PR 0 如实记录；缺口走 issue #2 |
| 12 | 来源披露 | 已提供：README 链接两份文档 + 四要素表（第 7 节） |
| 13 | 仍未补齐项 | 报名/群记录（第 9 节）、0.5.6 未发布（第 3 节）、官网逐栏人工核对（第 14 节） |
| 14 | 0.5.5 包与 HEAD 源码一致 | 已提供：`docs/evidence/package-0.5.5-vs-HEAD.txt`（`crates/`+`cmd/` 23 个文件 0 差异） |
| 15 | 官网必读核对 | 部分：正文已抓取并登记差异，逐栏人工核对未完成（第 14 节） |

## 13. 状态总表

| 证据 | 状态与位置 |
| --- | --- |
| 版本口径（moon.mod / CHANGELOG / README 均 0.5.5） | 已提供：第 1 节 |
| 三版 tag 与提交 | 已提供：第 1 节（三个均为事后补打） |
| mooncakes 三版页面 / 时间 / checksum | 已提供：第 3 节，页面可直接点开 |
| 包内容与提交逐文件一致 | 已提供：`docs/evidence/package-0.5.x.txt` |
| CI 两个 run 与四作业 | 已提供：第 4 节 |
| 本地测试 / e2e / 示例 | 已提供：第 5 节，原始日志在 `docs/evidence/` |
| 三个场景 | 已提供：第 6 节 |
| 来源披露四项与许可 | 已提供：第 7 节 |
| 演示 | 已提供：第 8 节 |
| 干净环境 | 已提供：第 10 节 |
| 0.5.5 包与 HEAD 的 `crates/`+`cmd/` | 已提供：第 3 节后端表 |
| 官网必读核对 | 部分：第 14 节，未写“已核对” |
| 报名表回执、群加入记录 | 待补：第 9 节，issue #2 |
| Windows 本机 native 构建 | 待补：本机缺 MSVC；native 由 CI 与 Linux 云主机覆盖（第 4、10 节） |
| 0.5.6 | 未发布：第 3 节已写明 |

## 14. 官网必读信息核对（部分）

- 页面：https://moonbitlang.github.io/Hackathon2026/，本次 `web_fetch` 取到前端渲染后的
  正文（此前只拿到 HTML 壳）；抓取时间 2026-12-20。完整记录见
  `docs/evidence/official-site-check.md`。
- 与《MoonBit 黑客松大赛章程》的**口径差异**：
  - 完成支持金额：官网 500 元（总价值 800 元），章程第 231、264 行写 350 元；
  - 群昵称：官网要求改为 GitHub ID，章程第 113 行只要求加入通知群；
- 处理：按用户要求**以章程原文为准**，申报材料不引用具体奖励金额；群昵称按更严的官网
  要求执行，但截图仍待补。
- 状态：**未完成逐栏人工核对**，本文件不写“已核对”。报名/验收截止时间官网只写“以官方
  通知为准”，没有可核对的日期。
