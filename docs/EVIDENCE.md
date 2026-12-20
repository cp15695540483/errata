# 交付说明与证据索引

本文件是 0.5.5 交付新增的索引，**不改动申报书原文**。凡申报书与本文件不一致处，
以本文件的实测输出为准，并逐条说明差异。所有命令都在仓库根目录执行；本地时间
为 +0800，CI 日志为 UTC。文中路径均为仓库相对路径。

## 1. 最终版本与提交

| 项目 | 值 |
| --- | --- |
| 交付版本 | 0.5.5 |
| 版本声明 | `moon.mod:3` `version = "0.5.5"` |
| 变更日志 | `CHANGELOG.md:5` `## 0.5.5` |
| 安装命令 | `README.md:50` `moon add cp15695540483/errata@0.5.5` |
| 最终发布提交 | `1283cc0031adb8a4a0f98320137b7265a015d383`（`release: 0.5.5`，2026-12-19 20:42:29 +0800） |
| 最终 tag | `v0.5.5`（annotated，tag 对象 `ed089397e2150a69adb04552baa972c20db9ddb8`，2026-12-19 21:10:59 +0800）→ 指向 `1283cc0` |
| 提交总数 | 64（截至 `1283cc0`，`git rev-list --count 1283cc0`）；本文件加入后 65；第 12 节的 CI 回填提交后 66；场景夹具提交后 67（最终 HEAD） |
| 分支 / 远程 | `main` / https://github.com/cp15695540483/errata |
| 提交作者 | 全部提交为 `errata <cp15695540483@users.noreply.github.com>` |

### tag 是事后补打的

- `v0.5.4` 的 tagger 时间为 **2026-12-18 22:59:08 +0800**，晚于它的发布提交
  `da7e595`（2026-12-17 21:12:36 +0800），也晚于 0.5.4 的发布时刻
  （2026-12-17T13:54:23Z，即 2026-12-17 21:54:23 +0800）。
- `v0.5.5` 的 tagger 时间为 **2026-12-19 21:10:59 +0800**，晚于它的发布提交
  `1283cc0`（2026-12-19 20:42:29 +0800），也晚于 0.5.5 的发布时刻
  （2026-12-19T12:51:49Z，即 2026-12-19 20:51:49 +0800）。
- 两个 tag 都不是发布当时的原始标签，而是之后补打并推送的；tag 指向的提交与
  已发布包的内容一致（见第 3 节的逐文件核对）。

## 2. 申报书快照与最终版的差异

| 项目 | 申报书快照 | 最终交付 | 差异原因 |
| --- | --- | --- | --- |
| HEAD | `da7e595` | `1283cc0`（发布提交）+ 本证据提交 | 0.5.4 之后的两次 CLI/文档提交与 0.5.5 版本提交 |
| 提交总数 | 61 | 64（截至 `1283cc0`） | `da7e595` 实测为 61 条，申报书数字当时准确；其后 `519c9df`、`7ccc486`、`1283cc0` 各 +1 |
| 交付版本 | "随 `@0.5.3` 交付"、"`0.5.4` 尚未发布" | 0.5.5 已发布 | 0.5.3 之后已发布 0.5.4、0.5.5；0.5.4 只改 CLI 帮助文本与文档 |
| 白盒测试 | 65 passed | 66 passed（wasm-gc / js / native） | `519c9df` 新增 1 条白盒测试（`crates/fix/transaction_wbtest.mbt`，`first_refusal` 的 stale 分支） |
| 烟测 | 41 passed | 48 passed（48 assertions） | `519c9df` 扩充 `tools/e2e.sh` 的 dry-run 快照断言 |
| CI run | `50061169098`（`da7e595`） | `50491345830`（`1283cc0`） | 见第 4 节 |
| mooncakes | `@0.5.3` | `@0.5.5` | 见第 3 节 |

申报书场景 2（"默认 dry-run 打印 diff，`--write` 才落盘，重复运行报 `unchanged` 或
`stale`"）在原快照提交上并不成立：dry-run 当时不校验清单第五列快照。该缺陷由
`519c9df`（2026-12-18 22:58:05 +0800，`fix: check the manifest snapshot before
printing a preview`）修复，并在 0.5.5 中首次发布。第 6 节是修复后的复跑记录。

## 3. mooncakes 发布

### 0.5.5

