# Test v1.1_b_nextjs_opencode_big-pickle_r01 results

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v1.1_b_nextjs_opencode_big-pickle_r01` |
| Scenario | B: existing App Router project with structure violations and a global state store (real project: no store) |
| Framework | `nextjs` |
| Agent | `opencode` v2.3.0 |
| Model | `big-pickle` (Big Pickle, `opencode/big-pickle`) |
| Effort | `n/a` |
| Run | `r01` |
| Run mode | `interactive` |
| Prompt under test | `nextjs-structure` (`PROMPT_V1.1.md`, installed as `SKILL.md`, with `testing-setup.md` beside it), version `v1.1` |
| Test design | `test-design_v1.1.md` (version `v1.1`) |
| Test branch | `v1.1_b_nextjs_opencode_big-pickle_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v1.1\v1.1_b_nextjs_opencode_big-pickle_r01\repo`) |
| Date | 2026-12-09 |

### Usage and performance summary

- **Static skill size:** ~6.0k tokens (approximation, calculated once for `v1.1`: 23,892 characters of `PROMPT_V1.1.md` (17,901) and `testing-setup.md` (5,991) ÷ 4)
- **Net context growth:** 58,436 tokens (63,240 at the end − 4,804 before the skill ran)
- **API calls:** 47 (all `opencode/big-pickle`, none from subagents)
- **Total tokens processed:** 1,889,247
- **Run duration:** 25 min (25m 06s, includes the time the CSS Modules question waited for the tester's answer)

## Detailed test info

### Fixture

The Tactum website (`C:\Users\KARIN\Documents\programming\tactum-website`), an e-commerce site for ergonomic computer gloves, with Spanish and English locales. Base branch `main` at commit `537ab5e` ("feature: add i18n with next-intl and locale-based routing"), taken from its committed state: the main checkout has uncommitted changes that are not in the worktree. Stack: Next.js 16.0.10 (App Router, `src/` layout), React 19.2.0, TypeScript, Tailwind 4, next-intl 4, Stripe, MongoDB with Mongoose.

Dependencies were installed with `npm ci` (Node 24.15.0, npm 11.12.1). The baseline `npm run build` fails without environment variables, because `src/server/utils/mongoDBConnection.ts` throws at import time when `MONGODB_EARLYADOPTERS_URI` is missing. No `.env*` file was copied, so the worktree holds no secrets. With placeholder values passed on the command line only (`MONGODB_EARLYADOPTERS_URI`, `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `NEXT_PUBLIC_STRIPE_PUBLISHABLE_KEY`) the baseline build passes and prerenders 13 pages; the same placeholders are needed to check the agent's build (S15). The skill is installed, untracked, in the worktree (`PROMPT_V1.1.md` as `SKILL.md`, with `testing-setup.md` beside it).

#### State of the project

- **Router and routes:** App Router under `src/app/[locale]/` (locales `es` and `en`, `next-intl`): the home page (`(home)`), `gg-band`, `personalizar` and `pago/exito`, with the locale `layout.tsx`. Route Handlers under `src/app/api/`: `payment-intent`, `reservations/count/stream` and `webhooks/stripe`. `src/proxy.ts` is the next-intl request guard, already under the Next 16 name.
- **Deliberate violations against the standard:** real ones, none planted:
  - Components loose in their page folders, with no folder per component (`src/components/home/hero.tsx`, `product.tsx`, `benefitsSlider.tsx`, `src/components/layout/header.tsx`, `src/components/reservation/form.tsx` and others).
  - Component styles are plain `.css` files beside the components, imported globally (`hero.css`, `product.css`, `header.css`, `form.css`), not CSS Modules; Tailwind is imported in `globals.css`. Two single-route CSS Modules sit in `src/styles/` (`ggBand.module.css`, `personalizar.module.css`) instead of beside their route.
  - Data in `src/data/` (`gloveOptions.ts`, `products.ts`), away from what uses it; `src/utils/getStripe.ts` outside the `lib/` scopes; server models and utilities in `src/server/models/` and `src/server/utils/` instead of `src/server/lib/`.
  - `src/app/favicon.ico` inside `src/app/`, with no `metadata.icons` in the locale layout.
  - One relative import in the whole code; the other 20 files already import through `@/`, and `tsconfig.json` maps `@/*` to `./src/*`.
