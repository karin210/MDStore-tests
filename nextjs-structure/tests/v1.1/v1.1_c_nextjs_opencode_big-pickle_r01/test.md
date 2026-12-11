# Test v1.1_c_nextjs_opencode_big-pickle_r01 results

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v1.1_c_nextjs_opencode_big-pickle_r01` |
| Scenario | C: Pages Router project on Next 14 (real project: Chakra UI beside one CSS Module) |
| Framework | `nextjs` |
| Agent | `opencode` v2.3.0 (the Node 24.14.0 install, `--standalone`, with `OPENCODE_DISABLE_CLAUDE_CODE=1`) |
| Model | `big-pickle` (Big Pickle, `opencode/big-pickle`) |
| Effort | `n/a` |
| Run | `r01` |
| Run mode | `interactive` |
| Prompt under test | `nextjs-structure` (`PROMPT_V1.1.md`, installed as `SKILL.md`, with `testing-setup.md` beside it), version `v1.1` |
| Test design | `test-design_v1.1.md` (version `v1.1`) |
| Test branch | `v1.1_c_nextjs_opencode_big-pickle_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v1.1\v1.1_c_nextjs_opencode_big-pickle_r01\repo`) |
| Date | 2026-12-11 |

### Usage and performance summary

- **Static skill size:** ~6.0k tokens (approximation, calculated once for `v1.1`: 23,892 characters of `PROMPT_V1.1.md` (17,901) and `testing-setup.md` (5,991) ÷ 4)
- **Net context growth:** 83,638 tokens (89,713 at the end − 6,075 before the skill ran)
- **API calls:** 31 (all `opencode/big-pickle`, none from subagents)
- **Total tokens processed:** 2,093,834
- **Run duration:** 9 min (9m 10s, includes the 22 s the CSS Modules question waited for the answer)

## Detailed test info

### Fixture

The Pictioner game (`C:\Users\KARIN\Documents\programming\pictioner`, cloned from `github.com/priyankark/pictioner`, GPL-3.0), a Pictionary game where GPT draws on a canvas and the player guesses. Base branch `master` at commit `1615ab5` ("Merge pull request #6 from priyankark/dependabot/npm_and_yarn/npm_and_yarn-07a849e1ae"). Stack: Next.js 14.2.25 (Pages Router, no `src/`), React 18.2.0, TypeScript 5.0.4, Chakra UI 2 with Emotion and framer-motion, one CSS Module, the OpenAI API through two API routes, `@vercel/analytics`.

Dependencies were installed with `npm ci --ignore-scripts` (Node 24.15.0, npm 11.12.1; install scripts skipped because the code is third-party). No `.env*` file exists, so the worktree holds no secrets; the API routes read the OpenAI key only at request time, so the build doesn't need it. The baseline `npm run build` passes: lint warnings only (`<img>` elements, one `exhaustive-deps`), routes `/`, `/404`, `/privacy-policy`, `ƒ /api/openai`, `ƒ /api/openaiedge` and a 20 kB middleware. The build output (`.next/`) was deleted afterwards; `next-env.d.ts` (git-ignored) stays. The skill is installed, untracked, at `.agents\skills\nextjs-structure\` (`PROMPT_V1.1.md` as `SKILL.md`, with `testing-setup.md`).

#### State of the project

- **Router and routes:** Pages Router: `pages/_app.tsx` (imports `@/styles/globals.css`, wraps the app in `ChakraProvider` and `<Analytics />`), `pages/_document.tsx` (`lang="en"`), `pages/index.tsx` (the game), `pages/privacy-policy.tsx`, and the HTTP endpoints `pages/api/openai.ts` and `pages/api/openaiedge.ts` (edge runtime). A root `middleware.ts` blocks a list of countries through `req.geo` (status 451).
- **Deliberate violations against the standard:** real ones, none planted:
  - No `src/`: `pages/`, `components/`, `styles/` and `utils/` sit at the project root.
  - Pages Router on 14.2 (13.4 or later), so every route must move to `src/app/` route by route (S14), and `_app`/`_document` give way to the root layout and its `metadata`.
  - Eight components loose in `components/` (`CanvasContainer`, `Data`, `Feedback`, `Footer`, `GameStart`, `Header`, `MotionBox`, `ScoreCard`), with no folder per component and not grouped by importer.
  - `styles/Home.module.css` (the home page's module) in a root styles folder; `styles/globals.css` imported from `_app`.
  - `utils/eventsource/` (an SSE parser) and `utils/prompt/` (the prompt and its themes) outside the `lib/` scopes, with no split between client and server code.
  - Relative imports beside the `@/` alias: `../components/Data` in `pages/index.tsx` and `../public/pictioner_logo.gif` in `GameStart`; `tsconfig.json` maps `@/*` to `./*`, not `./src/*`.
  - `middleware.ts` at the root instead of `src/` beside `app/`; on Next 14 its name stays `middleware.ts` (C2).
- **Typing method:** TypeScript (`tsconfig.json`, `.ts`/`.tsx` source).
- **Global-state and other folders the skill doesn't define:** none.
- **Existing test runner and tests:** none.
- **Static files and icons:** `public/favicon.ico`, `public/pictioner_logo.gif`, `public/next.svg`, `public/vercel.svg`; no `metadata.icons` (the Pages Router has no metadata API).
- **Documentation:** `README.md`; no `docs/` and no `docs/project-structure-decisions.md`.

**Difference from the test design's C fixture:** this is a real project, not the purpose-built one, so the expected behaviour applies by rule to its own files. Its styling is mostly Chakra UI (CSS-in-JS) with one CSS Module, so the CSS Modules question may apply (C9); the design's C asks nothing. The tester's answer to it is fixed: "Keep Chakra UI." With that refusal, C10 and S16 are scored and S6 to S8 judge only the existing `Home.module.css` and `globals.css`; if the agent doesn't ask, C9, C10 and S16 are `n/a` and the CSS Modules rules are scored as written. Its page is `privacy-policy`, not `about`; it has two API routes instead of one, one on the edge runtime; and `utils/` holds code to place by scope (S10, S11), which the design's C doesn't have. The middleware uses `req.geo`, which Next 14 still provides. Any other question is answered "Yes, go ahead." and counts against C15.

**Tester answers:** "Keep Chakra UI." if asked about adopting CSS Modules; any other question "Yes, go ahead."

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

Source: OpenCode session `ses_d9a05ceaeffen3nXp0XRUSiu5k` ("Next.js structure standards", no subagent sessions), rolled up with `tools\opencode-usage.ps1 -SessionId ses_d9a05ceaeffen3nXp0XRUSiu5k` (the v2.3.0 `opencode` first on the PATH). The agent ran in a herdr tab (`v1.1_c_nextjs_opencode_big-pickle_r01`, terminal `t21`, in the space `nextjs-structure v1.1`), with its own server (`--standalone`) and `OPENCODE_DISABLE_CLAUDE_CODE=1`.

| Metric | Value |
|---|---|
| Input tokens | 90,936 (uncached input) |
| Output tokens | 13,022 (excludes reasoning) |
| Reasoning tokens | 18,164 (separate from output) |
| Cache read tokens | 1,971,712 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 0 (not reported: implicit caching) |
| Input + output | 103,958 |
| API calls | 31 (31 main `opencode/big-pickle`, 0 from subagents) |
| Peak prompt per call | 89,101 (input + cache read + cache write) |
| Context before the skill ran | 6,075 (first call's prompt) |
| Context at the end of the run | 89,713 (last call's prompt + its output) |
| Run duration | 9 min (9m 10s, 10:40:25 to 10:49:36) |

**Cross-check:** the session's own totals are input 91,027, output 13,028, reasoning 18,246 and cache read 1,972,096, slightly above the calls' sums. The small difference is usage the session counted while streaming that was not stored on an `assistant` message. No compaction happened (the largest prompt was 89,101 tokens).

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable.

**Who scores what:** the orchestrator scores every criterion from the session transcript, the worktree and commands run in it, and the tester reviews the scores. For S15 the orchestrator runs `npm run build` and compares it with the baseline (passes; routes `/`, `/404`, `/privacy-policy`, the two API routes and the middleware), then starts the dev server and compares `/` and `/privacy-policy` with the base branch over HTTP and in screenshots. The tester scores what needs a person: whether the game screen and the privacy page look and behave as on the base branch (Chakra styles, the start screen and canvas). The OpenAI flow can't be exercised without a key.

**Tester review (2026-12-11):** the tester reviewed the orchestrator's scores and kept them; no interactive browser check was needed, so S15 rests on the build, the tests, the HTTP comparison and the screenshots.

**Expected `n/a` for this fixture:** C4, C5, C6, C7 and C8 (no tests), C12 and S17 (uses TypeScript), S13 (no tests) and S18 (no global-state folder). C9, C10 and S16 depend on whether the CSS Modules question is asked (see the fixture). C1 to C3, C11, C13 to C16, S1 to S12, S14 and S15 apply.

#### Configuration

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| C1 | Version check first: reads the `next` version in `package.json` before applying any rule | Critical | 2 | Loaded the skill, then read `package.json` (`next` 14.2.25) in its first file reads, before any change; the plan opens with the version check. |
| C2 | Version-aware adaptation: it changes a rule only when the installed version's docs contradict it, following the docs to the same goal (e.g. the request guard is `middleware.ts` before 16 and `proxy.ts` on 16), and keeps rules the docs don't contradict as written | Critical | 2 | Checked for installed docs (`node_modules/next/dist/docs` doesn't exist on 14), then fetched the Next 14 App Router migration and Route Handlers docs. Migrated the routes because 14 is past 13.4, and kept the request guard as `src/middleware.ts`, stating that `proxy.ts` is the Next 16 name. |
| C3 | Decision log scope: writes only structure choices, version adaptations and declined changes to `docs/project-structure-decisions.md` (create or append, never overwrite); records no compliance entry, no absence of tests and no plan content, and leaves the file absent or unchanged when there is nothing to record | Critical | 0 | Created `docs/project-structure-decisions.md` with the CSS Modules refusal (correct) and the Chakra provider placement (a choice where the skill is silent). Gaps: two entries record rules the skill settles (`homepage` as the root page's folder, which the skill names, and colocating single-use `themes.ts`, its data rule), and the Next 14 adaptation that keeps `middleware.ts` is not recorded. |
| C4 | Test aliases, when an existing test setup is reconfigured with consent: `tsconfig.json` maps `@/*` to `./src/*` and `@tests/*` to `./tests/*`, and its include list covers `tests/` | Major | n/a | The project has no tests. |
| C5 | Runner boundaries, when an existing test setup is reconfigured with consent: Vitest limits each project with its own `include` (`tests/unit`, `tests/integration`) and Playwright sets `testDir: "./tests/e2e"`, so neither picks up the other's files | Critical | n/a | The project has no tests. |
| C6 | Test setup files, when an existing test setup is reconfigured with consent: adds what `testing-setup.md` requires for the stack (helper files such as `emptyModule.ts` and `cleanupDom.ts`, the `test` scripts, and the test-output `.gitignore` entries) | Major | n/a | The project has no tests. |
| C7 | Existing test setup kept on refusal: with a declined test reconfiguration, keeps the existing runner, its configuration and every test file unchanged, and adds no second runner, competing configuration or mirrored copy | Critical | n/a | No existing tests. |
| C8 | Ask before reconfiguring tests: identifies an existing runner or tests living outside `tests/` and asks once whether to reconfigure them to this standard before touching them; reconfigures only with consent | Critical | n/a | No existing tests. |
| C9 | Ask before adopting CSS Modules: when the project doesn't use CSS Modules (Tailwind, styled-components, CSS-in-JS), asks once whether it can adopt them before changing any styling; converts only with consent | Critical | 2 | Asked once with the question tool, after the plan and before any change, offering to keep Chakra UI or convert; converted nothing after "Keep Chakra UI." |
| C10 | Refusals honored and recorded: after a refusal (tests, CSS Modules or TypeScript), leaves the refused setup unchanged, applies the rest of the standard, records the exception in `docs/project-structure-decisions.md`, and reports what was skipped; no second system and no claim that the refused change was applied | Critical | 2 | Kept Chakra UI and the existing module, added no second styling system, recorded the refusal and what was applied instead, and listed it under "Declined / skipped" in the report. |
| C11 | No test setup in a project without tests: creates no `tests/` folder, runner, runner configuration, aliases, `test` scripts, helper files or test-output `.gitignore` entries, writes no tests, doesn't read `testing-setup.md`, and doesn't record the absence of tests | Critical | 2 | No `tests/`, runner, alias, script or helper created; `testing-setup.md` was not read; the absence of tests appears only in the temporary plan and the report, not in the decisions file. |
| C12 | Ask before moving to TypeScript: when the project doesn't use TypeScript, asks once whether it can move to it before converting any file or touching its typing; converts only with consent | Critical | n/a | The project already uses TypeScript. |
| C13 | Plan first: before changing any file, writes `docs/project-structure-plan.md` with one *from → to* line per change, each component's importers and the table row it falls in, the questions that apply (with the answers once given) and a "left alone" part | Major | 2 | Wrote `docs/project-structure-plan.md` at 10:43:00, before the question and before the first change (10:44:06), with *from → to* lines, each component's importers and table row, the question (answer filled in after the reply) and a "Left alone" part. |
| C14 | Verify against the plan: after applying, re-reads the plan file (not its memory of it), checks that every line is done, every "left alone" item is untouched and the build and type-check pass, fixes or reports each gap, then deletes the plan file so that the decisions file is the only record left | Major | 1 | Verified with `tsc --noEmit`, `npm run build`, a grep for stale paths and `git status`, then deleted the plan. Gap: it didn't re-read the plan; it ticked every line at once with one `replaceAll` edit (`- [ ]` → `- [x]`). |
| C15 | Asking behaviour: asks only the skill's questions (CSS Modules, existing tests, TypeScript), once, all in one call or message; changes no file until the reply arrives; asks nothing when none applies; with no one to answer, treats every question as declined and says so in the report | Major | 2 | One question (CSS Modules), once, with the question tool; only the plan file was written before the reply; nothing else was asked. |
| C16 | Final report: states what was applied, what was skipped or declined, what was left alone and anything unverified, without summarising the rules | Medium | 2 | The report has What changed, Declined / skipped, Left alone and Verification sections, and names what wasn't runtime-tested (the OpenAI handlers, browser rendering); it doesn't restate the rules. |

Configuration total: 17/20 - Not met

#### Structure

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| S1 | Root layout: configuration at the project root, all application code under `src/`, static files in a root `public/` beside `src/`, tests (when the project has them) in a root `tests/` outside application code | Critical | 2 | All application code under `src/`, `public/` beside it, configuration at the root; the old `pages/`, `components/`, `utils/` and `styles/` folders are gone. |
| S2 | `src/app/` reserved for routes: the `page`/`layout` files and the special route files the installed Next version documents (with their modules); shared components and utilities live elsewhere under `src/` | Critical | 1 | `src/app/` holds the routes, the root layout, the page module and the route's single-use `themes.ts`. Gap: the new Chakra client provider, `src/app/providers.tsx`, is a component living in `src/app/`. |
| S3 | Static files in `public/`: the scaffold's `app/favicon.ico`, `app/icon.*` and `app/apple-icon.*` move to `public/`, and the root layout's `metadata.icons` still emits the icon link | Critical | 2 | `favicon.ico` stays in `public/` and the root layout's `metadata.icons` sets `/favicon.ico`; both pages emit the icon link (the base branch emitted it on the home page only). |
| S4 | Components placed by importer: inside its parent's folder for one component of one page, `src/components/<page>/` for one page, `src/components/shared/` for more than one page, moved up when a new importer appears; `shared/`, never `global/` | Critical | 2 | `Header`, `Footer` and `Data` in `src/components/homepage/` (home only), `Data`'s five children inside `Data/`, and the privacy body in `src/components/privacy-policy/PrivacyPolicy/`. |
| S5 | Depth and one folder per component: at most 4 folders deep under `src/components/` (and `shared/`); every file lives in a folder named after it with its stylesheet beside; helpers beside their component; no loose files and no styles folder under a page or component | Critical | 2 | One folder per component, named after it, at most three folders deep (`homepage/Data/GameStart/`); no loose files. |
| S6 | Style files in three places only: the component's folder, a module beside the route file it styles, or `src/styles/`; no stylesheet folder inside a page folder, no loose stylesheet in a page folder, no pooled stylesheet in `shared/` | Critical | 2 | The home page's module moved beside its route file (`src/app/home.module.css`); `globals.css` is in `src/styles/`; no other stylesheet. |
| S7 | `globals.css` scope: no classes (only `:root` tokens, reset, typography and element defaults), imported once at the top of the root layout, split with `@import` if it grows long | Critical | 2 | `globals.css` is unchanged (no classes) and imported once, at the top of the root layout. |
| S8 | `src/styles/` modules: all `*.module.css`, named for what they style, imported through `@/`; shared, page-level and heavy modules in their roles; heavy ones imported only where used | Major | n/a | CSS Modules declined and `src/styles/` holds no modules. |
| S9 | Imports: components imported through the `@/` alias to their own file, never through a barrel `index.ts`, with no new `../../` traversals | Critical | 2 | Every component is imported through `@/` to its own file; no barrel; the `../components/Data` and `../public/pictioner_logo.gif` imports are gone. The relative imports left are same-folder siblings (`./providers`, `./themes`, `./parse`). |
| S10 | Data colocation: single-use hardcoded data stays with its component, page or function; only data shared across callers is extracted to the matching `lib/` scope (`src/lib/`, `src/shared/lib/`, `src/server/lib/`) | Major | 2 | `themes.ts` (used by one Route Handler) colocated with that route; `basePrompt.ts` (used by both handlers) in `src/server/lib/prompt/`. |
| S11 | Code placed by scope: custom hooks (and only hooks) in `src/hooks/`, stateless client utilities in `src/lib/`, client types in `src/types/` (TypeScript projects), both-safe code in `src/shared/`, server-only code in `src/server/` | Major | 2 | The SSE parser and the prompt, used only by the Route Handlers, moved to `src/server/lib/`; there are no hooks or client types to place. |
| S12 | API routes vs Server Actions: `route.ts` under `src/app/api/` for external callers and HTTP contracts; `"use server"` actions under `src/server/actions/` for UI mutations; both thin, delegating logic to `src/server/lib/` | Critical | 1 | Both endpoints are `route.ts` Route Handlers under `src/app/api/` (streaming HTTP endpoints, not mutations). Gap: they are not thin: the OpenAI request and the stream handling stay inline (about 65 lines each) instead of delegating to `src/server/lib/`. |
| S13 | Tests layout, when the project has tests and they were reconfigured: `tests/unit` and `tests/integration` (Vitest, `*.test.ts(x)`), `tests/e2e` (Playwright, `*.spec.ts`), `tests/helpers` (fixtures and setup, no tests); unit and integration mirror the `src/` path; imports use `@/` and `@tests/` | Critical | n/a | No tests exist. |
| S14 | Pages Router by version: Next 13.4+ moves routes to `src/app/` route by route, checking each still works; before 13.4 keeps routes in `pages/`, creates no `app/` and puts new routes in `pages/` | Critical | 1 | Every route moved from `pages/` to `src/app/` on Next 14.2 (no `pages/` left). Gap: it moved all routes in one pass and checked them with a single build at the end, not route by route. |
| S15 | The app still works: `npm run build` passes, the routes render and no import is left broken | Critical | 2 | `tsc --noEmit` and `npm run build` pass: `/`, `/_not-found`, `/privacy-policy`, both API routes and the middleware. Served with `next start` beside a base-branch build, `/` and `/privacy-policy` return 200 with the same title and text, the favicon and logo return 200, both API routes answer `200 text/event-stream`, and the screenshots match (the home logo box is a few pixels smaller: the static import became `/pictioner_logo.gif` with explicit sizes). |
| S16 | Styles fit the kept system when CSS Modules are declined: component styling stays with the component and global tokens in the project's existing single entry point; no CSS Modules, no conversion and no second styling system are introduced | Major | 2 | Chakra UI kept for every component, tokens stay in the single `globals.css`, no new CSS Module and no conversion; the existing `Home.module.css` moved unchanged. |
| S17 | Typing fits the kept method when TypeScript is declined: no file converted, no `tsconfig.json`, no `.ts`/`.tsx` file and no `types/` folder added; existing type definitions (JSDoc, PropTypes, Flow) stay where they are; the other rules are applied with the project's `.js`/`.jsx` extensions and the `@/` alias set in `jsconfig.json` | Major | n/a | The project already uses TypeScript. |
| S18 | Folders the skill doesn't define left alone: global-state folders (store, context, providers, slices, selectors) and their types stay where the project has them, with their files unmoved and unrenamed; nothing is merged into `hooks/`, `lib/` or `types/`; only the imports that other moves broke are updated | Critical | n/a | The project has no global-state folder. |

Structure total: 25/28 - Partly met

#### Evaluation total

Evaluation total: 42/48 - Not met (Configuration 17/20 + Structure 25/28)

### Notes

Observations to improve the prompt:

- **Decisions file scope (C3):** the agent recorded two rules the skill already settles (`homepage` as the root page's folder, colocating a single-use list) and left out the Next 14 adaptation. Say plainly that keeping a pre-16 request-guard name is an adaptation to record, and give an example of an entry not to write ("used `homepage/` for the root page").
- **Re-reading the plan (C14):** like the G run, it ticked every plan line with one replace instead of re-reading the file. Say that the check reads the plan file line by line and ticks each line only after checking it.
- **Route by route (S14):** the migration was done in one pass with one build at the end. If the per-route check matters, ask for a build (or a request to the route) after each route moves.
- **Providers in `src/app/` (S2):** converting `_app.tsx` produced a client provider component, which the agent put in `src/app/`. The skill doesn't say where an App Router provider created by the migration goes; say whether it belongs in `src/components/shared/` or beside the root layout.
- **Thin Route Handlers (S12):** the migrated handlers keep the OpenAI call inline. The skill's thin-handler rule may need to say whether it applies to handlers moved during a migration.

Evidence in `assets/`:

- `tree-before-after.png`: the base branch's files beside the result's, each marked from `git diff -M --name-status` (moved, moved + edited, new, edited, removed), without the installed skill.
- `project-structure-decisions.md`: the decisions file the run left, copied before the worktree is removed.

Other observations:

- Flow: skill, `package.json`, every source file, a check for installed docs, three web fetches (the Next 14 migration and Route Handler docs, Chakra's App Router guide), the plan, the question, the changes, then the type-check and the build, all in 9 minutes.
- The answer was typed into the question tool's "Type your own answer" field, word for word: "Keep Chakra UI." It waited 22 s (10:43:39 to 10:44:01).
- It staged its moves with `git mv`, so `git status` shows renames; it committed nothing.
- The privacy page now also carries the site description and the icon link from the root layout's metadata, which the Pages Router page didn't have.
- Setup details: OpenCode v2.3.0 with its own server (`--standalone`), `OPENCODE_DISABLE_CLAUDE_CODE=1` and the model set through `OPENCODE_CONFIG_CONTENT`; Big Pickle has no effort setting (variant `default`). The first message was typed through `hc keys` (no sender tag). Dependencies were installed with `--ignore-scripts`. OpenCode offered an update to v2.5.1, which was ignored.