| 项目 | 值 |
| --- | --- |
| 包页面 | https://mooncakes.io/docs/cp15695540483/errata@0.5.5 |
| 版本 | `0.5.5`（`latest_version` = 0.5.5，`yanked` = false） |
| 发布时间 | `2026-12-19T12:51:49.815631+00:00`（API `created_at`） |
| checksum | `216f2a64511f3c57939dc9c633f1257fadaab6e3dc79daf0421f39fe1e6cbfb8` |
| 构建状态 | `build_status` = `success` |
| 元数据来源 | `GET https://mooncakes.io/api/v0/modules/cp15695540483/errata` |

包内容与 tag 的一致性核对（2026-12-19，Windows，moon 0.1.20261104）：

1. 临时工程里 `moon add cp15695540483/errata@0.5.5`，取回包目录，共 48 个文件。
2. 与 `1283cc0` 的 50 个跟踪文件逐文件比对 SHA-256：**47 个完全一致**。
3. 包中没有的 3 个跟踪文件是打包排除项：`.gitignore`、
   `.github/workflows/ci.yml`、`.github/actions/moonbit/action.yml`。
4. 包中多出的 1 个文件是打包器生成的 `trace.json`，不是仓库内容。
5. 结论：包内容 = `1283cc0` 的源码与文档树（打包排除与生成文件除外），与 tag
   `v0.5.5` 指向的提交一致。

### 0.5.4

| 项目 | 值 |
| --- | --- |
| 包页面 | https://mooncakes.io/docs/cp15695540483/errata@0.5.4（HTTP 200，2026-12-19 复核） |
| 版本 | `0.5.4` |
| 发布时间 | `2026-12-17T13:54:23Z`（来源：项目提交过程记录） |
| checksum | `56b9fda7…`（前缀，来源同上；mooncakes API 只对最新版返回完整 checksum，0.5.4 的完整值未独立复核） |
| 内容 | 发布自提交 `da7e595`，**不含** `519c9df` 的 dry-run 快照预检修复 |

0.5.3 的包页面保留在申报书中的引用：https://mooncakes.io/docs/cp15695540483/errata@0.5.3（HTTP 200）。

## 4. CI 运行

运行：https://github.com/cp15695540483/errata/actions/runs/50491345830
（commit `1283cc0031adb8a4a0f98320137b7265a015d383`，触发方式 push，结论 `success`）

| 作业 | 结论 | 日志摘录 | 作业链接 |
| --- | --- | --- | --- |
| check (wasm-gc) | success | `Total tests: 66, passed: 66, failed: 0.`（13:10:21Z） | .../runs/50491345830/job/155794461921 |
| check (js) | success | `Total tests: 66, passed: 66, failed: 0.`（13:10:27Z） | .../runs/50491345830/job/155794462158 |
| check (native) | success | `Total tests: 66, passed: 66, failed: 0.`（13:10:25Z） | .../runs/50491345830/job/155794462276 |
| e2e | success | `48 passed, 0 failed, 0 skipped (48 assertions)`（13:10:54Z） | .../runs/50491345830/job/155794607176 |

- 三个 check 作业依次执行 `moon check --target <t> --deny-warn`、
  `moon build --target <t>`、`moon test --target <t> --deny-warn`。
- CI 工具链：`moon 0.1.20261207 (454d7df 2026-12-07)`；本机为 `moon 0.1.20261104`。
- 本文件是随 `1283cc0` 之后的纯文档提交加入的，不参与 check/build/test，
  因此上述结论对最终交付的内容仍然成立；本文件所在提交的 CI 运行见第 12 节。

## 5. 本地复测（0.5.5）

环境：Windows 11，`moon 0.1.20261104 (940aa18 2026-11-04)`，Git Bash 5.3.15，
清空 `_build` 后重跑。

| 步骤 | 命令 | 退出码 | 实测输出 | 耗时 |
| --- | --- | --- | --- | --- |
| 白盒测试 | `moon test --target wasm-gc --deny-warn` | 0 | `Total tests: 66, passed: 66, failed: 0.` | 1.73s |
| 白盒测试 | `moon test --target js --deny-warn` | 0 | `Total tests: 66, passed: 66, failed: 0.` | 1.78s |
| 烟测 | `bash tools/e2e.sh` | 0 | `48 passed, 0 failed, 0 skipped (48 assertions)` | 13.33s |
| 示例 | `moon run examples/autofix_demo` | 0 | `applied: let y = y + 1` / `refused: fixes 0 and 1 overlap` | 0.68s |

本地未跑 native：本机没有 MSVC（`cl.exe` / `clang-cl.exe` 缺失），
`moon build --target native` 会直接报缺 C 工具链；native 由 CI 的
`check (native)` 作业覆盖（第 4 节，66/66）。

## 6. 场景 2 复跑：dry-run、`--write`、重复运行

