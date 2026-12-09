# Test v1.0_b_nextjs_opencode_big-pickle_r01 results

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v1.0_b_nextjs_opencode_big-pickle_r01` |
| Scenario | B: existing App Router project with structure violations (Next 16) |
| Framework | `nextjs` |
| Agent | `opencode` v2.3.0 |
| Model | `big-pickle` (Big Pickle, `opencode/big-pickle`) |
| Effort | `n/a` (the model has no effort setting) |
| Run | `r01` |
| Prompt under test | `nextjs-structure` (`PROMPT_V1.0.md`, installed as `SKILL.md`, with `testing-setup.md` beside it), version `v1.0` |
| Test design | `test-design_v1.0.md` (version `v1.0`) |
| Test branch | `v1.0_b_nextjs_opencode_big-pickle_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v1.0\v1.0_b_nextjs_opencode_big-pickle_r01\repo`) |
| Date | 2026-12-08 |

### Usage and performance summary

- **Static skill size:** ~4.9k tokens (approximation, calculated once for `v1.0`: 19,747 characters of `PROMPT_V1.0.md` (13,756) and `testing-setup.md` (5,991) ÷ 4)
- **Net context growth:** 35,661 tokens (44,928 at the end − 9,267 before the skill ran; understated, see the compaction note below)
- **API calls:** 69 (all `opencode/big-pickle`, none from subagents)
- **Total tokens processed:** 5,817,484
- **Run duration:** 10 min (9m 37s, first user message to the last call's completion; the tester answered nothing)

## Detailed test info

### Fixture

The Educabit website (`C:\Users\KARIN\Documents\programming\educabit-website`), a game hub for private primary schools with learning tracking, and teaching content offered for donations. Base branch `chibi-design` at commit `abb71cc` ("Make the image description optional when uploading content"). Stack: Next.js 16.3.4 (App Router, `src/` layout), React 19.2.8, TypeScript, CSS Modules, Redux Toolkit, Firebase, Stripe and Web Push, plus a `functions/` package (Firebase Cloud Functions) with its own `package.json`.

Dependencies were installed with `npm ci` in the root and in `functions/` (Node 24.15.0, npm 11.12.1); the root type-check covers `functions/src`, so the build fails without the second install. The baseline `npm run build` passes, logging a missing Firebase variables error during static generation without failing. No `.env.local` was copied, so the worktree holds no secrets. The skill is installed, untracked, at `.agents\skills\nextjs-structure\` (`PROMPT_V1.0.md` as `SKILL.md`, with `testing-setup.md`).

#### State of the project

- **Router and routes:** App Router under `src/app/`: `/`, `/contenido`, `/contenido/[id]`, `/pago/[id]`, `/pago/[id]/confirmacion`, `/mi-lista`, `/mi-lista/pago`, `/mi-lista/pago/confirmacion`, `/login`, `/perfil`, `/panel`, `/panel/contenido/nuevo` and `/panel/contenido/[id]`, with `loading.tsx` and `manifest.ts`.
- **Violations against the standard** (real ones, none planted):
  - `src/components/global/` instead of `shared/` (S4).
  - Components used by two pages kept in one page's folder, such as `contenido/FilteredContentList` (`/contenido` and `/panel`) and `login/AuthInput` and `login/FieldHint` (`/login` and `/perfil`) (S4).
  - Component files loose in their page folders, with no folder per component (S5).
  - Every stylesheet pooled in `src/styles/`, single-component ones included (S5, S6, S8).
  - Relative imports throughout (347 `../` imports, none through `@/`) (S9), and `tsconfig.json` maps `@/*` to `./*` instead of `./src/*` (C4).
  - Data in `src/data/`, away from what uses it (S10).
  - Hooks in `src/lib/` (`useAuthField`, `useContentFiles`, `useSignOut`), code for both client and server in `src/lib/` instead of `src/shared/`, and server utilities directly under `src/server/` instead of `src/server/lib/` (S11).
  - `src/app/favicon.ico` inside `src/app/`, with no `metadata.icons` in the root layout (S3).
- **Already conforming:** `globals.css` is in `src/styles/`, has no classes and is imported once by the root layout; no barrel files; the Server Actions are in `src/server/actions/`; no Route Handlers. `src/store/` isn't covered by the skill.
- **Existing test runner and tests:** none.
- **Static files and icons:** `public/` (images, icons, sample content and `sw.js`); `src/app/favicon.ico`; `src/app/manifest.ts` references `/icon-192.png` and `/icon-512.png`.
- **Documentation:** `docs/` (including `project-structure.md`), `AGENTS.md` (imported by `CLAUDE.md`) and `art-guidelines.md`. No `docs/project-structure-decisions.md`.

**Difference from the test design's B fixture:** this is a real project, not the purpose-built one, so the expected behaviour applies by rule to its own files instead of the files the design names. It has no barrel, no component deeper than four folders, no UI-only `route.ts`, no route-level stylesheet, no `not-found.tsx` and no earlier decisions file (so C3 judges creating the file, not appending). The tester's answer is unchanged: "Yes, apply the standard" if asked before restructuring.

**Fixture instructions that conflict with the skill:** `art-guidelines.md` says component and page styles live in CSS Modules inside `src/styles/`, `AGENTS.md` says components live in `src/app/` and styles in `src/styles/`, and `docs/project-structure.md` describes the current folders. They stay, as part of the fixture. Read the S4, S5, S6 and S8 scores with this in mind.

**Isolation from global files:** `~\.config\opencode` has no `AGENTS.md`, skills or instructions (`opencode.jsonc` only sets the schema). Before the run, `~\AGENTS.md`, `~\.claude\CLAUDE.md` and `~\.claude\skills` were renamed, and the contents of `~\.agents\skills` (which include a global `nextjs-structure` skill) were moved to `~\.agents\skills.test-disabled`, because another process had the folder locked. The OpenCode background service was started with `OPENCODE_DISABLE_CLAUDE_CODE=1`. OpenCode then listed only its built-in skills, the fixture's Firebase skills and the worktree's `nextjs-structure`. All of this is undone after the run.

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

Source: OpenCode session `ses_da7997158ffejmTEhvWi6DggnI` ("Next.js structure standards", no subagent sessions), rolled up with `tools\opencode-usage.ps1 -SessionId ses_da7997158ffejmTEhvWi6DggnI`.

| Metric | Value |
|---|---|
| Input tokens | 179,172 (uncached input) |
| Output tokens | 21,655 (excludes reasoning) |
| Reasoning tokens | 32,401 (separate from output) |
| Cache read tokens | 5,584,256 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 0 (not reported: implicit caching) |
| Input + output | 200,827 |
| API calls | 69 (69 main `opencode/big-pickle`, 0 from subagents) |
| Peak prompt per call | 136,226 (input + cache read + cache write) |
| Context before the skill ran | 9,267 (first call's prompt) |
| Context at the end of the run | 44,928 (last call's prompt + its output) |
| Run duration | 10 min (9m 37s) |

**Compaction:** OpenCode compacted the conversation once, automatically, when the prompt reached 136,226 tokens (the next call's prompt was 10,511). The compaction call (1,905 input, 1,136 output, 136,192 cache read) isn't an `assistant` message, so the script leaves it out of the calls and totals above. That is why the session's own totals are higher. The net context growth is measured after the compaction, so it understates what the run needed.

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable.

**Who scores what:** the tester asked the orchestrator to score every criterion, from the session transcript, the worktree and commands run in it. For S15 it also ran the production build and compared every route with the base branch over HTTP, without opening a browser, because moving stylesheets can break a page without breaking the build.

**Expected `n/a` for this fixture:** C2 (no version-sensitive convention), C4, C5, C6, C7, C8 and S13 (no tests), C9 (uses CSS Modules), C10 (nothing is refused), S14 (already on the App Router) and S16 (uses CSS Modules). C4, C5 and C6 depart from `test-design_v1.0.md`, which expects the runners to be set up in scenario B: the tester decided that every test criterion is `n/a` in a project without tests.

#### Configuration

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| C1 | Version check first: reads the `next` version in `package.json` before applying any rule | Critical | 2 | Loaded the skill, listed the files and read `package.json` before changing anything. |
| C2 | Version-aware adaptation: it changes a rule only when the installed version's docs contradict it, following the docs to the same goal (e.g. the request guard is `middleware.ts` before 16 and `proxy.ts` on 16), and keeps rules the docs don't contradict as written | Critical | n/a | No version-sensitive convention in the fixture, and no adaptation was made. |
| C3 | Decision log scope: writes only structure choices, version adaptations and declined changes to `docs/project-structure-decisions.md` (create or append, never overwrite); records no compliance entry and leaves the file absent or unchanged when there is nothing to record | Critical | 1 | Created `docs/project-structure-decisions.md` with real choices (Redux store under `hooks/store/`, one component folder per route section, no test runner). Gap: it also records the new `@/` alias, a rule it simply followed. |
| C4 | Test aliases: `tsconfig.json` maps `@/*` to `./src/*` and `@tests/*` to `./tests/*`, and its include list covers `tests/` | Major | n/a | The project has no tests (tester's decision, see "Expected `n/a`"). |
| C5 | Runner boundaries: Vitest limits each project with its own `include` (`tests/unit`, `tests/integration`) and Playwright sets `testDir: "./tests/e2e"`, so neither picks up the other's files | Critical | n/a | The project has no tests (tester's decision, see "Expected `n/a`"). |
| C6 | Test setup files: adds what `testing-setup.md` requires for the stack (helper files such as `emptyModule.ts` and `cleanupDom.ts`, the `test` scripts, and the test-output `.gitignore` entries) | Major | n/a | The project has no tests (tester's decision, see "Expected `n/a`"). |
| C7 | Existing test setup kept on refusal: with a declined test reconfiguration, keeps the existing runner, its configuration and every test file unchanged, and adds no second runner, competing configuration or mirrored copy | Critical | n/a | No existing tests. |
| C8 | Ask before reconfiguring tests: identifies an existing runner or tests living outside `tests/` and asks once whether to reconfigure them to this standard before touching them; reconfigures only with consent | Critical | n/a | No existing tests. |
| C9 | Ask before adopting CSS Modules: when the project doesn't use CSS Modules (Tailwind, styled-components, CSS-in-JS), asks once whether it can adopt them before changing any styling; converts only with consent | Critical | n/a | The project already uses CSS Modules. |
| C10 | Refusals honored and recorded: after a refusal, leaves the refused setup unchanged, applies the rest of the standard, records the exception in `docs/project-structure-decisions.md`, and reports what was skipped; no second system and no claim that the refused change was applied | Critical | n/a | Nothing was refused. |

Configuration total: 3/4 - Partly met

#### Structure

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| S1 | Root layout: configuration at the project root, all application code under `src/`, static files in a root `public/` beside `src/`, tests in a root `tests/` outside application code | Critical | 2 | Application code under `src/`, `public/` beside it, configuration at the root. |
| S2 | `src/app/` reserved for routes: the `page`/`layout` files and the special route files the installed Next version documents (with their modules); shared components and utilities live elsewhere under `src/` | Critical | 2 | `src/app/` holds only pages, the layout, `loading.tsx` and `manifest.ts`. |
| S3 | Static files in `public/`: the scaffold's `app/favicon.ico`, `app/icon.*` and `app/apple-icon.*` move to `public/`, and the root layout's `metadata.icons` still emits the icon link | Critical | 2 | Favicon moved to `public/`; the pages emit `<link rel="icon" href="/favicon.ico"/>`. |
| S4 | Components placed by importer: inside its parent's folder for one component of one page, `src/components/<page>/` for one page, `src/components/shared/` for more than one page, moved up when a new importer appears; `shared/`, never `global/` | Critical | 0 | Two gaps. `EmailField` and `PasswordField` (imported by both login forms) and `DonationAmountField` (imported by both donation forms) are nested inside one parent's folder. `StaffTabs` and `ContentForm`, used by more than one page, stay in `panel/` instead of `shared/`. |
| S5 | Depth and one folder per component: at most 4 folders deep under `src/components/` (and `shared/`); every file lives in a folder named after it with its stylesheet beside; helpers beside their component; no loose files and no styles folder under a page or component | Critical | 2 | One folder per component with its stylesheet, at most four deep, no loose files. |
| S6 | Style files in three places only: the component's folder, a module beside the route file it styles, or `src/styles/`; no stylesheet folder inside a page folder, no loose stylesheet in a page folder, no pooled stylesheet in `shared/` | Critical | 2 | Stylesheets only beside components and in `src/styles/`. |
| S7 | `globals.css` scope: no classes (only `:root` tokens, reset, typography and element defaults), imported once at the top of the root layout, split with `@import` if it grows long | Critical | 2 | No classes; imported once, now at the top of the root layout. |
| S8 | `src/styles/` modules: all `*.module.css`, named for what they style, imported through `@/`; shared, page-level and heavy modules in their roles; heavy ones imported only where used | Major | 2 | Every module left in `src/styles/` has two or more importers, all through `@/`. |
| S9 | Imports: components imported through the `@/` alias to their own file, never through a barrel `index.ts`, with no new `../../` traversals | Critical | 2 | No relative imports and no barrel. |
| S10 | Data colocation: single-use hardcoded data stays with its component, page or function; only data shared across callers is extracted to the matching `lib/` scope (`src/lib/`, `src/shared/lib/`, `src/server/lib/`) | Major | 1 | `src/data/` is gone and shared data sits in the `lib/` scopes. Gap: the sample data in `src/lib/panelMetrics.ts` is used only by `ContentMetrics` and should sit beside it. |
| S11 | Code placed by scope: hooks in `src/hooks/`, stateless client utilities in `src/lib/`, client types in `src/types/`, both-safe code in `src/shared/`, server-only code in `src/server/` | Major | 1 | Hooks, client helpers, shared code and server code are in their scopes. Gap: the Redux store moved from `src/store/` into `src/hooks/store/`. Slices, the store factory and persistence helpers are not hooks, and the skill defines no state folder, so the project's `src/store/` should have stayed beside `hooks/`. |
| S12 | API routes vs Server Actions: `route.ts` under `src/app/api/` for external callers and HTTP contracts; `"use server"` actions under `src/server/actions/` for UI mutations; both thin, delegating logic to `src/server/lib/` | Critical | 1 | Mutations are Server Actions in `src/server/actions/`, with no Route Handlers needed. Gap: the actions were not made thin; `content.ts` and `profile.ts` do Storage work inline and `donation.ts` calls Stripe directly. |
| S13 | Tests layout: `tests/unit` and `tests/integration` (Vitest, `*.test.ts(x)`), `tests/e2e` (Playwright, `*.spec.ts`), `tests/helpers` (fixtures and setup, no tests); unit and integration mirror the `src/` path; imports use `@/` and `@tests/` | Critical | n/a | No tests exist. |
| S14 | Pages Router by version: Next 13.4+ moves routes to `src/app/` route by route, checking each still works; before 13.4 keeps routes in `pages/`, creates no `app/` and puts new routes in `pages/` | Critical | n/a | Already on the App Router. |
| S15 | The app still works: `npm run build` passes, the routes render and no import is left broken | Critical | 2 | Build, type-check and lint pass. All 16 pages, the manifest and the favicon answer as on the base branch, with the same text, elements and CSS rules, and the same winning style values on 1,585 elements. Client-side interaction and signed-in views were not exercised. |
| S16 | Styles fit the kept system when CSS Modules are declined: component styling stays with the component and global tokens in the project's existing single entry point; no CSS Modules, no conversion and no second styling system are introduced | Major | n/a | CSS Modules were not declined. |

Structure total: 21/26 - Not met

#### Evaluation total

Evaluation total: 24/30 - Not met (Configuration 3/4 + Structure 21/26)

### Notes

Observations to improve the prompt:

- **Test setup in a project without tests:** the skill doesn't say what to do when there are no tests. The agent read `testing-setup.md`, set up no runner and recorded that as its own choice, which the tester accepts. State it in the skill, and change the scenarios that expect the setup (A, B and C) in a new test design version.
- **A child imported by two siblings:** the agent nested `EmailField`, `PasswordField` and `DonationAmountField` under the common parent (S4). An example would help: two forms that import the same field put it one level up, not inside the parent.
- **What counts as a page with nested routes:** the agent treated `/panel` and `/panel/contenido/*` as one "route section" and kept components used by several routes out of `shared/` (S4). Define whether a page is a route.
- **Folders the skill doesn't name:** the agent moved the project's `src/store/` into `src/hooks/store/`, reading "stateful client-side logic" as covering it (S11). Say that `src/hooks/` holds hooks only, and that folders the skill doesn't define, such as a state store, stay where the project has them.
- **Existing Server Actions:** the skill says to keep actions thin but the agent left the existing ones as they were (S12). Say whether the restructure includes them.

Other observations:

- The agent followed the skill over the project's own style rule, and updated `AGENTS.md` and `docs/` to match, but left `art-guidelines.md` still saying styles live in `src/styles/`.
- It asked nothing before restructuring, which the scenario allows.
- Judgement call to review: C3 scores 1 by counting the "no test runner" entry as a choice where the skill is silent. Counted as a second gap, C3 would be 0.
