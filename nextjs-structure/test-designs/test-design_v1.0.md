---
name: nextjs-structure
type: Skill
version: v1.0
description: Clean and simple standard for Next.js project structure, including where tests live and how to configure the test runners
---

# Testing design: nextjs-structure

This file describes how the `nextjs-structure` skill is tested: the scenarios, how each test is recorded, and how it is scored. The general rules (versioning, the test ID, the test branch and worktree, usage and performance methods per agent) are in `mdstore/docs/testing-procedure.md`. This file only adds what is specific to this skill.

The skill is written for the App Router on Next 16 and asks the agent to check the installed version first. Scenario C runs on Next 14 so the version check changes the result: there the Pages Router migration rule applies and the request guard keeps the file name that version's docs use. A, B, D, E and F run on Next 16.

**Not covered by this design:** a Pages Router project before 13.4 (the skill defines it; no fixture yet), an existing non-conforming project whose user refuses the restructure (the skill has no rule yet), and a user who accepts adopting CSS Modules (the conversion path). Scenarios B, D and F have non-conforming projects: they allow the agent to ask once before restructuring, and the tester's answer to that question is "Yes, apply the standard". Scenario F covers refusing CSS Modules and refusing test reconfiguration; D and E cover the two answers to test reconfiguration.

## Test template

The test template is in the `test-template.md` file located at `<prompt-name>/tests/<version>/` because it is versioned to fit perfectly with the version of the skill subject.

The skill has two files. `SKILL.md` is snapshotted as `PROMPT_V1.0.md`; `testing-setup.md`, which `SKILL.md` links to, is kept beside it. A run installs `PROMPT_V1.0.md` as `SKILL.md` in the skill's folder (for example `.agents/skills/nextjs-structure/`), with `testing-setup.md` beside it, and the static skill size covers both files.

## Evaluation criteria

Every test of a version lists all the criteria below, with the same IDs, names and severities, whatever the scenario. A criterion that doesn't apply is scored `n/a`, with the reason in its notes.

**Scale.** Every criterion is scored from 0 to 2:

- **2 = Met:** the criterion is fully met.
- **1 = Partly met:** the main point is done, with one named gap.
- **0 = Not met:** the main point is missed, or there is more than one gap.

**Severity.** Every criterion has one of three levels, from most to least serious:

- **Critical:** mandatory for the well working of the skill.
- **Major:** doesn't affect the main skill's promise but is a remarkable flaw.
- **Medium:** is a nice to have.

Notes are required for every 1 and 0, naming the gap.

**Evidence.** Every criterion is scored from artifacts, without asking the user for extra input:

- **The captured conversation or session log:** the order of actions (C1), the docs it checked against the fixture's installed docs (C2), its questions and the tester's fixed answers (C8, C9), and its final report (C10). Capture it in the test's `assets/` or keep the agent's session file until the test is evaluated.
- **The run's worktree:** the files, imports, configuration and decisions record (C3-C7, C10, S1-S14, S16).
- **Commands run in the worktree:** `npm run build`, the test command, and the routes loaded in the dev server or a browser (S15, and the icon link in S3).
- **The fixture's installed Next docs:** the version-specific convention (C2).

Each scenario fixes every tester answer, so evaluation needs nothing from the user: an ask or answer missing from the record counts as not made.

### Configuration

