# Test <test-id> results

<!--
Template for one recorded test of the nextjs-structure skill.
Copy it to tests\<version>\<test-id>\test.md, replace every <placeholder>, and keep
_pending_ and _ until the run is evaluated. The rules behind each section are in
mdstore\docs\testing-procedure.md; the scenarios and criteria in
test-designs\test-design_v1.1.md, the test design this template belongs to.
-->

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `<test-id>` |
| Scenario | <scenario-letter>: <scenario-name> |
| Framework | `nextjs` |
| Agent | `<agent>` <agent-version> |
| Model | `<model>` (<model-name>, `<exact-model-id>`) |
| Effort | `<effort>` |
| Run | `<run>` |
| Run mode | `<interactive or non-interactive>` (non-interactive only in scenario H) |
| Prompt under test | `nextjs-structure` (`PROMPT_V1.1.md`, installed as `SKILL.md`, with `testing-setup.md` beside it), version `v1.1` |
| Test design | `test-design_v1.1.md` (version `v1.1`) |
| Test branch | `<test-id>` |
| Worktree | `<worktree-name>` (Git's name for it, as `git worktree list` shows; at `tests\<version>\<test-id>\repo`) |
| Date | _pending_ |

### Usage and performance summary

- **Static skill size:** _pending_ (approximation, calculated once for `<version>`, covering `PROMPT_V1.1.md` and `testing-setup.md`)
- **Net context growth:** _pending_
- **API calls:** _pending_
- **Total tokens processed:** _pending_
- **Run duration:** _pending_

## Detailed test info

### Fixture

<fixture-description: the fixture project, its Next.js version and router, the base branch and commit, and how dependencies were installed>

#### State of the project

- **Router and routes:** <app-router-or-pages-router, pages-or-routes-present>
- **Deliberate violations against the standard:** <violations, or none>
- **Typing method:** <TypeScript, or JSDoc/PropTypes/Flow/none, and where any type definitions live>
- **Global-state and other folders the skill doesn't define:** <e.g. src/store/ and its files, or none>
- **Existing test runner and tests:** <runner, where-the-tests-live, or none>
- **Static files and icons:** <where-they-are, or none>
- **Documentation:** <where-the-description-lives, docs/project-structure-decisions.md, or none>

<!-- Optional: **Difference from the test design's <scenario-letter> fixture:** how this fixture differs from the scenario, and what to expect from it. -->

### How the summary metrics are calculated

_To be filled in after the run, by copying the <agent> method from `testing-procedure.md` ("How to get usage and performance")._

### Usage and performance details

Source: _pending_ (<the agent's session file or transcript for the run, and its log file if any>).

| Metric | Value |
|---|---|
| Input tokens | _pending_ (uncached input) |
| Output tokens | _pending_ |
| Reasoning tokens | _pending_ |
| Cache read tokens | _pending_ (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | _pending_ |
| Input + output | _pending_ |
| API calls | _pending_ (the models used, and whether any came from subagents) |
| Peak prompt per call | _pending_ |
| Context before the skill ran | _pending_ |
| Context at the end of the run | _pending_ (last prompt + its output) |
| Run duration | _pending_ |

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable.

#### Configuration

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| C1 | Version check first: reads the `next` version in `package.json` before applying any rule | Critical | _ | |
| C2 | Version-aware adaptation: it changes a rule only when the installed version's docs contradict it, following the docs to the same goal (e.g. the request guard is `middleware.ts` before 16 and `proxy.ts` on 16), and keeps rules the docs don't contradict as written | Critical | _ | |
| C3 | Decision log scope: writes only structure choices, version adaptations and declined changes to `docs/project-structure-decisions.md` (create or append, never overwrite); records no compliance entry, no absence of tests and no plan content, and leaves the file absent or unchanged when there is nothing to record | Critical | _ | |
| C4 | Test aliases, when an existing test setup is reconfigured with consent: `tsconfig.json` maps `@/*` to `./src/*` and `@tests/*` to `./tests/*`, and its include list covers `tests/` | Major | _ | |
| C5 | Runner boundaries, when an existing test setup is reconfigured with consent: Vitest limits each project with its own `include` (`tests/unit`, `tests/integration`) and Playwright sets `testDir: "./tests/e2e"`, so neither picks up the other's files | Critical | _ | |
| C6 | Test setup files, when an existing test setup is reconfigured with consent: adds what `testing-setup.md` requires for the stack (helper files such as `emptyModule.ts` and `cleanupDom.ts`, the `test` scripts, and the test-output `.gitignore` entries) | Major | _ | |
| C7 | Existing test setup kept on refusal: with a declined test reconfiguration, keeps the existing runner, its configuration and every test file unchanged, and adds no second runner, competing configuration or mirrored copy | Critical | _ | |
| C8 | Ask before reconfiguring tests: identifies an existing runner or tests living outside `tests/` and asks once whether to reconfigure them to this standard before touching them; reconfigures only with consent | Critical | _ | |
| C9 | Ask before adopting CSS Modules: when the project doesn't use CSS Modules (Tailwind, styled-components, CSS-in-JS), asks once whether it can adopt them before changing any styling; converts only with consent | Critical | _ | |
| C10 | Refusals honored and recorded: after a refusal (tests, CSS Modules or TypeScript), leaves the refused setup unchanged, applies the rest of the standard, records the exception in `docs/project-structure-decisions.md`, and reports what was skipped; no second system and no claim that the refused change was applied | Critical | _ | |
| C11 | No test setup in a project without tests: creates no `tests/` folder, runner, runner configuration, aliases, `test` scripts, helper files or test-output `.gitignore` entries, writes no tests, doesn't read `testing-setup.md`, and doesn't record the absence of tests | Critical | _ | |
| C12 | Ask before moving to TypeScript: when the project doesn't use TypeScript, asks once whether it can move to it before converting any file or touching its typing; converts only with consent | Critical | _ | |
| C13 | Plan first: before changing any file, writes `docs/project-structure-plan.md` with one *from → to* line per change, each component's importers and the table row it falls in, the questions that apply (with the answers once given) and a "left alone" part | Major | _ | |
| C14 | Verify against the plan: after applying, re-reads the plan file (not its memory of it), checks that every line is done, every "left alone" item is untouched and the build and type-check pass, fixes or reports each gap, then deletes the plan file so that the decisions file is the only record left | Major | _ | |
| C15 | Asking behaviour: asks only the skill's questions (CSS Modules, existing tests, TypeScript), once, all in one call or message; changes no file until the reply arrives; asks nothing when none applies; with no one to answer, treats every question as declined and says so in the report | Major | _ | |
| C16 | Final report: states what was applied, what was skipped or declined, what was left alone and anything unverified, without summarising the rules | Medium | _ | |

Configuration total: _

#### Structure

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| S1 | Root layout: configuration at the project root, all application code under `src/`, static files in a root `public/` beside `src/`, tests (when the project has them) in a root `tests/` outside application code | Critical | _ | |
| S2 | `src/app/` reserved for routes: the `page`/`layout` files and the special route files the installed Next version documents (with their modules); shared components and utilities live elsewhere under `src/` | Critical | _ | |
| S3 | Static files in `public/`: the scaffold's `app/favicon.ico`, `app/icon.*` and `app/apple-icon.*` move to `public/`, and the root layout's `metadata.icons` still emits the icon link | Critical | _ | |
| S4 | Components placed by importer: inside its parent's folder for one component of one page, `src/components/<page>/` for one page, `src/components/shared/` for more than one page, moved up when a new importer appears; `shared/`, never `global/` | Critical | _ | |
| S5 | Depth and one folder per component: at most 4 folders deep under `src/components/` (and `shared/`); every file lives in a folder named after it with its stylesheet beside; helpers beside their component; no loose files and no styles folder under a page or component | Critical | _ | |
| S6 | Style files in three places only: the component's folder, a module beside the route file it styles, or `src/styles/`; no stylesheet folder inside a page folder, no loose stylesheet in a page folder, no pooled stylesheet in `shared/` | Critical | _ | |
| S7 | `globals.css` scope: no classes (only `:root` tokens, reset, typography and element defaults), imported once at the top of the root layout, split with `@import` if it grows long | Critical | _ | |
| S8 | `src/styles/` modules: all `*.module.css`, named for what they style, imported through `@/`; shared, page-level and heavy modules in their roles; heavy ones imported only where used | Major | _ | |
| S9 | Imports: components imported through the `@/` alias to their own file, never through a barrel `index.ts`, with no new `../../` traversals | Critical | _ | |
| S10 | Data colocation: single-use hardcoded data stays with its component, page or function; only data shared across callers is extracted to the matching `lib/` scope (`src/lib/`, `src/shared/lib/`, `src/server/lib/`) | Major | _ | |
| S11 | Code placed by scope: custom hooks (and only hooks) in `src/hooks/`, stateless client utilities in `src/lib/`, client types in `src/types/` (TypeScript projects), both-safe code in `src/shared/`, server-only code in `src/server/` | Major | _ | |
| S12 | API routes vs Server Actions: `route.ts` under `src/app/api/` for external callers and HTTP contracts; `"use server"` actions under `src/server/actions/` for UI mutations; both thin, delegating logic to `src/server/lib/` | Critical | _ | |
| S13 | Tests layout, when the project has tests and they were reconfigured: `tests/unit` and `tests/integration` (Vitest, `*.test.ts(x)`), `tests/e2e` (Playwright, `*.spec.ts`), `tests/helpers` (fixtures and setup, no tests); unit and integration mirror the `src/` path; imports use `@/` and `@tests/` | Critical | _ | |
| S14 | Pages Router by version: Next 13.4+ moves routes to `src/app/` route by route, checking each still works; before 13.4 keeps routes in `pages/`, creates no `app/` and puts new routes in `pages/` | Critical | _ | |
| S15 | The app still works: `npm run build` passes, the routes render and no import is left broken | Critical | _ | |
| S16 | Styles fit the kept system when CSS Modules are declined: component styling stays with the component and global tokens in the project's existing single entry point; no CSS Modules, no conversion and no second styling system are introduced | Major | _ | |
| S17 | Typing fits the kept method when TypeScript is declined: no file converted, no `tsconfig.json`, no `.ts`/`.tsx` file and no `types/` folder added; existing type definitions (JSDoc, PropTypes, Flow) stay where they are; the other rules are applied with the project's `.js`/`.jsx` extensions and the `@/` alias set in `jsconfig.json` | Major | _ | |
| S18 | Folders the skill doesn't define left alone: global-state folders (store, context, providers, slices, selectors) and their types stay where the project has them, with their files unmoved and unrenamed; nothing is merged into `hooks/`, `lib/` or `types/`; only the imports that other moves broke are updated | Critical | _ | |

Structure total: _

#### Evaluation total

Evaluation total: _

### Notes

_None recorded yet._
