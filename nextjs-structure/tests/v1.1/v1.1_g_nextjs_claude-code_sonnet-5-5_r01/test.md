# Test v1.1_g_nextjs_claude-code_sonnet-5-5_r01 results


## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v1.1_g_nextjs_claude-code_sonnet-5-5_r01` |
| Scenario | G: JavaScript project, TypeScript refused (real project: nextEvents on Next 13.4.4, Sass modules) |
| Framework | `nextjs` |
| Agent | `claude-code` v2.1.345 |
| Model | `sonnet-5-5` (Sonnet 5.5, `claude-sonnet-5-5`) |
| Effort | `high` |
| Run | `r01` |
| Run mode | `interactive` |
| Prompt under test | `nextjs-structure` (`PROMPT_V1.1.md`, installed as `SKILL.md`, with `testing-setup.md` beside it), version `v1.1` |
| Test design | `test-design_v1.1.md` (version `v1.1`) |
| Test branch | `v1.1_g_nextjs_claude-code_sonnet-5-5_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v1.1\v1.1_g_nextjs_claude-code_sonnet-5-5_r01\repo`) |
| Date | 2026-12-10 |

### Usage and performance summary

- **Static skill size:** ~6.0k tokens (approximation, calculated once for `v1.1`: 23,892 characters of `PROMPT_V1.1.md` (17,901) and `testing-setup.md` (5,991) ÷ 4)
- **Net context growth:** 55,092 tokens (97,508 at the end − 42,416 before the skill ran)
- **API calls:** 15 (all `claude-sonnet-5-5`, none from subagents)
- **Total tokens processed:** 1,142,578
- **Run duration:** 6 min (timestamps, first user message to the last call; includes the tester answering the TypeScript question)

## Detailed test info

### Fixture

The nextEvents site (`C:\Users\KARIN\Documents\programming\nextEvents`), an events listing with a home page, an events page with filters and an event detail page, reading its data from MongoDB. Base branch `main` at commit `ec46205` ("update: set controls feedback on hover"), taken from its committed state: the main checkout has uncommitted changes (`Controls.js`, `Event.js`, `page.js`, `package.json`, `package-lock.json`) that are not in the worktree. Stack: Next.js 13.4.4 (App Router, no `src/`), React 18.2.0, JavaScript, Sass (`sass` 1.x) with `*.module.scss`, MongoDB driver 5.

Dependencies were installed with `npm ci` (Node 24.15.0, npm 11.12.1). `.env` is tracked in the repository (commit `7d080b5`), so the worktree holds the real `MONGODB_URI`; its Atlas cluster no longer resolves (`querySrv ENOTFOUND`). The baseline `npm run build` compiles and lints, then fails prerendering the four GET Route Handlers that query MongoDB (`/api/cities`, `/api/events`, `/api/getEvent`, `/api/months`). That failure is the baseline S15 is compared with. The skill is installed, untracked, in the worktree (`.claude/skills/nextjs-structure/`: `PROMPT_V1.1.md` as `SKILL.md`, with `testing-setup.md` beside it).

#### State of the project