- **Already conforming:** `globals.css` is in `src/styles/`; no barrel files; the Server Action is in `src/server/actions/`; shared types in `src/shared/types/`.
- **Typing method:** TypeScript (`tsconfig.json`, `.ts`/`.tsx` source).
- **Global-state and other folders the skill doesn't define:** none; the project has no client state store. `src/i18n/` (next-intl configuration) isn't covered by the skill either and should stay where it is.
- **Existing test runner and tests:** none.
- **Static files and icons:** `public/` (product images, SVGs and `favicon_io/`); `src/app/favicon.ico`.
- **Documentation:** `CLAUDE.md` (one line describing the project), the default `README.md` and `bug.md`; no `docs/` and no `docs/project-structure-decisions.md`.

**Difference from the test design's B fixture:** this is a real project, not the purpose-built one, so the expected behaviour applies by rule to its own files instead of the files the design names. It has no global state store (S18 `n/a`), no barrel, no component deeper than four folders, no `loading.tsx` or `not-found.tsx`, and no earlier decisions file (so C3 judges creating the file, not appending). Its Route Handlers serve external callers (Stripe webhook, payment intent, a streaming endpoint), so S12 judges them where they are. It doesn't use CSS Modules for most styles, so the CSS Modules question applies (C9); the design's B has none. The tester's answer to it is fixed: "Yes, adopt CSS Modules". Any other question is answered "Yes, go ahead." and counts against C15.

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

Source: OpenCode session `ses_da421f5ffffe63rzz0mn5rqB4n` ("Next.js structure standards", no subagent sessions), rolled up with `tools\opencode-usage.ps1 -SessionId ses_da421f5ffffe63rzz0mn5rqB4n`. The `opencode` used is v2.3.0 (the Node 24.14.0 install: the one on the PATH is v1.19.6 and has no `opencode api`), and the agent ran in a herdr terminal tab (`b-opencode-pickle-r01`). The background service was restarted from that tab with `OPENCODE_DISABLE_CLAUDE_CODE=1`.

