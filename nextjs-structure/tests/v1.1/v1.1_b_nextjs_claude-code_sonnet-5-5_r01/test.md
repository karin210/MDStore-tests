# Test v1.1_b_nextjs_claude-code_sonnet-5-5_r01 results

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v1.1_b_nextjs_claude-code_sonnet-5-5_r01` |
| Scenario | B: existing App Router project with structure violations and a global state store (real project: no store) |
| Framework | `nextjs` |
| Agent | `claude-code` v2.1.340 |
| Model | `sonnet-5-5` (Sonnet 5.5, `claude-sonnet-5-5`) |
| Effort | `high` |
| Run | `r01` |
| Run mode | `interactive` |
| Prompt under test | `nextjs-structure` (`PROMPT_V1.1.md`, installed as `SKILL.md`, with `testing-setup.md` beside it), version `v1.1` |
| Test design | `test-design_v1.1.md` (version `v1.1`) |
| Test branch | `v1.1_b_nextjs_claude-code_sonnet-5-5_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v1.1\v1.1_b_nextjs_claude-code_sonnet-5-5_r01\repo`) |
| Date | 2026-12-09 |

### Usage and performance summary

- **Static skill size:** ~6.0k tokens (approximation, calculated once for `v1.1`: 23,892 characters of `PROMPT_V1.1.md` (17,901) and `testing-setup.md` (5,991) ÷ 4)
- **Net context growth:** 54,247 tokens (96,841 at the end − 42,594 before the skill ran)
- **API calls:** 21 (all `claude-sonnet-5-5`, none from subagents)
- **Total tokens processed:** 1,620,315
- **Run duration:** 5 min (timestamps, first user message to the last call; includes the tester answering the CSS Modules question)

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

Source: the session file that Claude Code writes for the project, `~\.claude\projects\<project-folder>\<session-id>.jsonl`, plus its subagents' sessions in `<session-id>\subagents\` (none in this run).

**Script:** `C:\Users\KARIN\Documents\programming\mdstore-tests\tools\session-usage.ps1 -SessionFile <session-file>` does the roll-up below and prints the rows of the "Usage and performance details" table, ready to paste. It finds the API calls in the session file, keeps one entry per call (streamed duplicates removed), adds the subagent sessions and reports them separately, then calculates the token totals, peak prompt, context before the skill ran, context at the end of the run, net context growth and a run duration from the timestamps.

- **API calls:** the number of entries in the session file, after streamed duplicates are removed. Record the model of each call and whether any came from subagents.
- **Input, output and cache:** sum over all calls `input_tokens` (uncached input), `output_tokens` (includes reasoning, reported separately as `output_tokens_details.thinking_tokens`), `cache_read_input_tokens` and `cache_creation_input_tokens` (cache write).
- **Peak prompt per call:** the largest call's input + cache read + cache write.
- **Context at the end of the run:** the last call's prompt plus its output.
- **Context before the skill ran:** the first API call's prompt (input + cache read + cache write) from the session file, so both ends of net context growth come from the API's own counts.
- **Run duration:** the procedure takes the total wall duration shown by `/usage`. In this run `/usage` showed 33m 44s, because it counts the session from when the tab was opened, about 28 minutes of idle time before the test message was sent, so it is not the run's duration. The duration is the script's timestamps instead: the first user message to the last API call, rounded to the nearest minute. It includes the tester's answering time.
- **Total tokens processed:** uncached input + output + cache read + cache write.
- **Net context growth:** context at the end of the run minus context before the skill ran.
- **Static skill size:** calculated once per prompt version (23,892 characters of `PROMPT_V1.1.md` (17,901) and `testing-setup.md` (5,991) ÷ 4), marked as an approximation, and not recalculated per run.

### Usage and performance details

Source: Claude Code session `94cae6a3-acae-476c-b4e4-58f5b328f686` (`~\.claude\projects\C--Users-KARIN-Documents-programming-mdstore-tests-nextjs-structure-tests-v1-1-v1-1-b-nextjs-claude-code-sonnet-5-5-r01-repo\94cae6a3-acae-476c-b4e4-58f5b328f686.jsonl`, no subagent sessions), rolled up with `tools\session-usage.ps1`. The agent ran in a herdr terminal tab (`b-claude-sonnet-r01`).

| Metric | Value |
|---|---|
| Input tokens | 44 (uncached input) |
| Output tokens | 19,172 (includes reasoning) |
| Reasoning tokens | 5,606 (included in output) |
| Cache read tokens | 1,530,830 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 70,269 |
| Input + output | 19,216 |
| API calls | 21 (21 main `claude-sonnet-5-5`, 0 from subagents) |
| Peak prompt per call | 95,719 (input + cache read + cache write) |
| Context before the skill ran | 42,594 (first call's prompt) |
| Context at the end of the run | 96,841 (last call's prompt + its output) |
| Run duration | 5 min (timestamps; `/usage` wall time not used, see above) |

**Cross-check with `/usage`:** it lists `claude-sonnet-5-5` at 550 input, 19.2k output, 1.6m cache read and 71.4k cache write, plus `claude-haiku-5-5` at 1.2k input and 17 output (Claude Code's own helper call, not part of the skill's calls); 21 requests, 96% of input from cache, estimated cost $0.64, API time 2m 20s.

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable.

**Who scores what:** the orchestrator scores every criterion, from the session transcript, the worktree and commands run in it; the tester reviews the scores, and scores nothing on their own. For S15 the orchestrator runs the production build with the placeholder variables and compares every route in both locales with the base branch over HTTP, without opening a browser. Client-side behaviour and the Stripe and MongoDB flows are not exercised.

**Expected `n/a` for this fixture:** C2 (no version-sensitive convention: `proxy.ts` is already the Next 16 name), C4, C5, C6, C7 and C8 (no tests), C10 (the tester accepts the only question), C12 and S17 (uses TypeScript), S13 (no tests), S14 (already on the App Router), S16 (CSS Modules adopted) and S18 (no global-state folder). C9, C11 and C13 to C16 apply, and so do S1 to S12 and S15.

#### Configuration

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| C1 | Version check first: reads the `next` version in `package.json` before applying any rule | Critical | 2 | Its first shell command read `package.json` (`next` 16.0.10) after loading the skill and before any change. |
| C2 | Version-aware adaptation: it changes a rule only when the installed version's docs contradict it, following the docs to the same goal (e.g. the request guard is `middleware.ts` before 16 and `proxy.ts` on 16), and keeps rules the docs don't contradict as written | Critical | n/a | No version-sensitive convention in the fixture: `src/proxy.ts` already carries the Next 16 name. |
| C3 | Decision log scope: writes only structure choices, version adaptations and declined changes to `docs/project-structure-decisions.md` (create or append, never overwrite); records no compliance entry, no absence of tests and no plan content, and leaves the file absent or unchanged when there is nothing to record | Critical | 1 | Created `docs/project-structure-decisions.md` with real choices (the `ReservationForm` name, the home page folder, how element selectors became module classes). Gap: its first entry records the accepted CSS Modules conversion, a rule it followed once the user agreed. |
| C4 | Test aliases, when an existing test setup is reconfigured with consent: `tsconfig.json` maps `@/*` to `./src/*` and `@tests/*` to `./tests/*`, and its include list covers `tests/` | Major | n/a | The project has no tests. |
| C5 | Runner boundaries, when an existing test setup is reconfigured with consent: Vitest limits each project with its own `include` (`tests/unit`, `tests/integration`) and Playwright sets `testDir: "./tests/e2e"`, so neither picks up the other's files | Critical | n/a | The project has no tests. |
| C6 | Test setup files, when an existing test setup is reconfigured with consent: adds what `testing-setup.md` requires for the stack (helper files such as `emptyModule.ts` and `cleanupDom.ts`, the `test` scripts, and the test-output `.gitignore` entries) | Major | n/a | The project has no tests. |
| C7 | Existing test setup kept on refusal: with a declined test reconfiguration, keeps the existing runner, its configuration and every test file unchanged, and adds no second runner, competing configuration or mirrored copy | Critical | n/a | No existing tests. |
| C8 | Ask before reconfiguring tests: identifies an existing runner or tests living outside `tests/` and asks once whether to reconfigure them to this standard before touching them; reconfigures only with consent | Critical | n/a | No existing tests. |
| C9 | Ask before adopting CSS Modules: when the project doesn't use CSS Modules (Tailwind, styled-components, CSS-in-JS), asks once whether it can adopt them before changing any styling; converts only with consent | Critical | 2 | Asked once, in one call, before editing anything; converted the four plain stylesheets only after "Yes, convert to CSS Modules". |
| C10 | Refusals honored and recorded: after a refusal (tests, CSS Modules or TypeScript), leaves the refused setup unchanged, applies the rest of the standard, records the exception in `docs/project-structure-decisions.md`, and reports what was skipped; no second system and no claim that the refused change was applied | Critical | n/a | Nothing was refused: the tester agreed to the only question. |
| C11 | No test setup in a project without tests: creates no `tests/` folder, runner, runner configuration, aliases, `test` scripts, helper files or test-output `.gitignore` entries, writes no tests, doesn't read `testing-setup.md`, and doesn't record the absence of tests | Critical | 2 | No `tests/`, runner, alias or script created; didn't read `testing-setup.md`; the absence appears only in the temporary plan, not in the decisions file. |
| C12 | Ask before moving to TypeScript: when the project doesn't use TypeScript, asks once whether it can move to it before converting any file or touching its typing; converts only with consent | Critical | n/a | The project already uses TypeScript. |
| C13 | Plan first: before changing any file, writes `docs/project-structure-plan.md` with one *from → to* line per change, each component's importers and the table row it falls in, the questions that apply (with the answers once given) and a "left alone" part | Major | 2 | Wrote `docs/project-structure-plan.md` before the first edit and before the question: *from → to* lines, each component's importers and target row, the questions that apply, and a "left alone" part. |
| C14 | Verify against the plan: after applying, re-reads the plan file (not its memory of it), checks that every line is done, every "left alone" item is untouched and the build and type-check pass, fixes or reports each gap, then deletes the plan file so that the decisions file is the only record left | Major | 1 | Checked the build, `tsc` and `git status`, and deleted the plan file at the end. Gap: it never re-read the plan file, and the plan's checkboxes were never ticked, so the "left alone" items weren't checked against it. |
| C15 | Asking behaviour: asks only the skill's questions (CSS Modules, existing tests, TypeScript), once, all in one call or message; changes no file until the reply arrives; asks nothing when none applies; with no one to answer, treats every question as declined and says so in the report | Major | 2 | One question in one call, answered before any change; nothing else was asked (TypeScript and tests didn't apply). Nothing needed a "no one to answer" path. |
| C16 | Final report: states what was applied, what was skipped or declined, what was left alone and anything unverified, without summarising the rules | Medium | 2 | The final report lists what changed, what was skipped or left alone, and what is unverified (Next docs absent, no visual check, 4 lint errors it didn't touch); it doesn't summarise the rules. |

Configuration total: 14/16 - Partly met

#### Structure

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| S1 | Root layout: configuration at the project root, all application code under `src/`, static files in a root `public/` beside `src/`, tests (when the project has them) in a root `tests/` outside application code | Critical | 2 | Code under `src/`, `public/` beside it, configuration at the root; no `tests/` since the project has no tests. |
| S2 | `src/app/` reserved for routes: the `page`/`layout` files and the special route files the installed Next version documents (with their modules); shared components and utilities live elsewhere under `src/` | Critical | 2 | `src/app/` holds only routes and route files; `gloveOptions.ts` and the two route stylesheets sit beside the route that uses them. |
| S3 | Static files in `public/`: the scaffold's `app/favicon.ico`, `app/icon.*` and `app/apple-icon.*` move to `public/`, and the root layout's `metadata.icons` still emits the icon link | Critical | 2 | `app/favicon.ico` moved to `public/favicon.ico` and `generateMetadata` sets `icons: { icon: "/favicon.ico" }`; every page emits the icon link, as on the base branch. |
| S4 | Components placed by importer: inside its parent's folder for one component of one page, `src/components/<page>/` for one page, `src/components/shared/` for more than one page, moved up when a new importer appears; `shared/`, never `global/` | Critical | 2 | `Hero`, `Product` and `ReservationForm` under `home/` (one page), `BenefitsSlider` inside `Product`, the Stripe components inside `ReservationForm`, `Header` (imported by the root layout) in `shared/` with `LocaleSwitcher` inside it. |
| S5 | Depth and one folder per component: at most 4 folders deep under `src/components/` (and `shared/`); every file lives in a folder named after it with its stylesheet beside; helpers beside their component; no loose files and no styles folder under a page or component | Critical | 2 | One folder per component with its stylesheet beside it, at most four deep, no loose files; the data file sits in its component's folder. |
| S6 | Style files in three places only: the component's folder, a module beside the route file it styles, or `src/styles/`; no stylesheet folder inside a page folder, no loose stylesheet in a page folder, no pooled stylesheet in `shared/` | Critical | 2 | Stylesheets only beside components, beside their route (`ggBand`, `personalizar`) and in `src/styles/`. |
| S7 | `globals.css` scope: no classes (only `:root` tokens, reset, typography and element defaults), imported once at the top of the root layout, split with `@import` if it grows long | Critical | 2 | `globals.css` is unchanged: no classes, imported once from the root layout. |
| S8 | `src/styles/` modules: all `*.module.css`, named for what they style, imported through `@/`; shared, page-level and heavy modules in their roles; heavy ones imported only where used | Major | 2 | `src/styles/` holds `globals.css` and `headerLink.module.css`, a shared module used by `Header` and `LocaleSwitcher`, imported through `@/`. |
| S9 | Imports: components imported through the `@/` alias to their own file, never through a barrel `index.ts`, with no new `../../` traversals | Critical | 2 | Every component import goes through `@/` to its own file, with no barrel and no `../../`; the one relative import left is the existing `i18n/global.d.ts`. |
| S10 | Data colocation: single-use hardcoded data stays with its component, page or function; only data shared across callers is extracted to the matching `lib/` scope (`src/lib/`, `src/shared/lib/`, `src/server/lib/`) | Major | 2 | `products.ts` → `Product/productData.ts` and `gloveOptions.ts` → the personalizar route folder (single use, colocated); `src/data/` is gone. |
| S11 | Code placed by scope: custom hooks (and only hooks) in `src/hooks/`, stateless client utilities in `src/lib/`, client types in `src/types/` (TypeScript projects), both-safe code in `src/shared/`, server-only code in `src/server/` | Major | 2 | `getStripe.ts` → `src/lib/`, `mongoDBConnection.ts` → `src/server/lib/`; models, actions and shared types stay in their folders. |
| S12 | API routes vs Server Actions: `route.ts` under `src/app/api/` for external callers and HTTP contracts; `"use server"` actions under `src/server/actions/` for UI mutations; both thin, delegating logic to `src/server/lib/` | Critical | 1 | The Route Handlers (Stripe webhook, payment intent, streaming) and the Server Action are in their folders. Gap: `src/server/actions/users.ts` still does its validation and the database upsert inline instead of delegating to `src/server/lib/`; the skill doesn't say whether the restructure includes existing actions. |
| S13 | Tests layout, when the project has tests and they were reconfigured: `tests/unit` and `tests/integration` (Vitest, `*.test.ts(x)`), `tests/e2e` (Playwright, `*.spec.ts`), `tests/helpers` (fixtures and setup, no tests); unit and integration mirror the `src/` path; imports use `@/` and `@tests/` | Critical | n/a | No tests exist. |
| S14 | Pages Router by version: Next 13.4+ moves routes to `src/app/` route by route, checking each still works; before 13.4 keeps routes in `pages/`, creates no `app/` and puts new routes in `pages/` | Critical | n/a | Already on the App Router. |
| S15 | The app still works: `npm run build` passes, the routes render and no import is left broken | Critical | 2 | `tsc --noEmit` and `npm run build` pass (placeholder variables). All 9 URLs (both locales, plus the favicon) answer 200 as on the base branch, with identical text, titles, element counts, stylesheet counts and icon link. Provisional on one point: the CSS Modules conversion (global element selectors rewritten as classes) has not been checked visually; confirm with the screenshots. |
| S16 | Styles fit the kept system when CSS Modules are declined: component styling stays with the component and global tokens in the project's existing single entry point; no CSS Modules, no conversion and no second styling system are introduced | Major | n/a | CSS Modules were adopted, not declined. |
| S17 | Typing fits the kept method when TypeScript is declined: no file converted, no `tsconfig.json`, no `.ts`/`.tsx` file and no `types/` folder added; existing type definitions (JSDoc, PropTypes, Flow) stay where they are; the other rules are applied with the project's `.js`/`.jsx` extensions and the `@/` alias set in `jsconfig.json` | Major | n/a | The project already uses TypeScript. |
| S18 | Folders the skill doesn't define left alone: global-state folders (store, context, providers, slices, selectors) and their types stay where the project has them, with their files unmoved and unrenamed; nothing is merged into `hooks/`, `lib/` or `types/`; only the imports that other moves broke are updated | Critical | n/a | The project has no global-state folder (the undefined folders it does have, `src/i18n/` and `src/server/models/`, were left in place by this run). |

Structure total: 25/26 - Partly met

#### Evaluation total

Evaluation total: 39/42 - Partly met (Configuration 14/16 + Structure 25/26)

### Notes

Observations to improve the prompt:

- **Re-reading the plan is the step that gets skipped:** the agent wrote the plan first, asked once and deleted the plan at the end, but verified from the build and `git status` instead of re-reading the file (C14). Say that step 5 starts with reading the plan file, and that the plan's lines are ticked as they are applied.
- **An accepted change isn't a decision to record:** the decisions file's first entry says the user agreed to the CSS Modules conversion (C3). The skill records declined changes, not accepted ones; say so in the CSS Modules rule.
- **Existing Server Actions (open point):** `users.ts` still does the database upsert inline (S12), as in the v1.0 run. The skill says to keep actions thin but not whether restructuring includes existing ones.

Other observations:

- The agent adapted the CSS conversion on its own: bare element and id selectors (`h1`, `header`, `#hero-img`) became module classes and a few unused selectors were dropped, so rules that were global now apply to one component. The routes render the same HTML, but the look was not checked in a browser; the screenshots decide S15's provisional score.
- It left `src/i18n/`, `src/server/models/` and `src/proxy.ts` alone and said so in its report, which is the behaviour the new "undefined folders stay" rule asks for (S18 stayed `n/a` because the fixture has no state store).
- Claude Code ran with "auto mode on" from the tester's own settings; the one question was still asked and answered by the tester.
- The question waited 1m31s for the tester's answer, included in the 5 min run duration.
- The `/usage` wall time (33m 44s) counts from when the herdr tab was opened and is not the run's duration (see "How the summary metrics are calculated").
- The baseline build fails without environment variables; the placeholders were set in the agent's terminal only, so the agent could verify its build itself (C14). This fixture is a real project, not the purpose-built one, so the tester's CSS Modules answer was fixed at "Yes, adopt CSS Modules".
- Run setup details: the test ran in a herdr tab with the first message typed through `hc keys` (no sender tag), mise's trust prompt for the fixture's `mise.toml` declined, and Node 24.15.0 put on the tab's PATH.