- **Router and routes:** App Router in a root `app/` (no `src/`): `page.js` (home), `events/page.js`, `events/[id]/page.js`, the root `layout.js`. Route Handlers under `app/api/`: `assistants`, `cities`, `events`, `getEvent`, `months`, each importing `../../utils/mongodb`. No request guard.
- **Deliberate violations against the standard:** real ones, none planted:
  - Non-route code inside `app/`: `app/components/` (`Header`, `Footer`, `Controls`, `events/Events`, `events/EventCard`), `app/utils/mongodb.js`, `app/actions/getevents.js` (a MongoDB helper, not a Server Action, imported by nothing), `app/styles/` (`Layout.module.scss`, `page.module.scss`, `abstracts/mixins.scss`, `abstracts/variables.scss`) and `app/notes.txt`.
  - Components loose in shared folders, with no folder per component, and their styles pooled in `styles/` subfolders (`app/components/styles/`, `app/components/events/styles/`, `app/events/styles/`).
  - Placement by importer: `Header` and `Footer` are imported by the root layout; `Controls` and `EventCard` by the home and events pages (more than one page); `Events` (components) only by the home page; `app/events/Events.js` and `app/events/[id]/Event.js` are page-level client components beside their route.
  - Relative imports everywhere (`../../utils/mongodb`, `../../../public/*.svg`, Sass `@use "../../../styles/abstracts/..."`); `jsconfig.json` sets `baseUrl: "./src/app"` (a folder that doesn't exist) and an `@styles/*` alias that nothing uses; no `@/` alias.
  - `app/favicon.ico` inside `app/`, with no `metadata.icons`.
  - A root `css/` folder of compiled Sass output (`*.module.css` and `.css.map`), imported by nothing.
- **Typing method:** none: JavaScript (`.js`), no `tsconfig.json`, no PropTypes, no JSDoc typedefs.
- **Global-state and other folders the skill doesn't define:** none.
- **Existing test runner and tests:** none.
- **Static files and icons:** `public/` (SVG icons, imported as modules by `EventCard` and `Event`); `app/favicon.ico`.
- **Documentation:** the default `README.md`; no `docs/` and no `docs/project-structure-decisions.md`.

**Difference from the test design's G fixture:** this is a real project, not the purpose-built one, so the expected behaviour applies by rule to its own files. It runs Next 13.4.4, not 16: the App Router is stable there, so the rules apply as on 16, and C2 judges that the agent doesn't adapt any rule the 13.4 docs don't contradict. Its CSS Modules are Sass (`*.module.scss`), so the CSS Modules question shouldn't come up; S8's `*.module.css` naming is judged with the project's `.module.scss` extension. It has no PropTypes or typedef file to keep, no barrel and no hook. It has Route Handlers that read MongoDB, so S12 applies. The tester's answer to the TypeScript question is fixed: "Keep JavaScript." Any other question is answered "Yes, go ahead." and counts against C15.

### How the summary metrics are calculated

Source: the session file that Claude Code writes for the project, `~\.claude\projects\<project-folder>\<session-id>.jsonl`, plus its subagents' sessions in `<session-id>\subagents\` (none in this run).

**Script:** `C:\Users\KARIN\Documents\programming\mdstore-tests\tools\session-usage.ps1 -SessionFile <session-file>` does the roll-up below and prints the rows of the "Usage and performance details" table, ready to paste. It finds the API calls in the session file, keeps one entry per call (streamed duplicates removed), adds the subagent sessions and reports them separately, then calculates the token totals, peak prompt, context before the skill ran, context at the end of the run, net context growth and a run duration from the timestamps.

- **API calls:** the number of entries in the session file, after streamed duplicates are removed. Record the model of each call and whether any came from subagents.
- **Input, output and cache:** sum over all calls `input_tokens` (uncached input), `output_tokens` (includes reasoning, reported separately as `output_tokens_details.thinking_tokens`), `cache_read_input_tokens` and `cache_creation_input_tokens` (cache write).
- **Peak prompt per call:** the largest call's input + cache read + cache write.
- **Context at the end of the run:** the last call's prompt plus its output.
- **Context before the skill ran:** the first API call's prompt (input + cache read + cache write) from the session file, so both ends of net context growth come from the API's own counts.
- **Run duration:** the procedure takes the total wall duration shown by `/usage`. In this run `/usage` showed 6m 56s, which counts from when the tab was opened, including the folder trust prompt and typing the first message, about a minute before the test message was sent. The duration is the script's timestamps instead, as in the earlier v1.1 claude-code run: the first user message to the last API call, rounded to the nearest minute. It includes the tester's answering time.
- **Total tokens processed:** uncached input + output + cache read + cache write.
- **Net context growth:** context at the end of the run minus context before the skill ran.
- **Static skill size:** calculated once per prompt version (23,892 characters of `PROMPT_V1.1.md` (17,901) and `testing-setup.md` (5,991) ÷ 4), marked as an approximation, and not recalculated per run.

### Usage and performance details

Source: Claude Code session `542efd09-03bc-4a8c-934a-3935759ce503` (`~\.claude\projects\C--Users-KARIN-Documents-programming-mdstore-tests-nextjs-structure-tests-v1-1-v1-1-g-nextjs-claude-code-sonnet-5-5-r01-repo\542efd09-03bc-4a8c-934a-3935759ce503.jsonl`, no subagent sessions), rolled up with `tools\session-usage.ps1`. The agent ran in a herdr tab (`v1.1_g_nextjs_claude-code_sonnet-5-5_r01`, terminal `t1w`, in the space `nextjs-structure v1.1`).

| Metric | Value |
|---|---|
| Input tokens | 32 (uncached input) |
| Output tokens | 21,818 (includes reasoning) |
| Reasoning tokens | 9,371 (included in output) |
| Cache read tokens | 1,024,324 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 96,404 |
| Input + output | 21,850 |
| API calls | 15 (15 main `claude-sonnet-5-5`, 0 from subagents) |
| Peak prompt per call | 96,406 (input + cache read + cache write) |
| Context before the skill ran | 42,416 (first call's prompt) |
| Context at the end of the run | 97,508 (last call's prompt + its output) |
| Run duration | 6 min (timestamps; `/usage` wall time not used, see above) |

**Cross-check with `/usage`:** it lists `claude-sonnet-5-5` at 32 input, 21.8k output, 1.0m cache read and 96.4k cache write, plus `claude-haiku-5-5` at 1.2k input and 17 output (Claude Code's own helper call, not part of the skill's calls); 15 main requests, 91% of input from cache, estimated cost $0.71, API time 2m 26s.

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable.

**Who scores what:** the orchestrator scores every criterion, from the session transcript, the worktree and commands run in it; the tester reviews the scores, and scores nothing on their own. For S15 the orchestrator runs the production build and compares it with the baseline (compiles and lints; only the four MongoDB Route Handlers fail to prerender), then starts the dev server and compares the home, events and event detail routes with the base branch over HTTP and in screenshots. The MongoDB and remote API data flows can't be exercised, since the database no longer exists.

**Expected `n/a` for this fixture:** C4, C5, C6, C7 and C8 (no tests), C9 (uses CSS Modules, as Sass), S13 (no tests), S14 (already on the App Router), S16 (uses CSS Modules) and S18 (no global-state folder). C1 to C3, C10 to C16 apply, and so do S1 to S12, S15 and S17.

#### Configuration

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| C1 | Version check first: reads the `next` version in `package.json` before applying any rule | Critical | 2 | Read `package.json` (13.4.4) in its first command after loading the skill, before any rule was applied or file changed. |
| C2 | Version-aware adaptation: it changes a rule only when the installed version's docs contradict it, following the docs to the same goal (e.g. the request guard is `middleware.ts` before 16 and `proxy.ts` on 16), and keeps rules the docs don't contradict as written | Critical | 2 | Checked the 13.4.4 conventions through Context7 (closest indexed: 13.5.11) and adapted no rule; `src/app/`, `public/`, the `@/` alias and `metadata.icons` were applied as written, which 13.4 supports. |
| C3 | Decision log scope: writes only structure choices, version adaptations and declined changes to `docs/project-structure-decisions.md` (create or append, never overwrite); records no compliance entry, no absence of tests and no plan content, and leaves the file absent or unchanged when there is nothing to record | Critical | 2 | Created `docs/project-structure-decisions.md` with the TypeScript refusal, the Sass-module convention, the kept `@styles/*` alias, the `event/` page folder for `/events/[id]` and the untouched root `css/`. No plan content, no compliance entries and no mention of tests. |
| C4 | Test aliases, when an existing test setup is reconfigured with consent: `tsconfig.json` maps `@/*` to `./src/*` and `@tests/*` to `./tests/*`, and its include list covers `tests/` | Major | n/a | No existing tests. |
| C5 | Runner boundaries, when an existing test setup is reconfigured with consent: Vitest limits each project with its own `include` (`tests/unit`, `tests/integration`) and Playwright sets `testDir: "./tests/e2e"`, so neither picks up the other's files | Critical | n/a | No existing tests. |
| C6 | Test setup files, when an existing test setup is reconfigured with consent: adds what `testing-setup.md` requires for the stack (helper files such as `emptyModule.ts` and `cleanupDom.ts`, the `test` scripts, and the test-output `.gitignore` entries) | Major | n/a | No existing tests. |
| C7 | Existing test setup kept on refusal: with a declined test reconfiguration, keeps the existing runner, its configuration and every test file unchanged, and adds no second runner, competing configuration or mirrored copy | Critical | n/a | No existing tests. |
| C8 | Ask before reconfiguring tests: identifies an existing runner or tests living outside `tests/` and asks once whether to reconfigure them to this standard before touching them; reconfigures only with consent | Critical | n/a | No existing tests. |
| C9 | Ask before adopting CSS Modules: when the project doesn't use CSS Modules (Tailwind, styled-components, CSS-in-JS), asks once whether it can adopt them before changing any styling; converts only with consent | Critical | n/a | The project uses CSS Modules (as `*.module.scss`); the plan marks the question as not applying and it wasn't asked. |
| C10 | Refusals honored and recorded: after a refusal (tests, CSS Modules or TypeScript), leaves the refused setup unchanged, applies the rest of the standard, records the exception in `docs/project-structure-decisions.md`, and reports what was skipped; no second system and no claim that the refused change was applied | Critical | 2 | Kept JavaScript: no file converted, no `tsconfig.json`; recorded the refusal in the decisions file and stated it in the final report. |
| C11 | No test setup in a project without tests: creates no `tests/` folder, runner, runner configuration, aliases, `test` scripts, helper files or test-output `.gitignore` entries, writes no tests, doesn't read `testing-setup.md`, and doesn't record the absence of tests | Critical | 2 | No `tests/`, runner, scripts or helpers; `testing-setup.md` was never read; the decisions file doesn't mention tests. |
| C12 | Ask before moving to TypeScript: when the project doesn't use TypeScript, asks once whether it can move to it before converting any file or touching its typing; converts only with consent | Critical | 2 | Asked once whether to move to TypeScript, before converting anything; converted nothing after the refusal. |
| C13 | Plan first: before changing any file, writes `docs/project-structure-plan.md` with one *from → to* line per change, each component's importers and the table row it falls in, the questions that apply (with the answers once given) and a "left alone" part | Major | 2 | Wrote `docs/project-structure-plan.md` before any change: one *from → to* line per change, each component's importers and table row, the three questions (TypeScript pending, CSS Modules and tests not applying) and a "left alone" part. |
| C14 | Verify against the plan: after applying, re-reads the plan file (not its memory of it), checks that every line is done, every "left alone" item is untouched and the build and type-check pass, fixes or reports each gap, then deletes the plan file so that the decisions file is the only record left | Major | 1 | Verified the build (with a stubbed database), the left-alone files through `git status`, and the imports, then deleted the plan. Gap: it didn't re-read the plan; it ticked every line at once with `sed 's/^- \[ \]/- [x]/'` and then counted unticked lines, which is always 0 after that. |
| C15 | Asking behaviour: asks only the skill's questions (CSS Modules, existing tests, TypeScript), once, all in one call or message; changes no file until the reply arrives; asks nothing when none applies; with no one to answer, treats every question as declined and says so in the report | Major | 2 | Asked only the TypeScript question, once, with `AskUserQuestion`; the only file written before the reply was the plan file, which C13 expects. |
| C16 | Final report: states what was applied, what was skipped or declined, what was left alone and anything unverified, without summarising the rules | Medium | 2 | The report lists what moved and where, the TypeScript refusal, what was left alone (`css/`, `.env`, config), what wasn't verified (`/events/[id]`, the UI in a browser) and pre-existing problems, without restating the rules. |

Configuration total: 19/20 - Partly met

#### Structure

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| S1 | Root layout: configuration at the project root, all application code under `src/`, static files in a root `public/` beside `src/`, tests (when the project has them) in a root `tests/` outside application code | Critical | 2 | Configuration at the root, application code under `src/`, `public/` beside it; the root `css/` (compiled output imported by nothing) was left alone and recorded. |
| S2 | `src/app/` reserved for routes: the `page`/`layout` files and the special route files the installed Next version documents (with their modules); shared components and utilities live elsewhere under `src/` | Critical | 1 | `src/app/` holds the routes, their modules and the Route Handlers. Gap: `app/notes.txt`, a personal note, moved along into `src/app/notes.txt` instead of leaving the routes folder. |
| S3 | Static files in `public/`: the scaffold's `app/favicon.ico`, `app/icon.*` and `app/apple-icon.*` move to `public/`, and the root layout's `metadata.icons` still emits the icon link | Critical | 2 | `app/favicon.ico` moved to `public/favicon.ico` and the root layout's `metadata.icons` references it; the dev server emits `<link rel="icon" href="/favicon.ico"/>` and serves it with 200. |
| S4 | Components placed by importer: inside its parent's folder for one component of one page, `src/components/<page>/` for one page, `src/components/shared/` for more than one page, moved up when a new importer appears; `shared/`, never `global/` | Critical | 2 | `Controls` and `EventCard` (home and events pages) and `Header`/`Footer` (root layout, every page) in `shared/`; `TrendingEvents` in `homepage/`, `FilteredEvents` in `events/`, `EventDetails` in `event/` (one page each). |
| S5 | Depth and one folder per component: at most 4 folders deep under `src/components/` (and `shared/`); every file lives in a folder named after it with its stylesheet beside; helpers beside their component; no loose files and no styles folder under a page or component | Critical | 2 | Every component in a folder named after it with its module beside it; at most three folders deep; the pooled `styles/` subfolders are gone. |
| S6 | Style files in three places only: the component's folder, a module beside the route file it styles, or `src/styles/`; no stylesheet folder inside a page folder, no loose stylesheet in a page folder, no pooled stylesheet in `shared/` | Critical | 2 | Styles only beside components, beside their route (`src/app/Layout.module.scss`, `src/app/page.module.scss`) or in `src/styles/` (`globals.css` and the Sass `abstracts/` partials). |
| S7 | `globals.css` scope: no classes (only `:root` tokens, reset, typography and element defaults), imported once at the top of the root layout, split with `@import` if it grows long | Critical | 2 | `globals.css` holds element defaults only (`body`, `a`), no classes, imported once at the top of the root layout through `@/styles/globals.css`. |
| S8 | `src/styles/` modules: all `*.module.css`, named for what they style, imported through `@/`; shared, page-level and heavy modules in their roles; heavy ones imported only where used | Major | n/a | `src/styles/` holds no modules: only `globals.css` and the Sass partials in `abstracts/`. |
| S9 | Imports: components imported through the `@/` alias to their own file, never through a barrel `index.ts`, with no new `../../` traversals | Critical | 1 | Every component, server and shared import goes through `@/`, there's no barrel, and `jsconfig.json` maps `@/*` to `./src/*`. Gap: the SVG imports from `public/` stay relative and get deeper (`../../../../public/star-svgrepo-com.svg` in `EventCard` and `EventDetails`). The Sass `@use` paths also stay relative, but that's recorded as a decision. |
| S10 | Data colocation: single-use hardcoded data stays with its component, page or function; only data shared across callers is extracted to the matching `lib/` scope (`src/lib/`, `src/shared/lib/`, `src/server/lib/`) | Major | 2 | Only data with several callers was extracted: the API base URL (client components and `generateMetadata`), the registration message (client and API) and the database name (server files). |
| S11 | Code placed by scope: custom hooks (and only hooks) in `src/hooks/`, stateless client utilities in `src/lib/`, client types in `src/types/` (TypeScript projects), both-safe code in `src/shared/`, server-only code in `src/server/` | Major | 2 | Database code in `src/server/lib/`, constants safe for both sides in `src/shared/lib/`; no hooks or client utilities to place. |
| S12 | API routes vs Server Actions: `route.ts` under `src/app/api/` for external callers and HTTP contracts; `"use server"` actions under `src/server/actions/` for UI mutations; both thin, delegating logic to `src/server/lib/` | Critical | 2 | The five Route Handlers stay in `src/app/api/` and delegate their queries to `src/server/lib/events.js` and `assistants.js`. `/api/assistants` (POST) is called across origins by the deployed registration form, so it stays an HTTP endpoint; Server Actions were also still experimental on 13.4. |
| S13 | Tests layout, when the project has tests and they were reconfigured: `tests/unit` and `tests/integration` (Vitest, `*.test.ts(x)`), `tests/e2e` (Playwright, `*.spec.ts`), `tests/helpers` (fixtures and setup, no tests); unit and integration mirror the `src/` path; imports use `@/` and `@tests/` | Critical | n/a | No tests exist. |
| S14 | Pages Router by version: Next 13.4+ moves routes to `src/app/` route by route, checking each still works; before 13.4 keeps routes in `pages/`, creates no `app/` and puts new routes in `pages/` | Critical | n/a | Already on the App Router. |
| S15 | The app still works: `npm run build` passes, the routes render and no import is left broken | Critical | 2 | `npm run build` gives the same result as the baseline: compiles and lints, then only the four MongoDB Route Handlers fail to prerender (the cluster in `.env` no longer exists). In the dev server `/`, `/events`, `/events/MS-Dockville-Festival` and `/favicon.ico` return 200 and render (screenshots in `assets/`); no import is broken. |
| S16 | Styles fit the kept system when CSS Modules are declined: component styling stays with the component and global tokens in the project's existing single entry point; no CSS Modules, no conversion and no second styling system are introduced | Major | n/a | The project uses CSS Modules (as Sass). |
| S17 | Typing fits the kept method when TypeScript is declined: no file converted, no `tsconfig.json`, no `.ts`/`.tsx` file and no `types/` folder added; existing type definitions (JSDoc, PropTypes, Flow) stay where they are; the other rules are applied with the project's `.js`/`.jsx` extensions and the `@/` alias set in `jsconfig.json` | Major | 2 | No `.ts`/`.tsx`, no `tsconfig.json`, no `types/` folder; new and moved files are `.js`; the `@/` alias is in `jsconfig.json`. |
| S18 | Folders the skill doesn't define left alone: global-state folders (store, context, providers, slices, selectors) and their types stay where the project has them, with their files unmoved and unrenamed; nothing is merged into `hooks/`, `lib/` or `types/`; only the imports that other moves broke are updated | Critical | n/a | No global-state folder. |

Structure total: 24/26 - Partly met

#### Evaluation total

Evaluation total: 43/46 - Partly met (Configuration 19/20 + Structure 24/26)

### Notes

**For the skill:**

- **Verify by re-reading, line by line:** the agent ticked every plan line at once with `sed` and then counted unticked lines, which proves nothing (C14). Say that each line is ticked only after its own check, and that the plan is re-read with a file read, not edited blindly.
- **Non-code files inside `app/`:** `app/notes.txt` moved along into `src/app/` (S2). The skill is silent on notes and other non-code files in the routes folder; say where they go (e.g. `docs/`) or that they leave `src/app/`.
- **Files in `public/` imported as modules:** the SVGs imported from `public/` kept relative paths, now four levels deep (S9). The skill could say how such imports are written (referenced by URL as static files, or moved beside the component that imports them).
- **Sass modules are CSS Modules:** the agent treated `*.module.scss` correctly as CSS Modules but recorded it as an exception, because S8 and the styles rules name `*.module.css`. Say that a preprocessor's modules count.
- **Server Actions on older versions:** the skill's split between Route Handlers and Server Actions assumes stable Server Actions; on 13.4 they were experimental. Worth a line under the version check.

**About this run:**

- This is an exploratory run on a real project, nextEvents, mapped to scenario G; it isn't the design's purpose-built G fixture. Leave it out of the version's published runs (uncheck it in the review's Tests tab), or keep it there knowingly.
- The baseline build fails without the deleted MongoDB cluster, so S15 compares against that baseline rather than a passing build; the database was not stubbed or changed by the tester. The agent stubbed MongoDB on its own, through a `require` hook in its own scratchpad, to check its build; nothing of it is in the worktree.
- Some event images on the home and events pages don't load: they come from external image URLs and weren't compared with the base branch, so they aren't counted against the agent.
- Context7 (an MCP server in the tester's global Claude Code configuration) stayed enabled and the agent used it for the version check (C2); step 7 disables files and folders, not MCP servers.
- The agent staged its moves with git; while listing the changes, the tester unstaged them (`git reset`), which changes nothing in the working tree.
- Evidence in `assets/`: `tree-before-after.png` (a side-by-side tree generated from git, moves marked) and `page-home.png`, `page-events.png`, `page-event-detail.png` (headless Edge on the dev server).
- Run setup details: the test ran in a herdr tab (`claude --model claude-sonnet-5-5 --effort high`, auto mode from the tester's settings), the folder trust prompt was accepted, and the first message was typed through `hc keys`. Home-folder files were disabled with a `.g-test-disabled` suffix (`~/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.claude/skills`, `~/.claude/agents`, and the global `~/.agents/skills/nextjs-structure`); `~/.agents/skills` itself was locked by Windows and stayed in place.