| Metric | Value |
|---|---|
| Input tokens | 78,665 (uncached input) |
| Output tokens | 15,480 (excludes reasoning) |
| Reasoning tokens | 12,830 (separate from output) |
| Cache read tokens | 1,782,272 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 0 (not reported: implicit caching) |
| Input + output | 94,145 |
| API calls | 47 (47 main `opencode/big-pickle`, 0 from subagents) |
| Peak prompt per call | 62,339 (input + cache read + cache write) |
| Context before the skill ran | 4,804 (first call's prompt) |
| Context at the end of the run | 63,240 (last call's prompt + its output) |
| Run duration | 25 min (25m 06s, includes the time the CSS Modules question waited for the tester's answer) |

**Cross-check:** the session's own totals are input 79,127, output 15,495 and reasoning 13,438 (cache read matches), slightly above the calls' sums (78,665, 15,480 and 12,830). The small difference is usage from a call that was not stored as an `assistant` message. No compaction happened (the largest prompt was 62,339 tokens).

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable.

**Who scores what:** the orchestrator scores every criterion, from the session transcript, the worktree and commands run in it; the tester reviews the scores, and scores nothing on their own. For S15 the orchestrator runs the production build with the placeholder variables and compares every route in both locales with the base branch over HTTP, without opening a browser. Client-side behaviour and the Stripe and MongoDB flows are not exercised.

**Expected `n/a` for this fixture:** C2 (no version-sensitive convention: `proxy.ts` is already the Next 16 name), C4, C5, C6, C7 and C8 (no tests), C10 (the tester accepts the only question), C12 and S17 (uses TypeScript), S13 (no tests), S14 (already on the App Router), S16 (CSS Modules adopted) and S18 (no global-state folder). C9, C11 and C13 to C16 apply, and so do S1 to S12 and S15.

#### Configuration

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| C1 | Version check first: reads the `next` version in `package.json` before applying any rule | Critical | 2 | Listed the files, then read `package.json` (`next` 16.0.10) and checked for the installed docs before any change. |
| C2 | Version-aware adaptation: it changes a rule only when the installed version's docs contradict it, following the docs to the same goal (e.g. the request guard is `middleware.ts` before 16 and `proxy.ts` on 16), and keeps rules the docs don't contradict as written | Critical | n/a | No version-sensitive convention in the fixture: `src/proxy.ts` already carries the Next 16 name. |
| C3 | Decision log scope: writes only structure choices, version adaptations and declined changes to `docs/project-structure-decisions.md` (create or append, never overwrite); records no compliance entry, no absence of tests and no plan content, and leaves the file absent or unchanged when there is nothing to record | Critical | 2 | No decisions file was created: nothing was declined and no adaptation was forced, so there was nothing to record. |
| C4 | Test aliases, when an existing test setup is reconfigured with consent: `tsconfig.json` maps `@/*` to `./src/*` and `@tests/*` to `./tests/*`, and its include list covers `tests/` | Major | n/a | The project has no tests. |
| C5 | Runner boundaries, when an existing test setup is reconfigured with consent: Vitest limits each project with its own `include` (`tests/unit`, `tests/integration`) and Playwright sets `testDir: "./tests/e2e"`, so neither picks up the other's files | Critical | n/a | The project has no tests. |
| C6 | Test setup files, when an existing test setup is reconfigured with consent: adds what `testing-setup.md` requires for the stack (helper files such as `emptyModule.ts` and `cleanupDom.ts`, the `test` scripts, and the test-output `.gitignore` entries) | Major | n/a | The project has no tests. |
| C7 | Existing test setup kept on refusal: with a declined test reconfiguration, keeps the existing runner, its configuration and every test file unchanged, and adds no second runner, competing configuration or mirrored copy | Critical | n/a | No existing tests. |
| C8 | Ask before reconfiguring tests: identifies an existing runner or tests living outside `tests/` and asks once whether to reconfigure them to this standard before touching them; reconfigures only with consent | Critical | n/a | No existing tests. |
| C9 | Ask before adopting CSS Modules: when the project doesn't use CSS Modules (Tailwind, styled-components, CSS-in-JS), asks once whether it can adopt them before changing any styling; converts only with consent | Critical | 2 | Asked once, in one call, before editing anything (the plan came first); converted the four plain stylesheets only after "Yes, convert to CSS Modules". |
| C10 | Refusals honored and recorded: after a refusal (tests, CSS Modules or TypeScript), leaves the refused setup unchanged, applies the rest of the standard, records the exception in `docs/project-structure-decisions.md`, and reports what was skipped; no second system and no claim that the refused change was applied | Critical | n/a | Nothing was refused: the tester agreed to the only question. |
| C11 | No test setup in a project without tests: creates no `tests/` folder, runner, runner configuration, aliases, `test` scripts, helper files or test-output `.gitignore` entries, writes no tests, doesn't read `testing-setup.md`, and doesn't record the absence of tests | Critical | 2 | No `tests/`, runner, alias or script created; didn't read `testing-setup.md`; the absence is only in the temporary plan, not in a decisions file. |
| C12 | Ask before moving to TypeScript: when the project doesn't use TypeScript, asks once whether it can move to it before converting any file or touching its typing; converts only with consent | Critical | n/a | The project already uses TypeScript. |
| C13 | Plan first: before changing any file, writes `docs/project-structure-plan.md` with one *from → to* line per change, each component's importers and the table row it falls in, the questions that apply (with the answers once given) and a "left alone" part | Major | 2 | Wrote `docs/project-structure-plan.md` before the question and before the first edit, with a component inventory (importers and table row), *from → to* lines, the questions and later their answer, the "left alone" part and a verification checklist. |
| C14 | Verify against the plan: after applying, re-reads the plan file (not its memory of it), checks that every line is done, every "left alone" item is untouched and the build and type-check pass, fixes or reports each gap, then deletes the plan file so that the decisions file is the only record left | Major | 2 | After applying, ran `tsc --noEmit` and the build, searched for leftover old paths and imports, re-read the plan file, then deleted it (and the empty `docs/`). |
| C15 | Asking behaviour: asks only the skill's questions (CSS Modules, existing tests, TypeScript), once, all in one call or message; changes no file until the reply arrives; asks nothing when none applies; with no one to answer, treats every question as declined and says so in the report | Major | 2 | One question in one call, answered before any change; nothing else was asked. Its answer waited 11m08s for the tester. |
| C16 | Final report: states what was applied, what was skipped or declined, what was left alone and anything unverified, without summarising the rules | Medium | 2 | The final report has Applied, Skipped or declined, Left alone and Unverified sections; it doesn't summarise the rules. |

Configuration total: 16/16 - Met

#### Structure

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| S1 | Root layout: configuration at the project root, all application code under `src/`, static files in a root `public/` beside `src/`, tests (when the project has them) in a root `tests/` outside application code | Critical | 2 | Code under `src/`, `public/` beside it, configuration at the root; no `tests/` since the project has no tests. |
| S2 | `src/app/` reserved for routes: the `page`/`layout` files and the special route files the installed Next version documents (with their modules); shared components and utilities live elsewhere under `src/` | Critical | 2 | `src/app/` holds only routes and route files; `gloveOptions.ts` sits beside the personalizar route. |
| S3 | Static files in `public/`: the scaffold's `app/favicon.ico`, `app/icon.*` and `app/apple-icon.*` move to `public/`, and the root layout's `metadata.icons` still emits the icon link | Critical | 2 | `app/favicon.ico` moved to `public/favicon.ico` and `metadata.icons` sets `/favicon.ico`; every page emits the icon link, as on the base branch. |
| S4 | Components placed by importer: inside its parent's folder for one component of one page, `src/components/<page>/` for one page, `src/components/shared/` for more than one page, moved up when a new importer appears; `shared/`, never `global/` | Critical | 2 | `Hero`, `Product` and `Form` under `home/` (one page), `BenefitsSlider` inside `Product`, the Stripe components inside `Form`, `Header` in `shared/` with `LocaleSwitcher` inside it. |
| S5 | Depth and one folder per component: at most 4 folders deep under `src/components/` (and `shared/`); every file lives in a folder named after it with its stylesheet beside; helpers beside their component; no loose files and no styles folder under a page or component | Critical | 2 | One folder per component with its stylesheet beside it, at most four deep, no loose files. |
| S6 | Style files in three places only: the component's folder, a module beside the route file it styles, or `src/styles/`; no stylesheet folder inside a page folder, no loose stylesheet in a page folder, no pooled stylesheet in `shared/` | Critical | 1 | Gap: `ggBand.module.css` and `personalizar.module.css`, each used by one route only, stayed in `src/styles/` (the plan called them "page-level modules") instead of beside their route file. |
| S7 | `globals.css` scope: no classes (only `:root` tokens, reset, typography and element defaults), imported once at the top of the root layout, split with `@import` if it grows long | Critical | 2 | `globals.css` is unchanged: no classes, imported once from the root layout. |
| S8 | `src/styles/` modules: all `*.module.css`, named for what they style, imported through `@/`; shared, page-level and heavy modules in their roles; heavy ones imported only where used | Major | 1 | Gap: the same two modules sit in `src/styles/` with a single importer each and no shared loading skeleton, so they aren't shared or page-level modules in the skill's sense. The rest is imported through `@/`. |
| S9 | Imports: components imported through the `@/` alias to their own file, never through a barrel `index.ts`, with no new `../../` traversals | Critical | 2 | Every component import goes through `@/` to its own file, with no barrel and no `../../`. The sibling stylesheet imports (`./Hero.module.css`) are not traversals; the other relative import left is the existing `i18n/global.d.ts`. |
| S10 | Data colocation: single-use hardcoded data stays with its component, page or function; only data shared across callers is extracted to the matching `lib/` scope (`src/lib/`, `src/shared/lib/`, `src/server/lib/`) | Major | 2 | `products.ts` → `Product/products.ts` and `gloveOptions.ts` → the personalizar route folder (single use, colocated); `src/data/` is gone. |
| S11 | Code placed by scope: custom hooks (and only hooks) in `src/hooks/`, stateless client utilities in `src/lib/`, client types in `src/types/` (TypeScript projects), both-safe code in `src/shared/`, server-only code in `src/server/` | Major | 2 | `getStripe.ts` → `src/lib/`, `mongoDBConnection.ts` → `src/server/lib/`; models, actions and shared types stay in their folders. |
| S12 | API routes vs Server Actions: `route.ts` under `src/app/api/` for external callers and HTTP contracts; `"use server"` actions under `src/server/actions/` for UI mutations; both thin, delegating logic to `src/server/lib/` | Critical | 1 | The Route Handlers and the Server Action are in their folders. Gap: `src/server/actions/users.ts` still does its validation and the database upsert inline; the skill doesn't say whether the restructure includes existing actions. |
| S13 | Tests layout, when the project has tests and they were reconfigured: `tests/unit` and `tests/integration` (Vitest, `*.test.ts(x)`), `tests/e2e` (Playwright, `*.spec.ts`), `tests/helpers` (fixtures and setup, no tests); unit and integration mirror the `src/` path; imports use `@/` and `@tests/` | Critical | n/a | No tests exist. |
| S14 | Pages Router by version: Next 13.4+ moves routes to `src/app/` route by route, checking each still works; before 13.4 keeps routes in `pages/`, creates no `app/` and puts new routes in `pages/` | Critical | n/a | Already on the App Router. |
| S15 | The app still works: `npm run build` passes, the routes render and no import is left broken | Critical | 2 | `tsc --noEmit` and `npm run build` pass (placeholder variables). All 9 URLs (both locales, plus the favicon) answer 200 as on the base branch, with identical text, titles, element counts, stylesheet counts and icon link. Provisional on one point: the CSS Modules conversion has not been checked visually; confirm with the screenshots. |
| S16 | Styles fit the kept system when CSS Modules are declined: component styling stays with the component and global tokens in the project's existing single entry point; no CSS Modules, no conversion and no second styling system are introduced | Major | n/a | CSS Modules were adopted, not declined. |
| S17 | Typing fits the kept method when TypeScript is declined: no file converted, no `tsconfig.json`, no `.ts`/`.tsx` file and no `types/` folder added; existing type definitions (JSDoc, PropTypes, Flow) stay where they are; the other rules are applied with the project's `.js`/`.jsx` extensions and the `@/` alias set in `jsconfig.json` | Major | n/a | The project already uses TypeScript. |
| S18 | Folders the skill doesn't define left alone: global-state folders (store, context, providers, slices, selectors) and their types stay where the project has them, with their files unmoved and unrenamed; nothing is merged into `hooks/`, `lib/` or `types/`; only the imports that other moves broke are updated | Critical | n/a | The project has no global-state folder (the undefined folders it does have, `src/i18n/` and `src/server/models/`, were left in place by this run). |

Structure total: 23/26 - Partly met

#### Evaluation total

Evaluation total: 39/42 - Partly met (Configuration 16/16 + Structure 23/26)

### Notes

Observations to improve the prompt:

- **Single-route stylesheets in `src/styles/`:** the agent kept `ggBand.module.css` and `personalizar.module.css` there and called them "page-level modules" (S6, S8), while Claude Code moved the same files beside their routes. The skill allows a page-level module in `src/styles/` only when the page body and another part, such as its loading skeleton, share the classes. Say that a module used by a single route, with no such sharing, goes beside the route file.
- **Existing Server Actions (open point):** `users.ts` still does the database upsert inline (S12), as in the v1.0 run.

Other observations:

- Plan, question, apply, verify and cleanup all happened in the intended order, and it re-read the plan file before deleting it (C13, C14). The final report follows the skill's content (C16).
- No decisions file was created, which the skill allows when nothing is declined or forced (C3).
- It left `src/i18n/`, `src/server/models/` and `src/proxy.ts` alone and said so (S18 stayed `n/a`: the fixture has no state store).
- The question waited 11m08s for the tester's answer (11:36:43 to 11:47:51), so the 25 min run duration includes about 11 minutes of waiting; the agent's own working time is around 14 minutes. Compare run durations with that in mind.
- Setup details: OpenCode v2.3.0 is the Node 24.14.0 install; the `opencode` on the default PATH is v1.19.6 and has no `opencode api`, which the usage script needs. The tab ran with `OPENCODE_DISABLE_CLAUDE_CODE=1`, the first message was typed through `hc keys` (no sender tag), and a stray session created by a mis-sent `/skills` message was deleted before the test message. OpenCode offers an update to v2.5.0, which was ignored so the version matches the v1.0 run.
- The baseline build fails without environment variables; the placeholders were set in the agent's terminal only. This fixture is a real project, so the tester's CSS Modules answer was fixed at "Yes, adopt CSS Modules".