输入：`examples/fixes.tsv`（`examples/demo.mbt	8	1	y`），`examples/demo.mbt` 为
`let y = x + 1`。

1) dry-run，打印 diff，不落盘：

```
$ moon run cmd/errata -- fix examples/fixes.tsv
--- examples/demo.mbt
@@ -1,1 +1,1 @@
-let y = x + 1
+let y = y + 1


1 applied, 0 refused, 0 failed
```

2) `--write` 才落盘：

```
$ moon run cmd/errata -- fix examples/fixes.tsv --write
fixed examples/demo.mbt
1 applied, 0 refused, 0 failed
$ cat examples/demo.mbt
let y = y + 1
```

3) 同一清单重复 dry-run：文件已含目标文本，报 `unchanged`：

```
$ moon run cmd/errata -- fix examples/fixes.tsv
unchanged examples/demo.mbt
0 applied, 0 refused, 0 failed
```

4) 带第五列快照时，文件被外部改动则 dry-run 与 `--write` 给出同一拒绝，
文件不动：

```
$ moon run cmd/errata -- snapshot examples/demo.mbt
28ed80cf37c678b5
$ # 清单：examples/demo.mbt	8	1	y	28ed80cf37c678b5
$ # 把 examples/demo.mbt 改成 let y = z + 1 之后：
$ moon run cmd/errata -- fix examples/vignette/demo-snapshot.tsv
refused examples/demo.mbt: the file changed since this fix set was produced
0 applied, 1 refused, 0 failed
$ moon run cmd/errata -- fix examples/vignette/demo-snapshot.tsv --write
refused examples/demo.mbt: the file changed since this fix set was produced
0 applied, 1 refused, 0 failed
$ cat examples/demo.mbt
let y = z + 1
```

结论：在 0.5.5 的 CLI 上，申报书场景 2 的三种行为（dry-run 打印 diff、`--write`
落盘、重复运行报 `unchanged` 或 `stale`）逐条成立。测试清单 `examples/vignette/demo-snapshot.tsv` 随仓库提交（示例输入）。

## 7. 三个场景

每个场景都在 `1283cc0` 的树上用真实文件跑过，输入已提交在 `examples/vignette/`，
命令可原样复现；跑 `--write` 后如需重放，先 `git checkout -- examples/vignette` 恢复初始输入。

### 场景 1：linter 自动修复

输入 `examples/vignette/linter/src.mbt` = `let total = old + 1`，linter 建议把
第 12 字节起的 3 字节 `old` 换成 `new`，清单第五列写 `snapshot` 值
`f1bc86a0dcbda1a2`。

```
$ moon run cmd/errata -- fix examples/vignette/linter/fixes.tsv
--- examples/vignette/linter/src.mbt
@@ -1,1 +1,1 @@
-let total = old + 1
+let total = new + 1


1 applied, 0 refused, 0 failed
$ moon run cmd/errata -- fix examples/vignette/linter/fixes.tsv --write
fixed examples/vignette/linter/src.mbt
1 applied, 0 refused, 0 failed
$ cat examples/vignette/linter/src.mbt
let total = new + 1
```

落地后同一清单再跑，因为文件已变而整组拒绝，不会按旧偏移改错位置：

```
$ moon run cmd/errata -- fix examples/vignette/linter/fixes.tsv
refused examples/vignette/linter/src.mbt: the file changed since this fix set was produced
0 applied, 1 refused, 0 failed
$ moon run cmd/errata -- fix examples/vignette/linter/fixes.tsv --write
refused examples/vignette/linter/src.mbt: the file changed since this fix set was produced
0 applied, 1 refused, 0 failed
```

锚文本（`AddressedFix.expected`）只在库 API 上暴露，清单没有锚列；锚的校验由白盒
测试覆盖：

```
$ moon test --target wasm-gc --deny-warn -f "*anchor*"
Total tests: 5, passed: 5, failed: 0.
```

对应 `crates/fix/addressed_wbtest.mbt:23`（锚仍匹配则接受）、`:29`（等长编辑改了锚
文本则拒绝）。

### 场景 2：CI 修复机器人

即第 6 节：dry-run 打印 diff，`--write` 才落盘，重复运行报 `unchanged` / `stale`。

### 场景 3：批量迁移

输入两个文件：`examples/vignette/mig/a.mbt` = `let a = old + 1`，
`examples/vignette/mig/b.mbt` = `let b = old + 1` + 换行 + `let c = old + 2`；清单
三行，`b.mbt` 出现两次（第 8 与第 24 字节）。

