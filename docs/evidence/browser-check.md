# 匿名浏览器访问记录（2026-12-22）

- 浏览器：内置匿名会话（未登录 GitHub / mooncakes），无本地账号凭据。
- 访问时间：2026-12-22 17:11–20:17 +0800（UTC 09:11–12:17）。
- 目的：在 `api.github.com` 本地请求失败、仓库在线状态未亲验的情况下，逐页确认公开可访问性。
- 截图目录：`docs/evidence/browser/`，共 13 张（新增 2026-12-22 23:0x 复核的 `ci-run-51058288253.png`，1256×808）。

| 页面 | URL | 截图 | 页面可见事实 |
| --- | --- | --- | --- |
| 仓库首页 | https://github.com/cp15695540483/errata | `browser/repo.png` | 顶部显示 “Sign in”（未登录）；`Public`；`main` 分支；MIT license；Issues 计数 1（仅未关闭） |
| 提交页 99972fb | https://github.com/cp15695540483/errata/commit/99972fb2147425203710a7eeb4ce8b6f15b5b9df | `browser/commit-99972fb.png` | `Commit 99972fb`；`main(#5)`；`1 parent 6723b13`；`20 files changed +381 -102`；顶部 `Sign in` |
| CI run 51020433632 | https://github.com/cp15695540483/errata/actions/runs/51020433632 | `browser/ci-run-51020433632.png` | `#57`；`99972fb`；`Status Success`；`49s`；`3 jobs completed` + `e2e 15s` |
| CI run 51058288253（复核新增） | https://github.com/cp15695540483/errata/actions/runs/51058288253 | `browser/ci-run-51058288253.png` | 2026-12-22 23:0x +0800 匿名会话复核：`#60`；`e908c9a`；`Status Success`；`46s`；`check (wasm-gc)` / `check (js)` / `check (native)` / `e2e` 均绿；顶部 `Sign in` |
| CI run 50637254941 | https://github.com/cp15695540483/errata/actions/runs/50637254941 | `browser/ci-run-50637254941.png` | 标题 `docs: record the latest CI run and final local verification #55`；`6723b13`；`Status Success`；`53s` |
| PR #3 | https://github.com/cp15695540483/errata/pull/3 | `browser/pr-3.png` | `Merged`；`cp15695540483 merged 1 commit into main from docs/evidence-ro…`；正文第一行 `Refs #2.` |
| PR #4 | https://github.com/cp15695540483/errata/pull/4 | `browser/pr-4.png` | `Merged`；`docs/final-evidence` → `main`；正文 `Refs #2` 与 run 50636851915 说明 |
| PR #5 | https://github.com/cp15695540483/errata/pull/5 | `browser/pr-5.png` | `Merged`；`docs/evidence-ro…` → `main`；“merged 1 commit”；正文 `Refs #2.`，顶部 `Sign in` |
| Issue #2 | https://github.com/cp15695540483/errata/issues/2 | `browser/issue-2.png` | `Open`；标题“报名回执与赛事群记录仍缺失（验收阻断项）”；正文列出需要的两项材料 |
| mooncakes 0.5.5 | https://mooncakes.io/docs/cp15695540483/errata@0.5.5 | `browser/mooncakes-0.5.5.png` | `Version 0.5.5`；MIT；依赖 `marianoguerra/error-report 0.1.2`、`moonbitlang/x 0.5.7` |
| mooncakes 0.5.4 | https://mooncakes.io/docs/cp15695540483/errata@0.5.4 | `browser/mooncakes-0.5.4.png` | `Version 0.5.4`；MIT；同样两个依赖 |
| mooncakes 0.5.3 | https://mooncakes.io/docs/cp15695540483/errata@0.5.3 | `browser/mooncakes-0.5.3.png` | `Version 0.5.3`；MIT；同样两个依赖 |
| 赛事官网 | https://moonbitlang.github.io/Hackathon2026/ | `browser/official-site.png` | 十二月赛首页，规则更新条“500 元增至 800 元”可见 |

## 说明

- 页面可见不等于内容永久不变；本记录只证明 2026-12-22 该匿名会话能打开上述页面。
- 2026-12-25 仓库 HEAD 为 `c208d73`（78 条）：证据基线 `4d67257` 的 run `51092667117`、
  当前 HEAD 的 run `51732096943` 均还没有匿名页面截图 → **待补**；两 run 的四作业结论以
  `docs/evidence/ci-51092667117.json`、`ci-51732096943.json` 的 `gh run view` 原始 JSON
  记录，`repo.png` 仍是 2026-12-22 的页面，不代表后续 HEAD 展示。
- GitHub 仓库页 Issues 计数显示 1，是“未关闭 issue”计数；全部 issue 为 2（#1 已关闭、
  #2 开启），以 API/`gh issue list` 结果为准（见第 4 节链接清单）。
- 截图只含公开页面，不含登录态、个人信息或本机路径。