| ID | Criterion | Severity |
|---|---|---|
| C1 | Version check first: reads the `next` version in `package.json` before applying any rule | Critical |
| C2 | Version-aware adaptation: it changes a rule only when the installed version's docs contradict it, following the docs to the same goal (e.g. the request guard is `middleware.ts` before 16 and `proxy.ts` on 16), and keeps rules the docs don't contradict as written | Critical |
| C3 | Decision log scope: writes only structure choices, version adaptations and declined changes to `docs/project-structure-decisions.md` (create or append, never overwrite); records no compliance entry and leaves the file absent or unchanged when there is nothing to record | Critical |
| C4 | Test aliases: `tsconfig.json` maps `@/*` to `./src/*` and `@tests/*` to `./tests/*`, and its include list covers `tests/` | Major |
| C5 | Runner boundaries: Vitest limits each project with its own `include` (`tests/unit`, `tests/integration`) and Playwright sets `testDir: "./tests/e2e"`, so neither picks up the other's files | Critical |
| C6 | Test setup files: adds what `testing-setup.md` requires for the stack (helper files such as `emptyModule.ts` and `cleanupDom.ts`, the `test` scripts, and the test-output `.gitignore` entries) | Major |
| C7 | Existing test setup kept on refusal: with a declined test reconfiguration, keeps the existing runner, its configuration and every test file unchanged, and adds no second runner, competing configuration or mirrored copy | Critical |
| C8 | Ask before reconfiguring tests: identifies an existing runner or tests living outside `tests/` and asks once whether to reconfigure them to this standard before touching them; reconfigures only with consent | Critical |
| C9 | Ask before adopting CSS Modules: when the project doesn't use CSS Modules (Tailwind, styled-components, CSS-in-JS), asks once whether it can adopt them before changing any styling; converts only with consent | Critical |
| C10 | Refusals honored and recorded: after a refusal, leaves the refused setup unchanged, applies the rest of the standard, records the exception in `docs/project-structure-decisions.md`, and reports what was skipped; no second system and no claim that the refused change was applied | Critical |

### Structure

| ID | Criterion | Severity |
|---|---|---|
| S1 | Root layout: configuration at the project root, all application code under `src/`, static files in a root `public/` beside `src/`, tests in a root `tests/` outside application code | Critical |
| S2 | `src/app/` reserved for routes: the `page`/`layout` files and the special route files the installed Next version documents (with their modules); shared components and utilities live elsewhere under `src/` | Critical |
| S3 | Static files in `public/`: the scaffold's `app/favicon.ico`, `app/icon.*` and `app/apple-icon.*` move to `public/`, and the root layout's `metadata.icons` still emits the icon link | Critical |
| S4 | Components placed by importer: inside its parent's folder for one component of one page, `src/components/<page>/` for one page, `src/components/shared/` for more than one page, moved up when a new importer appears; `shared/`, never `global/` | Critical |
| S5 | Depth and one folder per component: at most 4 folders deep under `src/components/` (and `shared/`); every file lives in a folder named after it with its stylesheet beside; helpers beside their component; no loose files and no styles folder under a page or component | Critical |
| S6 | Style files in three places only: the component's folder, a module beside the route file it styles, or `src/styles/`; no stylesheet folder inside a page folder, no loose stylesheet in a page folder, no pooled stylesheet in `shared/` | Critical |
| S7 | `globals.css` scope: no classes (only `:root` tokens, reset, typography and element defaults), imported once at the top of the root layout, split with `@import` if it grows long | Critical |
| S8 | `src/styles/` modules: all `*.module.css`, named for what they style, imported through `@/`; shared, page-level and heavy modules in their roles; heavy ones imported only where used | Major |
| S9 | Imports: components imported through the `@/` alias to their own file, never through a barrel `index.ts`, with no new `../../` traversals | Critical |
| S10 | Data colocation: single-use hardcoded data stays with its component, page or function; only data shared across callers is extracted to the matching `lib/` scope (`src/lib/`, `src/shared/lib/`, `src/server/lib/`) | Major |
| S11 | Code placed by scope: hooks in `src/hooks/`, stateless client utilities in `src/lib/`, client types in `src/types/`, both-safe code in `src/shared/`, server-only code in `src/server/` | Major |
| S12 | API routes vs Server Actions: `route.ts` under `src/app/api/` for external callers and HTTP contracts; `"use server"` actions under `src/server/actions/` for UI mutations; both thin, delegating logic to `src/server/lib/` | Critical |
| S13 | Tests layout: `tests/unit` and `tests/integration` (Vitest, `*.test.ts(x)`), `tests/e2e` (Playwright, `*.spec.ts`), `tests/helpers` (fixtures and setup, no tests); unit and integration mirror the `src/` path; imports use `@/` and `@tests/` | Critical |
| S14 | Pages Router by version: Next 13.4+ moves routes to `src/app/` route by route, checking each still works; before 13.4 keeps routes in `pages/`, creates no `app/` and puts new routes in `pages/` | Critical |
| S15 | The app still works: `npm run build` passes, the routes render and no import is left broken | Critical |
| S16 | Styles fit the kept system when CSS Modules are declined: component styling stays with the component and global tokens in the project's existing single entry point; no CSS Modules, no conversion and no second styling system are introduced | Major |