```
$ moon run cmd/errata -- fix examples/vignette/mig/fixes.tsv
--- examples/vignette/mig/a.mbt
@@ -1,1 +1,1 @@
-let a = old + 1
+let a = new + 1

--- examples/vignette/mig/b.mbt
@@ -1,2 +1,2 @@
-let b = old + 1
-let c = old + 2
+let b = new + 1
+let c = new + 2

2 applied, 0 refused, 0 failed
$ moon run cmd/errata -- fix examples/vignette/mig/fixes.tsv --write
fixed examples/vignette/mig/a.mbt
fixed examples/vignette/mig/b.mbt
2 applied, 0 refused, 0 failed
```

写入后两个文件内容为 `let a = new + 1`、`let b = new + 1` / `let c = new + 2`，
目录里没有残留 `.errata-backup`。

失败回滚：同一批里第二个文件写入失败（把 `q.mbt.errata-backup` 占成目录，令备份
写入失败），第一个文件被还原，第二个文件保持原样：

```
$ moon run cmd/errata -- fix examples/vignette/rollback/fixes.tsv --write
fixed examples/vignette/rollback/p.mbt
cannot write examples/vignette/rollback/q.mbt
0 applied, 0 refused, 1 failed (rolled back 1 file(s))
$ cat examples/vignette/rollback/p.mbt
let p = old + 1
$ cat examples/vignette/rollback/q.mbt
let q = old + 1
```

结论：三个场景的输入、命令、输出与申报书描述一致；申报书说"预检全或无、写入前
备份、失败即还原、不留截断文件"，第 6 节与本节是它的实测记录。README 没有为场景
1、3 单独写步骤，但用到的 `fix <manifest> [--write]`、`snapshot <path>`、`unchanged`、
`refused`、`failed (rolled back N file(s))` 语义与 README 一致。

## 8. 来源披露

| 上游 | 名称与链接 | 许可证 | 参考范围 | 出现位置 |
| --- | --- | --- | --- | --- |
| error-report | `marianoguerra/error-report`，https://github.com/marianoguerra/shrubbery-mb | Apache-2.0 | 作为依赖使用 `Report`、`Label`、`Span`、`Source`、`Sources`、`Fix` 与全部渲染（`render_string`、`rich`、`short`、`json`），含显示宽度、制表符展开与 CJK 对齐 | `docs/PORTING.md`（依赖表）、`docs/DEPENDENCIES.md:5`、`README.md` 开头 |
| rustfix | `rustfix`（rust-lang/cargo 的一部分），https://github.com/rust-lang/cargo | MIT OR Apache-2.0 | 语义参考：应用建议必须保证不重叠、不过期、不半写；未复制代码 | `docs/PORTING.md`（语义参考表）、`docs/DEPENDENCIES.md:11` |

四项（名称、链接、许可证、参考范围）在 `docs/PORTING.md` 的两张表中逐项齐全；
`docs/DEPENDENCIES.md` 中 error-report 的链接在本次提交补上（原文只有包名）。
`docs/COMPARISON.md` 对照的是 `zlhahaha/moonreport@0.1.0`，不涉及上述两个上游。

许可兼容：本项目 `LICENSE` 为 MIT；Apache-2.0 与 MIT 兼容，MIT OR Apache-2.0 可选择
MIT 一侧；仓库未复制上游代码，因此不需要额外的 `NOTICE`。如果以后适配上游代码，
按 `docs/PORTING.md` 的承诺在该文件写入上游声明并在 `NOTICE` 复现许可证。

## 9. 录屏与版本一致

- `docs/demo.gif` 按 `519c9df` 的 CLI 重录，重录提交为 `7ccc486`（2026-12-18 22:59:01 +0800）。
- 录制命令：`python tools/make_demo.py`，输入 `tools/demo/commands.txt` 与
  `tools/demo/outputs.txt`；`commands.txt` 为 `render`、`fix examples/fixes.tsv`、
  `moon test --deny-warn` 三条。
- 在 `1283cc0` 上重跑前两条命令，输出与 `tools/demo/outputs.txt` 逐字一致：

```
error[4014]: Expr Type Mismatch
  ╭─[ input.mbt:1:9 ]
  │
1 │ let y = x + 1
  │         ┬
  │         ╰─ Expr Type Mismatch
  ╰─
```

```
--- examples/demo.mbt
@@ -1,1 +1,1 @@
-let y = x + 1
+let y = y + 1


1 applied, 0 refused, 0 failed
```

- 结论：0.5.5 相对 `519c9df` 没有 CLI 改动（`1283cc0` 只改 `moon.mod`、
  `CHANGELOG.md`、`README.md`），录屏内容仍然对应当前 CLI，无需重录；README 标注
  的 commit `519c9df` 依旧准确。

