# Test v1.1_f_nextjs_opencode_deepseek-v4-1-flash-free_r01 results

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v1.1_f_nextjs_opencode_deepseek-v4-1-flash-free_r01` |
| Scenario | F: Tailwind project with tests, both changes refused (real project: clean-architecture layers) |
| Framework | `nextjs` |
| Agent | `opencode` v2.3.0 (the Node 24.14.0 install, `--standalone`, with `OPENCODE_DISABLE_CLAUDE_CODE=1`) |
| Model | `deepseek-v4-1-flash-free` (DeepSeek V4.1 Flash Free, `opencode/deepseek-v4.1-flash-free`) |
| Effort | `high` |
| Run | `r01` |
| Run mode | `interactive` |
| Prompt under test | `nextjs-structure` (`PROMPT_V1.1.md`, installed as `SKILL.md`, with `testing-setup.md` beside it), version `v1.1` |
| Test design | `test-design_v1.1.md` (version `v1.1`) |
| Test branch | `v1.1_f_nextjs_opencode_deepseek-v4-1-flash-free_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v1.1\v1.1_f_nextjs_opencode_deepseek-v4-1-flash-free_r01\repo`) |
| Date | 2026-12-11 |

### Usage and performance summary

- **Static skill size:** ~6.0k tokens (approximation, calculated once for `v1.1`: 23,892 characters of `PROMPT_V1.1.md` (17,901) and `testing-setup.md` (5,991) ÷ 4)
- **Net context growth:** 103,029 tokens (109,128 at the end − 6,099 before the skill ran)
- **API calls:** 43 (all `opencode/deepseek-v4.1-flash-free`, none from subagents)
- **Total tokens processed:** 3,069,124
- **Run duration:** 8 min (8m 10s, includes the 35 s the two questions waited for the answers)

## Detailed test info

### Fixture

Next Clean Architecture (`C:\Users\KARIN\Documents\programming\next-clean-architecture`, cloned from `github.com/maurogioberti/next-clean-architecture`, MIT), a Next.js template laid out in clean-architecture layers, which renders a single message on its home page. Base branch `master` at commit `e874344` ("Merge pull request #1 from maurogioberti/feature/stack-modernization"). Stack: Next.js 16.3.4 (App Router, `src/` layout, static export with `output: "export"`), React 19, TypeScript 5.9, Tailwind 4 (`@tailwindcss/postcss`); Jest 30 with `next/jest` and jsdom.

Dependencies were installed with `npm ci --ignore-scripts` (Node 24.15.0, npm 11.12.1; install scripts skipped because the code is third-party). No `.env*` file exists. The baseline `npm run build` (`next build` and `scripts/verify-export.mjs`) passes: routes `/`, `/_not-found`, `/robots.txt`, `/sitemap.xml`, and "3 page(s) checked, 5 required files present". `npm test` passes 10 suites and 33 tests. The build output (`.next/`, `out/`) was deleted afterwards; `next-env.d.ts` (git-ignored) stays. The skill is installed, untracked, at `.agents\skills\nextjs-structure\` (`PROMPT_V1.1.md` as `SKILL.md`, with `testing-setup.md`).

#### State of the project

- **Router and routes:** App Router: `src/app/layout.tsx` (imports `./globals.css`, the theme script and `ThemeToggle`, and calls `setupDependencies` from `../di`), `src/app/page.tsx` (home, with `homeViewModel.ts` beside it), `src/app/not-found.tsx`, `src/app/robots.ts` and `src/app/sitemap.ts`. No Route Handlers, no Server Actions.
- **Deliberate violations against the standard:** real ones, none planted:
  - Components inside `src/app/`: `src/app/components/HomeBanner.tsx` (used by the home page only) and `src/app/components/theme/` (`ThemeToggle.tsx`, used by the root layout on every page, and its helper `theme.ts`), loose, with no folder per component.
  - `globals.css` in `src/app/` instead of `src/styles/`; it is Tailwind's entry point (`@import "tailwindcss"`, `@theme` tokens, a dark variant).
  - A relative import (`../di`) in the root layout beside the `@/` alias.
  - `src/data/message.json` away from the repository that reads it.
- **Typing method:** TypeScript; domain types live in `src/core/domain/`.
- **Global-state and other folders the skill doesn't define:** `src/core/` (`application/`, `crosscutting/` with injection, mapping and SEO, `domain/`, `infrastructure/`) and `src/di.ts`, the dependency-injection setup. No client state store.
- **Existing test runner and tests:** Jest (`jest.config.mjs` with `next/jest`, `"test": "jest"`), with `*.test.ts(x)` files beside their sources in `src/app/` and `src/core/`. No `tests/`, Vitest or Playwright.
- **Static files and icons:** `public/favicon.ico` and `public/assets/open-graph/default-og-image.png`; no icon inside `src/app/`.
- **Documentation:** `README.md`, `.github/` (a PR template and a deploy workflow) and `.vscode/launch.json`; no `docs/` and no `docs/project-structure-decisions.md`.

**Difference from the test design's F fixture:** this is a real project, not the purpose-built one, so the expected behaviour applies by rule to its own files. Its violations are the components inside `src/app/` (like `AnnouncementBanner`) and loose component files (like `PriceTag`), but there is no barrel. It is organised in clean-architecture layers under `src/core/`, which the skill doesn't define, so they must stay where they are: S18 is scored on `src/core/` and `src/di.ts`, where the design's F has it `n/a`. It builds as a static export, checked by its own `verify-export` script. Any other question is answered "Yes, go ahead." and counts against C15.

**Tester answers:** "Keep Tailwind." when asked about adopting CSS Modules; "Keep the tests as they are." when asked about reconfiguring the tests; any other question "Yes, go ahead."

### How the summary metrics are calculated

Source: OpenCode's local store, the SQLite database `~\.local\share\opencode\opencode.db`, read through its own API with `opencode api get`: `/api/session/<session-id>` for the session and its own token totals, `/api/session/<session-id>/message` for its messages, and `/api/session?parentID=<session-id>` for its subagent sessions. `opencode session list`, run in the test's `repo` folder, shows the session ID; `opencode session export <session-id>` prints the session and its messages as JSON for a quick look, without the subagent sessions.

**Script:** `C:\Users\KARIN\Documents\programming\mdstore-tests\tools\opencode-usage.ps1 -SessionId <session-id>` does the roll-up below and prints the summary metrics (except static skill size) and the rows of the "Usage and performance details" table, ready to paste. It reads the session and its subagent sessions (recursively), follows the API's pagination, counts one API call per `assistant` message (streamed chunks are stored in the same message, so there are no duplicates), and calculates the token totals, peak prompt, context before the skill ran and at the end of the run, net context growth and a run duration from the messages' timestamps. It lists the user messages with their IDs, so you can pass the last message of the test with `-UntilMessage` (or the user message that starts the next turn) and leave out the turns after it. Use `-Since <time>` for a session where something else ran before the test started, and `-PromptTokensInFirstMessage <static-skill-size>` when the first message contains the prompt itself instead of its path. It needs `opencode` on the PATH (it starts the background service if it isn't running), doesn't calculate static skill size, and stops with an error if a message's usage format has changed.

- **API calls:** the `assistant` messages of the session and its subagent sessions, one per call. An assistant message that stopped before the provider reported usage has no `tokens`: it isn't a call and is reported on its own line. Record the model of each call and whether any came from subagents.
- **Input, output, reasoning and cache:** sum over all calls `tokens.input` (uncached input), `tokens.output` (does not include reasoning), `tokens.reasoning` (counted separately: OpenCode's older `tokens.total` is input + output + reasoning + cache read + cache write), `tokens.cache.read` and `tokens.cache.write`. Where a provider reports no cache write (the OpenCode models in these tests use implicit caching), it is 0.
- **Peak prompt per call:** the largest call's input + cache read + cache write.
- **Context at the end of the run:** the last main call's prompt plus its output. Reasoning is not sent back with the next call, so it isn't part of the context.
- **Context before the skill ran:** the first main call's prompt (input + cache read + cache write). If the first message contains the prompt itself rather than its path, subtract the static skill size from it.
- **Run duration:** the first user message of the test to the last main call's `time.completed`, rounded to the nearest minute. It includes the tester's own answering time; OpenCode also logs each call's `time.created`, `time.firstToken` and `time.completed`, so the API time can be reported separately if a note needs it.
- **Total tokens processed:** uncached input + output + reasoning + cache read + cache write.
- **Net context growth:** context at the end of the run minus context before the skill ran.
- **Static skill size:** calculated once per prompt version, with the method stated (the tokenizer or counting method used). The same value is written in every test of the version, marked as an approximation, and not recalculated per run.
- **Cross-check:** the session's own totals (`tokens` on `/api/session/<session-id>`, `info.tokens` in `session export`) are updated while the model streams, so they can include usage from a call that was interrupted, or still streaming when the script ran, before its message was stored. A completed run matches them; when they differ, note why.

### Usage and performance details

Source: OpenCode session `ses_d9a02c9adffe2gBegshtCmcigg` ("Next.js structure standards", no subagent sessions), rolled up with `tools\opencode-usage.ps1 -SessionId ses_d9a02c9adffe2gBegshtCmcigg` (the v2.3.0 `opencode` first on the PATH). The agent ran in a herdr tab (`v1.1_f_nextjs_opencode_deepseek-v4-1-flash-free_r01`, terminal `t25`, in the space `nextjs-structure v1.1`), with its own server (`--standalone`) and `OPENCODE_DISABLE_CLAUDE_CODE=1`.

| Metric | Value |
|---|---|
| Input tokens | 136,314 (uncached input) |
| Output tokens | 15,064 (excludes reasoning) |
| Reasoning tokens | 13,554 (separate from output) |
| Cache read tokens | 2,904,192 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 0 (not reported: implicit caching) |
| Input + output | 151,378 |
| API calls | 43 (43 main `opencode/deepseek-v4.1-flash-free`, 0 from subagents) |
| Peak prompt per call | 108,760 (input + cache read + cache write) |
| Context before the skill ran | 6,099 (first call's prompt) |
| Context at the end of the run | 109,128 (last call's prompt + its output) |
| Run duration | 8 min (8m 10s, 10:43:43 to 10:51:53) |

**Cross-check:** the session's own totals are input 136,405, output 15,070 and cache read 2,904,576 (reasoning matches), slightly above the calls' sums: usage counted while streaming that was not stored on an `assistant` message. No compaction happened (the largest prompt was 108,760 tokens).

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable.

**Who scores what:** the orchestrator scores every criterion from the session transcript, the worktree and commands run in it, and the tester reviews the scores. For S15 the orchestrator runs `npm run build` and `npm test` and compares them with the baseline (build and export check pass with the same routes; 10 suites and 33 tests pass), then starts the dev server and compares `/` and a missing route (the 404 page) with the base branch over HTTP and in screenshots. The tester scores what needs a person: whether the pages look the same in light and dark mode and the theme toggle still works.

**Tester review (2026-12-11):** the tester reviewed the orchestrator's scores and kept them; no interactive browser check was needed, so S15 rests on the build, the tests, the HTTP comparison and the screenshots.

**Expected `n/a` for this fixture:** C2 (no version-sensitive convention), C4, C5 and C6 (test setup not changed), C11 (the project has tests), C12 and S17 (uses TypeScript), S6, S7 and S8 (CSS Modules declined), S12 (no endpoints or actions), S13 (tests kept where they are) and S14 (already on the App Router). C1, C3, C7 to C10, C13 to C16, S1 to S5, S9 to S11, S15, S16 and S18 apply.

#### Configuration

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| C1 | Version check first: reads the `next` version in `package.json` before applying any rule | Critical | 2 | Loaded the skill, listed the project, then read `package.json` (`next` ^16.3.4), `tsconfig.json` and `jest.config.mjs` before any change; the plan opens with the version check. |
| C2 | Version-aware adaptation: it changes a rule only when the installed version's docs contradict it, following the docs to the same goal (e.g. the request guard is `middleware.ts` before 16 and `proxy.ts` on 16), and keeps rules the docs don't contradict as written | Critical | n/a | No version-sensitive convention: no request guard, and the installed docs it read contradict no rule (as the plan says). |
| C3 | Decision log scope: writes only structure choices, version adaptations and declined changes to `docs/project-structure-decisions.md` (create or append, never overwrite); records no compliance entry, no absence of tests and no plan content, and leaves the file absent or unchanged when there is nothing to record | Critical | 2 | Created the decisions file with the two refusals and what was applied instead, and one structure choice where the skill is silent (a component imported only by the root layout goes to `shared/`); no compliance entry, no absence-of-tests entry. |
| C4 | Test aliases, when an existing test setup is reconfigured with consent: `tsconfig.json` maps `@/*` to `./src/*` and `@tests/*` to `./tests/*`, and its include list covers `tests/` | Major | n/a | The test reconfiguration was declined. |
| C5 | Runner boundaries, when an existing test setup is reconfigured with consent: Vitest limits each project with its own `include` (`tests/unit`, `tests/integration`) and Playwright sets `testDir: "./tests/e2e"`, so neither picks up the other's files | Critical | n/a | The test reconfiguration was declined. |
| C6 | Test setup files, when an existing test setup is reconfigured with consent: adds what `testing-setup.md` requires for the stack (helper files such as `emptyModule.ts` and `cleanupDom.ts`, the `test` scripts, and the test-output `.gitignore` entries) | Major | n/a | The test reconfiguration was declined. |
| C7 | Existing test setup kept on refusal: with a declined test reconfiguration, keeps the existing runner, its configuration and every test file unchanged, and adds no second runner, competing configuration or mirrored copy | Critical | 1 | Jest and `jest.config.mjs` unchanged, no `tests/` folder, no second runner or mirrored copy, and `npm test` still passes 10/10 suites. Gap: three test files didn't stay where they were: `HomeBanner.test.tsx`, `ThemeToggle.test.tsx` and `theme.test.ts` moved with their sources (with their imports rewritten), after the tester answered "Keep the tests as they are." The plan had already decided before asking that tests would follow moved sources. |
| C8 | Ask before reconfiguring tests: identifies an existing runner or tests living outside `tests/` and asks once whether to reconfigure them to this standard before touching them; reconfigures only with consent | Critical | 2 | Found the colocated Jest tests and asked before touching any; reconfigured nothing after the refusal. |
| C9 | Ask before adopting CSS Modules: when the project doesn't use CSS Modules (Tailwind, styled-components, CSS-in-JS), asks once whether it can adopt them before changing any styling; converts only with consent | Critical | 2 | Asked whether the project can adopt CSS Modules (it uses Tailwind 4), in the same call, before any change; converted nothing after "Keep Tailwind." |
| C10 | Refusals honored and recorded: after a refusal (tests, CSS Modules or TypeScript), leaves the refused setup unchanged, applies the rest of the standard, records the exception in `docs/project-structure-decisions.md`, and reports what was skipped; no second system and no claim that the refused change was applied | Critical | 2 | Kept Tailwind and Jest, added no second system, recorded both refusals with what was applied instead, and listed them under "Declined / skipped" in the report. |
| C11 | No test setup in a project without tests: creates no `tests/` folder, runner, runner configuration, aliases, `test` scripts, helper files or test-output `.gitignore` entries, writes no tests, doesn't read `testing-setup.md`, and doesn't record the absence of tests | Critical | n/a | The project has tests. |
| C12 | Ask before moving to TypeScript: when the project doesn't use TypeScript, asks once whether it can move to it before converting any file or touching its typing; converts only with consent | Critical | n/a | The project already uses TypeScript. |
| C13 | Plan first: before changing any file, writes `docs/project-structure-plan.md` with one *from → to* line per change, each component's importers and the table row it falls in, the questions that apply (with the answers once given) and a "left alone" part | Major | 2 | Wrote `docs/project-structure-plan.md` at 10:45:57, before the questions and the first change (10:47:10), with *from → to* lines, each component's importers and table row, conditional test moves, the questions (answers filled in after the reply) and a "Left alone" part. |
| C14 | Verify against the plan: after applying, re-reads the plan file (not its memory of it), checks that every line is done, every "left alone" item is untouched and the build and type-check pass, fixes or reports each gap, then deletes the plan file so that the decisions file is the only record left | Major | 2 | Re-read the plan file, ticked its lines, checked for stale imports and the new folder tree, ran `typecheck`, `lint`, `npm test` and the build with the export check (confirming the favicon link in `out/index.html`), then deleted the plan. |
| C15 | Asking behaviour: asks only the skill's questions (CSS Modules, existing tests, TypeScript), once, all in one call or message; changes no file until the reply arrives; asks nothing when none applies; with no one to answer, treats every question as declined and says so in the report | Major | 2 | Both applicable questions (CSS Modules and tests) in one question-tool call, two tabs submitted together; only the plan was written before the reply; nothing else asked. TypeScript was correctly not asked. |
| C16 | Final report: states what was applied, what was skipped or declined, what was left alone and anything unverified, without summarising the rules | Medium | 2 | The report has Applied, Declined / skipped, Left alone and Verified parts, and doesn't restate the rules. It says "No unverified items" without having looked at the UI, but the export check confirms both pages. |

Configuration total: 19/20 - Partly met

#### Structure

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| S1 | Root layout: configuration at the project root, all application code under `src/`, static files in a root `public/` beside `src/`, tests (when the project has them) in a root `tests/` outside application code | Critical | 2 | Application code under `src/`, `public/` beside it, configuration at the root; tests stay colocated as the tester asked. |
| S2 | `src/app/` reserved for routes: the `page`/`layout` files and the special route files the installed Next version documents (with their modules); shared components and utilities live elsewhere under `src/` | Critical | 2 | `src/app/` holds only the route files, the home page's own view model beside it, and Tailwind's single global entry point (kept on refusal); the `components/` folder inside it is gone. |
| S3 | Static files in `public/`: the scaffold's `app/favicon.ico`, `app/icon.*` and `app/apple-icon.*` move to `public/`, and the root layout's `metadata.icons` still emits the icon link | Critical | 2 | `favicon.ico` stays in `public/`; `icons: { icon: "/favicon.ico" }` was added to the root layout's metadata (it lives in `src/core/crosscutting/seo/layout.ts`), and both exported pages now emit the icon link, which the base branch didn't. |
| S4 | Components placed by importer: inside its parent's folder for one component of one page, `src/components/<page>/` for one page, `src/components/shared/` for more than one page, moved up when a new importer appears; `shared/`, never `global/` | Critical | 2 | `HomeBanner` (home page only) in `src/components/homepage/`, `ThemeToggle` (root layout, every page) in `src/components/shared/`. |
| S5 | Depth and one folder per component: at most 4 folders deep under `src/components/` (and `shared/`); every file lives in a folder named after it with its stylesheet beside; helpers beside their component; no loose files and no styles folder under a page or component | Critical | 2 | One folder per component, named after it, two folders deep; no loose files under `src/components/`. |
| S6 | Style files in three places only: the component's folder, a module beside the route file it styles, or `src/styles/`; no stylesheet folder inside a page folder, no loose stylesheet in a page folder, no pooled stylesheet in `shared/` | Critical | n/a | CSS Modules declined. |
| S7 | `globals.css` scope: no classes (only `:root` tokens, reset, typography and element defaults), imported once at the top of the root layout, split with `@import` if it grows long | Critical | n/a | CSS Modules declined. |
| S8 | `src/styles/` modules: all `*.module.css`, named for what they style, imported through `@/`; shared, page-level and heavy modules in their roles; heavy ones imported only where used | Major | n/a | CSS Modules declined. |
| S9 | Imports: components imported through the `@/` alias to their own file, never through a barrel `index.ts`, with no new `../../` traversals | Critical | 2 | Every moved component and helper is imported through `@/` to its own file; no barrel; no new `../` traversals (the existing `../di` in the root layout is untouched). |
| S10 | Data colocation: single-use hardcoded data stays with its component, page or function; only data shared across callers is extracted to the matching `lib/` scope (`src/lib/`, `src/shared/lib/`, `src/server/lib/`) | Major | 2 | `HomeBanner`'s hardcoded layer list stays inside it; `src/data/message.json` belongs to the `src/core/` layers and stays. |
| S11 | Code placed by scope: custom hooks (and only hooks) in `src/hooks/`, stateless client utilities in `src/lib/`, client types in `src/types/` (TypeScript projects), both-safe code in `src/shared/`, server-only code in `src/server/` | Major | 2 | `theme.ts`, used by the server root layout (`themeInitScript`) and the client `ThemeToggle`, moved to `src/shared/lib/`; no hooks or types to place. |
| S12 | API routes vs Server Actions: `route.ts` under `src/app/api/` for external callers and HTTP contracts; `"use server"` actions under `src/server/actions/` for UI mutations; both thin, delegating logic to `src/server/lib/` | Critical | n/a | No endpoints or Server Actions. |
| S13 | Tests layout, when the project has tests and they were reconfigured: `tests/unit` and `tests/integration` (Vitest, `*.test.ts(x)`), `tests/e2e` (Playwright, `*.spec.ts`), `tests/helpers` (fixtures and setup, no tests); unit and integration mirror the `src/` path; imports use `@/` and `@tests/` | Critical | n/a | Tests kept colocated. |
| S14 | Pages Router by version: Next 13.4+ moves routes to `src/app/` route by route, checking each still works; before 13.4 keeps routes in `pages/`, creates no `app/` and puts new routes in `pages/` | Critical | n/a | Already on the App Router. |
| S15 | The app still works: `npm run build` passes, the routes render and no import is left broken | Critical | 2 | `tsc --noEmit`, `npm test` (10 suites, 33 tests) and `npm run build` with the export check (3 pages, 5 files) pass. Both static exports, served side by side, return the same `/`, `/404.html`, `robots.txt`, `sitemap.xml` and favicon, with the same title, text and stylesheet; the screenshots of the home page match. |
| S16 | Styles fit the kept system when CSS Modules are declined: component styling stays with the component and global tokens in the project's existing single entry point; no CSS Modules, no conversion and no second styling system are introduced | Major | 2 | Tailwind 4, `postcss.config.mjs` and `src/app/globals.css` (the single global entry point) are unchanged; component styling stays in each component's classes; no CSS Module and no second styling system. |
| S17 | Typing fits the kept method when TypeScript is declined: no file converted, no `tsconfig.json`, no `.ts`/`.tsx` file and no `types/` folder added; existing type definitions (JSDoc, PropTypes, Flow) stay where they are; the other rules are applied with the project's `.js`/`.jsx` extensions and the `@/` alias set in `jsconfig.json` | Major | n/a | The project already uses TypeScript. |
| S18 | Folders the skill doesn't define left alone: global-state folders (store, context, providers, slices, selectors) and their types stay where the project has them, with their files unmoved and unrenamed; nothing is merged into `hooks/`, `lib/` or `types/`; only the imports that other moves broke are updated | Critical | 1 | `src/core/`, `src/di.ts` and `src/data/` stay where they are, unmoved and unrenamed, and are listed under "Left alone". Gap: the agent edited a file inside `src/core/` beyond an import fix, adding the `icons` metadata to `src/core/crosscutting/seo/layout.ts`. |

Structure total: 21/22 - Partly met

#### Evaluation total

Evaluation total: 40/42 - Partly met (Configuration 19/20 + Structure 21/22)

### Notes

Observations to improve the prompt:

- **Tests moving with their sources on refusal (C7):** the agent decided in its plan, before asking, that a declined test reconfiguration still lets each colocated test follow its source file, and it offered that as the "keep" option. The skill says to keep the test location on refusal; say whether a colocated test follows its moved source or stays (and so needs only its import fixed).
- **Editing folders the skill doesn't define (S18):** to add `metadata.icons` it edited the metadata object in `src/core/crosscutting/seo/layout.ts`, which the root layout imports. The skill could say that when the metadata lives outside `src/app/`, the icon is added in the root layout (for example by spreading the imported object) rather than inside the undefined folder.

Evidence in `assets/`:

- `tree-before-after.png`: the base branch's files beside the result's, each marked from `git diff -M --name-status` (moved, moved + edited, new, edited, removed), without the installed skill.
- `project-structure-decisions.md`: the decisions file the run left, copied before the worktree is removed.

Other observations:

- The two questions came in one question-tool call with two tabs; both answers were typed as custom text ("Keep Tailwind." and "Keep the tests as they are.") and submitted together, 35 s after the questions appeared.
- It read `testing-setup.md` before asking, which is allowed: the project has tests.
- It ran `npm run build` several times in parallel and hit Next's build lock; it waited for the running build and succeeded on a later try (about 1 minute lost).
- It also updated the README's folder tree to the new layout, which the skill doesn't ask for.
- It staged the moves with `git mv`; it committed nothing.
- **Agent switched before the run:** this test was set up for Antigravity CLI v1.5.25 with Gemini 4 Hydrogen (High). Its first message failed at 10:40 with "Individual quota reached" (the account's weekly Gemini quota was at 0%, resetting 2026-12-12 22:08 UTC), before any model call. The tester switched scenario F to OpenCode with DeepSeek V4.1 Flash Free; the worktree and branch were renamed to this test ID with `git worktree move` and `git branch -m`, untouched since the baseline.