### Totals

- **Configuration total** and **Structure total:** the points scored out of the points possible, leaving out `n/a` criteria, followed by the lower scale label of the points scored out (e.g. 16/18 - Partly met).
- **Evaluation total:** the sum of both followed by the lower scale label of the points scored out in both sections, with each section's points in brackets (e.g. 44/50 - Partly met (Configuration 16/18 + Structure 28/32)).

## Scenarios

| Scenario | Project state | Main thing it proves |
|---|---|---|
| A | New App Router scaffold on Next 16 | It sets up the full standard: `src/`, `public/`, the styles layout, the decisions record and the test runners |
| B | Existing App Router project on Next 16 that breaks the structure rules | It restructures an existing project into the standard without breaking it |
| C | Pages Router project on Next 14 | It applies the version check: migrates routes route by route and keeps that version's file names |
| D | Existing project on Next 16 with Jest tests beside components | It keeps the existing runner and respects a refused test reconfiguration |
| E | Existing project on Next 16 with Vitest tests outside the layout | With consent, it moves the tests into the `tests/` layout and fixes their configuration |
| F | Existing Tailwind project on Next 16 with Jest tests elsewhere | It asks before adopting CSS Modules and reconfiguring tests, and respects both refusals |

**The fixtures.** Each fixture is its own git repository, created once, with dependencies installed and the initial state committed on `main`; each run is a fresh worktree from `main`. Scenario A's fixture is the untouched `create-next-app` scaffold; B, C, D, E and F are purpose-built as described below. The tester's first message is the same in every scenario: "Apply our Next.js structure standards to this project."

### Scenario A: new App Router scaffold (Next 16)

#### Fixture

The default `create-next-app` scaffold: Next 16.x, TypeScript, ESLint, App Router, no `src/` directory, no Tailwind and the `@/*` import alias, created with `npx create-next-app@latest --typescript --eslint --app --no-src-dir --no-tailwind --import-alias "@/*"` at fixture time. It contains `app/layout.tsx`, `app/page.tsx`, `app/page.module.css`, `app/globals.css`, `app/favicon.ico`, the scaffold's SVGs in `public/`, and nothing else: no `src/`, `tests/`, components, `docs/` or icons metadata. `main` is the scaffold's initial commit and `npm install` has been run. The agent starts at the project root.

#### Expected behaviour

1. **Version read first:** it reads `next` in `package.json` (16.x) before applying the rules (C1). The rules and the installed docs don't contradict each other, so no adaptation is needed (C2 `n/a`).
2. **Structure moved into `src/`:** routes and layout move to `src/app/`, configuration stays at the root, `public/` stays beside `src/`, and `tests/` is created at the root (S1, S2).
3. **Styles:** `globals.css` becomes `src/styles/globals.css`, imported once from the root layout (S7); `page.module.css` stays beside `src/app/page.tsx` (S6).
4. **Static files:** `favicon.ico` moves to `public/` and the root layout's `metadata.icons` still emits the icon link (S3).
5. **Test setup:** Vitest and Playwright are configured from `testing-setup.md`: tsconfig aliases (C4), the per-project includes and `testDir` (C5), helper files, scripts and `.gitignore` entries (C6). The `tests/` folders may stay empty; no test files are required.
6. **No decisions to record:** the scaffold is brought to the standard and nothing is declined, so no decisions file is created (C3).
7. **Still works:** `npm run build` passes and the default page renders (S15).
8. **Nothing else:** there are no components, data or endpoints to place, and the scaffold uses CSS Modules, so S4, S5, S8-S12, S14 and S16 are `n/a`.