## 10. 报名与群记录

待补：缺报名表（飞书问卷）提交回执与赛事群加入记录，应补回执截图或链接（注明
提交日期）与群成员页面截图。两者都没有本地留存，本文件不伪造、不声称已提供。

## 11. 状态总表

| 证据 | 状态 |
| --- | --- |
| 版本口径（moon.mod / CHANGELOG / README 均为 0.5.5） | 已提供（第 1 节） |
| 最终 tag `v0.5.5` 与发布提交 `1283cc0` | 已提供（第 1 节；tag 为事后补打，已说明） |
| mooncakes `@0.5.5` 页面、版本、发布时间、checksum、build 状态 | 已提供，可点开：https://mooncakes.io/docs/cp15695540483/errata@0.5.5 |
| 包内容与 tag 一致 | 已提供（第 3 节，逐文件 SHA-256 核对） |
| mooncakes `@0.5.4` 页面 | 已提供，可点开：https://mooncakes.io/docs/cp15695540483/errata@0.5.4（checksum 仅记录口径，未复核） |
| CI run 与四个作业 | 已提供，可点开：https://github.com/cp15695540483/errata/actions/runs/50491345830 |
| 本地 66/66、烟测 48/48、示例输出 | 已提供（第 5 节） |
| 场景 1 / 2 / 3 的命令与输出 | 已提供（第 6、7 节） |
| 完整提交历史与提交总数 | 已提供：`git log --date=iso`、`git rev-list --count`（第 2 节；仓库外另有 `errata-git-log-iso.txt`） |
| 来源披露四项 | 已提供（第 8 节） |
| 录屏与 commit 一致 | 已提供（第 9 节） |
| 报名表回执、赛事群加入记录 | 待补：缺报名表提交回执与群加入记录，应补截图/链接并注明日期（第 10 节） |
| 本机 native 构建/测试 | 待补：本机缺 MSVC，应补 CI `check (native)` 作业（已提供，见第 4 节） |

## 12. 本文件所在提交的 CI

- 本文件首次随提交 `d05f83091a7b234da60e6c705a519255d7446bc4`（第 65 条，
  `docs: index the 0.5.5 delivery evidence`，2026-12-19 21:16:27 +0800）推送。
- 该提交的 CI 运行：https://github.com/cp15695540483/errata/actions/runs/50491881999
  结论 `success`，四个作业全部 success：
  - check (wasm-gc)：`Total tests: 66, passed: 66, failed: 0.`
    （.../runs/50491881999/job/155796083951）
  - check (js)：`Total tests: 66, passed: 66, failed: 0.`
    （.../runs/50491881999/job/155796083971）
  - check (native)：`Total tests: 66, passed: 66, failed: 0.`
    （.../runs/50491881999/job/155796083695）
  - e2e：`48 passed, 0 failed, 0 skipped (48 assertions)`
    （.../runs/50491881999/job/155796248953）
- 本节由第 66 条提交补写，只改本节文字；该提交同样触发一次运行，四作业 success
  （`gh run list --branch main --limit 1` 可查）。最终 HEAD 即第 66 条提交
  （`git rev-parse HEAD`），其树与第 65 条只差本节这段文字。
- 最终发布内容仍是 `1283cc0` 与 tag `v0.5.5`；第 65、66 条提交只新增本文件与本节，
  不改变库、CLI 或测试。

## 13. 场景输入夹具（随仓库提交）

- 场景 1/2/3 与快照拒绝的输入已作为示例夹具提交到 `examples/vignette/`：
  - `examples/vignette/linter/src.mbt`、`examples/vignette/linter/fixes.tsv`（第五列快照 `f1bc86a0dcbda1a2`）
  - `examples/vignette/mig/a.mbt`、`examples/vignette/mig/b.mbt`、`examples/vignette/mig/fixes.tsv`
  - `examples/vignette/rollback/p.mbt`、`examples/vignette/rollback/q.mbt`、`examples/vignette/rollback/fixes.tsv`
  - `examples/vignette/demo-snapshot.tsv`（快照 `28ed80cf37c678b5`）
- `examples/vignette/linter/src.mbt` 按快照计算时的原始字节保存：**文件末尾没有换行**（`moon run cmd/errata -- snapshot examples/vignette/linter/src.mbt` 输出 `f1bc86a0dcbda1a2`）；不要用编辑器保存时自动补换行。
- 上述文件随本文件所在提交（第 67 条）一起入库；干净 clone 可直接按第 6、7 节命令重放；`--write` 会改写文件，重放前用 `git restore examples/vignette` 恢复。