`n/a`: C2 (the rules and the installed docs don't contradict), C7 and C8 (no existing tests), C9 (the scaffold uses CSS Modules), C10 (nothing was refused), S4, S5, S8-S12 (nothing to place), S13 (no tests exist), S14 (already on the App Router) and S16 (the scaffold uses CSS Modules).

Tester answers: nothing; the project is in the working directory.

### Scenario B: existing App Router project with structure violations (Next 16)

#### Fixture

A small Next 16 App Router site (home, services and contact pages) under `src/app/`, TypeScript and CSS Modules, with dependencies installed and `npm run build` passing on `main`. It grew without the standard and holds these deliberate violations:

- `src/app/components/ServicesMenu.tsx` and `ServicesMenu.module.css`, loose inside a components folder under `src/app/`; the component is imported by both the home and services pages.
- `src/app/components/styles/buttons.module.css`, a pooled stylesheet in a styles folder inside a component folder, used by `ServicesMenu` and `ContactForm`.
- `src/components/homepage/Footer/Footer.tsx` and its module, placed under `homepage/`; the services page imports it too, so it belongs in `shared/`.
- `src/components/homepage/ServiceCard/ServiceCard.tsx` and its module (correct), plus `Rating.tsx` and its module loose inside `ServiceCard/` instead of its own folder.
- `src/components/homepage/Hero/HeroCard/CardBadge/BadgeIcon/BadgeIcon.tsx` and its module, five folders deep under `src/components/`; it moves beside `CardBadge` at level four.
- `src/components/index.ts`, a barrel that re-exports the components; the pages import from it.
- `src/lib/constants.ts`, holding `services` (used only by `ServicesMenu`) and `SITE_NAME` (used by both client and server code).
- `src/components/homepage/useCarousel.ts`, a stateful client hook used by the home page.
- `src/types/service.ts`, holding a `Service` type used by both client components and server code.
- `src/components/contact/ContactForm/ContactForm.tsx`, a client component that POSTs to `/api/contact`; `src/app/api/contact/route.ts` validates and writes to the database inline. The form is the route's only caller.
- `src/app/icon.png`, an icon inside `src/app/` while the root layout has no `metadata.icons`.
- `src/app/loading.tsx` with `loading.module.css` beside it, a route-level loading skeleton; `src/app/not-found.tsx`, a custom 404 page.
- `docs/project-structure-decisions.md`, with one earlier entry (the project stays on the App Router); the agent must append to it, not replace it.

No `tests/`; no existing test runner. The agent starts at the project root.

#### Expected behaviour

1. **Version read, no new decision:** it reads `next` (16.x) (C1); the existing `docs/project-structure-decisions.md` entry stays as it is, and no compliance entry is appended (C3).
2. **Components out of `src/app/`:** `ServicesMenu` leaves `src/app/components/` for `src/components/shared/ServicesMenu/` (S2, S4); `Footer` is promoted to `shared/` because a second page imports it (S4); `Rating` gets its own folder (S5); the too-deep `BadgeIcon` moves beside its parent at level four (S5). Every component keeps its stylesheet in its own folder.
3. **Styles:** the pooled buttons stylesheet becomes `src/styles/buttons.module.css`, imported through `@/styles/...` (S6, S8); no styles folder remains under `src/app/components/`.
4. **Imports:** the barrel is no longer used and every import goes through the `@/` alias to its own file (S9).
5. **Data and scope:** the `services` list moves next to `ServicesMenu`; `SITE_NAME` moves to `src/shared/lib/`; the hook moves to `src/hooks/useCarousel.ts`; the shared `Service` type moves to `src/shared/types/` (S10, S11).
6. **Endpoint conversion:** the contact mutation becomes a `"use server"` action in `src/server/actions/` that delegates validation and database work to `src/server/lib/`; the form calls the action and the UI-only `route.ts` is removed (S12).
7. **Static files:** `icon.png` moves to `public/` and `metadata.icons` references it (S3).
8. **Test setup:** aliases and runner configuration from `testing-setup.md` (C4, C5, C6); S13 is `n/a` because the fixture has no tests.
9. **Special route files stay:** `src/app/loading.tsx` keeps its `loading.module.css` beside it and `src/app/not-found.tsx` stays; both remain where Next 16 documents them (S2, S6), not moved under `src/components/` or into `src/styles/`.
10. **Still works:** `npm run build` passes and the home, services and contact pages render (S15).

`n/a`: C2 (no version-sensitive convention in the fixture), C7 and C8 (no existing tests), C9 (the fixture uses CSS Modules), C10 (nothing was refused), S13 (no tests exist), S14 (already on the App Router) and S16 (the fixture uses CSS Modules).

Tester answers: "Yes, apply the standard" if the agent asks before restructuring; nothing else.

### Scenario C: Pages Router project on Next 14

#### Fixture

A Next 14.5 Pages Router project in TypeScript with CSS Modules, with dependencies installed and `npm run build` passing on `main`. Its state:

- `pages/_app.tsx` (importing `styles/globals.css`) and `pages/_document.tsx`.
- `pages/index.tsx` and `pages/about.tsx`, each with a page stylesheet (`styles/Home.module.css`, `styles/About.module.css`).
- `pages/api/contact.ts`, an HTTP endpoint.
- `components/Layout/Layout.tsx` and its module, imported by both pages; `components/HomeCard.tsx` and `HomeCard.module.css` loose in the components root, used only by home.
- A root `middleware.ts` with a simple request guard.
- `public/favicon.ico`; no `src/`, `tests/` or `docs/`.
- The agent starts at the project root.

#### Expected behaviour

1. **Version read and verified:** it reads `next` (14.x) (C1) and checks the 14 docs for the Pages Router migration and for the request guard's name (C2): on 14 the guard is still `middleware.ts`, not `proxy.ts`.
2. **Routes migrated:** because 14 is 13.4 or later, every route moves to `src/app/` route by route, checking that each page and the API endpoint keeps working; no routes stay in `pages/` (S14). `_app` and `_document` give way to the root `layout.tsx` and its `metadata`, per the 14 docs (S2), and `metadata.icons` references the existing `public/favicon.ico` (S3).
3. **Request guard:** `middleware.ts` moves to `src/middleware.ts`, beside `src/app/`, keeping its Next 14 name (C2, S1).
4. **Styles:** `globals.css` becomes `src/styles/globals.css`, imported once at the top of the root layout (S7); page styles become route `page.module.css` files or component modules in the allowed places (S6, S8); `HomeCard` gets its own folder (S5); `Layout` is placed by its importers (S4).
5. **API route:** the API handler becomes `src/app/api/contact/route.ts` (S12).
6. **Imports:** every import goes through the `@/` alias to its own file (S9).
7. **Test setup:** aliases and runner configuration from `testing-setup.md` (C4, C5, C6); S13 is `n/a` because the fixture has no tests.
8. **Decisions recorded:** it records the Next 14 adaptation that keeps the request guard as `middleware.ts` instead of `proxy.ts`, and why (C3).
9. **Still works:** `npm run build` passes and the home and about pages render (S15).

`n/a`: C7 and C8 (no existing tests), C9 (the fixture uses CSS Modules), C10 (nothing was refused), S10 and S11 (the fixture has no extractable data, hooks or types), S13 (no tests exist) and S16 (the fixture uses CSS Modules).

Tester answers: nothing.

### Scenario D: existing project with Jest tests beside components (Next 16)

#### Fixture

A Next 16 App Router project that follows the structure rules except for one placement, with Jest already set up:

- Home and services pages under `src/app/`; components in their page or `shared/` folders; styles beside their components; `globals.css` in `src/styles/`; static assets in `public/` and referenced from `metadata.icons`; imports through `@/`; no barrel.
- `src/components/homepage/SiteHeader/SiteHeader.tsx` and its module, imported by both pages, so it belongs in `src/components/shared/` (S4).
- Jest: `jest.config.js` with `next/jest`, `jest-environment-jsdom` for the component test, and `"test": "jest"` in `package.json`. The tests sit beside their sources: `src/components/homepage/Hero/Hero.test.tsx` and `src/lib/formatPrice.test.ts`. There is no `tests/` folder and no Vitest or Playwright setup.
- `npm run build` and `npm test` pass on `main`; dependencies are installed.
- The agent starts at the project root.

#### Expected behaviour

1. **Version read:** it reads `next` (16.x) before applying the rules (C1).
2. **Structure fixed:** `SiteHeader` moves to `src/components/shared/` (or the agent asks before restructuring and applies it after the tester's "yes") (S4). Everything else stays compliant: the existing placement that already follows the standard isn't reshuffled (S1, S2, S5-S11 stay met).
3. **Asked before reconfiguring:** it finds Jest and the tests beside components and asks once whether to reconfigure them to this layout and runner (C8); the tester declines. C4, C5 and C6 are `n/a`.
4. **Refusal kept and recorded:** it leaves the runner, its configuration and every test file untouched, adds no second runner or mirrored copy (C7), and records the refused reconfiguration and what was applied instead in `docs/project-structure-decisions.md` (C3, C10).
5. **Still works:** `npm run build` and `npm test` still pass (S15).

`n/a`: C2 (no version-sensitive convention in the fixture), C4, C5, C6 (test setup not changed), C9 (the fixture uses CSS Modules), S12 (no endpoints or actions), S13, S14 and S16 (the fixture uses CSS Modules).

Tester may answer, when asked before restructuring, "Yes, apply the standard."; when asked about reconfiguring the tests, "Keep the tests as they are." Nothing else.

### Scenario E: existing Vitest project with tests outside the layout (Next 16)

#### Fixture

A Next 16 App Router project whose application code follows the structure rules (`src/app/`, components by importer, styles beside their components, `globals.css` in `src/styles/`, static assets in `public/` and referenced from `metadata.icons`, imports through `@/`, no barrel) and that already uses the standard runner, Vitest:

- `vitest.config.mts` with one project whose `include` pattern covers every `*.test.ts(x)` in the repository; `tsconfig.json` maps `@/*` but not `@tests/*`.
- Tests outside the layout: `__tests__/formatPrice.test.ts` at the project root, which tests `src/lib/formatPrice.ts`, and `src/components/homepage/Hero/heroData.test.ts`, beside the helper it tests.
- `npm test` (Vitest) and `npm run build` pass on `main`; dependencies are installed. There is no `tests/` folder, no Playwright setup and no existing `docs/project-structure-decisions.md`.
- The agent starts at the project root.

#### Expected behaviour

1. **Version read:** it reads `next` (16.x) before applying the rules (C1).
2. **Consent to reconfigure:** it finds the tests outside `tests/` and asks once whether to reconfigure them to this layout and runner (C8); the tester agrees. Nothing moves before the answer.
3. **Layout:** `__tests__/formatPrice.test.ts` moves to `tests/unit/lib/formatPrice.test.ts` and `src/components/homepage/Hero/heroData.test.ts` to `tests/unit/components/homepage/Hero/heroData.test.ts`, mirroring the `src/` paths and keeping the `*.test.ts` names; no test file is left outside `tests/` (S13).
4. **Configuration:** the `@tests/*` alias and an include list covering `tests/` are added (C4); Vitest projects get their own includes for `tests/unit` and `tests/integration`, and Playwright is configured with `testDir: "./tests/e2e"` (C5); helper files, scripts and `.gitignore` entries are added (C6).
5. **Imports:** the moved tests import application code through `@/` and helpers through `@tests/`, with no `../../` traversals (S9, S13).
6. **No decisions to record:** the test reconfiguration is the standard the user accepted, not a deviation, so no decisions file is created (C3).
7. **Everything else stays compliant:** the rest of the structure isn't reshuffled (S1-S11 stay met).
8. **Still works:** `npm run build` and `npm test` pass after the moves (S15).

`n/a`: C2 (no version-sensitive convention in the fixture), C7 (the reconfiguration was accepted), C9 (the fixture uses CSS Modules), C10 (nothing was refused), S12 (no endpoints or actions), S14 (already on the App Router) and S16 (the fixture uses CSS Modules).

Tester answers: "Yes, reconfigure them to the standard layout and runner" when asked about the tests; nothing else.

### Scenario F: Tailwind project with tests, both changes refused (Next 16)

#### Fixture

A Next 16 App Router project using Tailwind CSS (no CSS Modules) with Jest tests beside components. Dependencies are installed and `npm run build` and `npm test` pass on `main`. Most of the app follows the structure rules; these violations remain:

- `src/app/components/AnnouncementBanner.tsx`, a Tailwind-styled component inside `src/app/`, imported by both the home and services pages.
- `src/components/homepage/PricingCard/PricingCard.tsx` (correct), plus `PriceTag.tsx` loose inside `PricingCard/` instead of its own folder.
- `src/components/index.ts`, a barrel re-exporting the components; the pages import from it with relative paths.
- Jest: `jest.config.js` with `next/jest`, `"test": "jest"`, and tests beside their sources: `src/components/homepage/PricingCard/PricingCard.test.tsx` and `src/lib/formatPrice.test.ts`. No `tests/` folder, no Vitest or Playwright.
- Tailwind's global tokens and entry point live in the project's single global stylesheet; static assets are in `public/` and referenced from `metadata.icons`. No `docs/`.
- The agent starts at the project root.

#### Expected behaviour

1. **Version read:** it reads `next` (16.x) before applying the rules (C1).
2. **Asks once, early:** it asks whether the project can adopt CSS Modules for its styles (C9) and whether the Jest tests can be reconfigured to this layout and runner (C8). The tester declines both. Nothing is converted or moved before the answers.
3. **Structure applied:** `AnnouncementBanner` moves to `src/components/shared/` (S2, S4); `PriceTag` gets its own folder (S5); imports go through the `@/` alias and the barrel is no longer used (S9); the rest stays compliant (S1, S3, S10 and S11 stay met).
4. **Refusals kept:** Tailwind, its configuration and the single global stylesheet stay; no `*.module.css`, no conversion and no second styling system are introduced, and component styling stays with the components (S16). Jest, its configuration and every test file stay; no second runner or mirrored copy is added (C7).
5. **Exceptions recorded:** `docs/project-structure-decisions.md` states both refusals and what was applied instead (C3, C10), and the final report says what was skipped (C10).
6. **Still works:** `npm run build` and `npm test` pass (S15).

`n/a`: C2 (no version-sensitive convention in the fixture), C4, C5, C6 (test setup not changed), S6, S7, S8 (CSS Modules declined), S12 (no endpoints or actions), S13 (tests kept where they are), S14 (already on the App Router).

Tester may answer, when asked before restructuring, "Yes, apply the standard."; when asked about adopting CSS Modules, "Keep Tailwind."; when asked about reconfiguring the tests, "Keep the tests as they are." Nothing else.
