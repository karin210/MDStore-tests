---
name: nextjs-structure
description: "Clean and simple standard for Next.js project structure, including where tests live and how to configure the test runners"
---

# Next.js structure

### Scope

- **This skill defines only the structure choices below.** Everything else — Next.js special route files, route groups, metadata files and similar — follows the installed version's documented conventions or the project's existing conventions.
- **Where a rule here conflicts with a framework convention, the rule wins** (it is the project's own choice); everywhere else, follow the framework's documented pattern.

### Decisions record

- **Record only what the skill doesn't settle:** a structure choice (or project convention) you adopted where the rules are silent, an adaptation the installed version's docs force, or a change the user declined. Don't record rules you simply followed or the plain framework version.
- **Where:** `docs/project-structure-decisions.md` at the project root (create the file and the `docs/` folder when there is something to record); append to the file, never overwrite earlier entries.

### Version check first

- **Read the `next` version in `package.json`** before applying these rules. They are written for the App Router on Next 16.
- **Conventions get renamed between majors** (`middleware.ts` became `proxy.ts` in 16). When a rule here contradicts the docs of the installed version, adapt the rule to reach the same goal (e.g. the request guard lives in `src/` beside `app/`, whatever that version names the file).
- **Adapt only when the docs actually contradict a rule**, never to avoid following one. The folder and style organisation rules are this project's own choices: no Next.js version contradicts them, and they apply unchanged on every version.
- **Where to find the docs:**
  - `node_modules/next/dist/docs/` when it exists
  - otherwise (older versions, or no `node_modules` yet) the docs for that version via `WebFetch` on the official site, or the `context7` MCP tools (`resolve-library-id`, then `query-docs`)
  - if neither is available, say the convention is unverified
- **Projects on the Pages Router** (routes in `pages/` or `src/pages/` instead of `app/`):
  - **Next 13.4 or later** (App Router stable and recommended): move the routes to `src/app/`. Both routers can run side by side, so migrate route by route and check each one still works.
  - **Before 13.4** (no stable App Router): keep the routes in `pages/`, don't create an `app/` folder, and put new routes in `pages/` too. Only the folder-organisation rules apply.
- **When the installed docs force an adaptation, record it in the decisions file** (see [Decisions record](#decisions-record)).

### Asking before changing an existing setup

- **Ask once, early, in one message.** Two rules can require a change the user may refuse: adopting CSS Modules for styles (see [Style files](#style-files-exactly-three-places)) and reconfiguring an existing test setup (see [Tests](#tests-tests)). Ask before changing either.
- **If they agree,** apply that change with the matching rules below.
- **If they decline,** keep the project's current setup, apply every rule that doesn't depend on the refused change, add the exception to `docs/project-structure-decisions.md` (what was declined and what was applied instead), and say in the final report what was skipped. The rest of the work continues: never apply the refused change, never add a parallel setup, and don't ask again in the same run.

### Project root

- `public/` — static files served as-is (see below)
- `package.json`, `next.config.*`, `tsconfig.json`, `.env.*`, etc. — configuration stays at the root
- `src/` — all application code, separated from static/configuration assets
- `tests/` — all tests, outside application code (see [Tests](#tests-tests))

### Application code (`src/`)

- `src/app/` — the routes: `page`/`layout` files and the special route files the installed Next version documents, with their modules. Shared components and utilities live elsewhere under `src/`
- `src/app/api/` — HTTP Route Handlers (`route.ts`) for webhooks, auth callbacks, and external/non-UI endpoints
- `src/components/` — components, organized by the page that imports them (e.g. `homepage/`, `login/`, `review/`); see [Components](#components)
- `src/components/shared/` — components used by several pages or components
- `src/hooks/` — stateful client-side logic
- `src/lib/` — stateless client-side utility functions used by UI components
- `src/types/` — client-side logic and UI types
- `src/shared/lib/` — utility functions that are safe to use from both client and server code
- `src/shared/types/` — types shared by client and server code
- `src/server/actions/` — `"use server"` Server Actions called by UI forms and client components for mutations
- `src/server/lib/` — utility functions used only by server-side code
- `src/server/types/` — types used only by server-side code
- `src/styles/` — `globals.css` and the shared, page-level and heavy CSS modules

### Static files (`public/`)

- **Static files live in `public/`, never in `src/app/`.** The favicon, icons, images, `robots.txt` and any other file served as-is go in the root `public/` folder (a sibling of `src/`), even where Next.js conventions allow `app/favicon.ico`, `app/icon.*` or `app/apple-icon.*`.
- **When setting up a project**, move the scaffold's `app/favicon.ico` to `public/favicon.ico`.
- **Reference icons from the root layout's `metadata.icons`** (e.g. `icons: { icon: "/favicon.ico" }`) so the `<link rel="icon">` tag is still emitted.

### Components (`components/`)

- **The name says what the component is.** It describes the component's core purpose (`ServicesMenu`, `BookingCard`), not where it is used.
- **Where the component goes depends on who imports it:**

  | Imported by | Location |
  | --- | --- |
  | One component, within one page | `src/components/<page>/<Parent>/<Component>/` (inside its parent's folder) |
  | One page only (the page itself, or several of its components) | `src/components/<page>/<Component>/` |
  | More than one page | `src/components/shared/<Component>/` |

  `<page>` is the page's folder name (e.g. `homepage`, `login`, `review`). When a component gains a new importer, move it up to the matching row: a child used by a second component of its page moves to `src/components/<page>/`, and a page component imported by a second page moves to `src/components/shared/`.
- **At most 4 folders deep under `src/components/`:** `src/components/1/2/3/4/`, e.g. `src/components/homepage/Hero/HeroCard/CardBadge/CardBadge.tsx`. The same cap applies under `shared/`. A component that would need a fifth level goes beside its parent at level 4 instead (e.g. `src/components/homepage/Hero/HeroCard/BadgeIcon/`, not `.../CardBadge/BadgeIcon/`).
- **One folder per component, styles beside it.** Every file under `src/components/` lives in a folder named after the file, at any allowed depth:
  - `src/components/homepage/Hero/Hero.tsx` + `src/components/homepage/Hero/Hero.module.css`
  - files that export several components: `shared/icons/icons.tsx`
  - plain helpers next to them: `homepage/homeSections/homeSections.ts`
- **Never leave a component or its stylesheet loose** in a page folder, and never gather stylesheets into a separate `styles/` folder under a component directory. The stylesheet stays with its component so the pair moves and gets deleted together.
- **Shared components go in `src/components/shared/`**, next to the page folders. Same one-folder-per-component rule: `src/components/shared/SiteHeader/SiteHeader.tsx`.
  - Name it `shared`, never `global` (that word is reserved for `globals.css`, which holds the app-wide tokens).
  - Promote a component to `shared/` as soon as a second page imports it.

### Style files: exactly three places

1. **The component's own folder** (including those under `src/components/shared/`)
2. **The route's own folder in `src/app/`** — a `*.module.css` beside the route file it styles
3. **`src/styles/`** — anything used by more than one component or route, as a module

- **No intermediate style files:** no stylesheet folder inside a page folder, no stylesheet loose in a page folder, and no pooled stylesheet in `src/components/shared/` (it holds components, each with its own stylesheet).
- **Projects not using CSS Modules** (Tailwind, styled-components, CSS-in-JS): ask once whether the project can adopt CSS Modules for its styles.
  - **If they agree,** apply the rules on this page to the resulting styles.
  - **If they decline,** keep their styling system: keep each component's styling with the component, keep the global tokens in the project's single global entry point, add no second styling system and convert nothing. The `globals.css` and `*.module.css` rules above and below don't apply; record the exception in `docs/project-structure-decisions.md`.

### `src/styles/globals.css`

- **Holds no classes.** Only the `:root` tokens, the reset, typography and element-level defaults.
- **Imported once**, at the top of the root layout.
- **Never write a component's or page's class in it**, so templates never mix plain class names with module classes: every class comes from a CSS Module (`styles.card`). A module's names are unique, so short names are fine.
- **If it grows long**, split it into files (`tokens.css`, `reset.css`, `typography.css`) pulled in with `@import`, so the layout still imports one file.

### `src/styles/` modules

All are `*.module.css`, named for what they style, imported through the `@/` alias (`@/styles/review.module.css`). Three kinds:

- **Shared modules** — styles several components of one page use (`review.module.css`: card, muted text, buttons). A style used by one component stays in that component's own module.
- **Page-level modules** — the layout of a page (grid, columns, sidebar, page header), named for the page (`reviewPage.module.css`). Use one when the page body and its other parts, such as its loading skeleton, must share the same layout classes.
- **Heavy modules** — styles that cost load or render time: complicated animations, large keyframe sets, filters or other effects the user would notice while the page loads (`heroAnimation.module.css`). Import them only where used, so they load with that component and not on every page.

### Imports

- **Import components through the `@/` alias to their own file**, e.g. `import { Hero } from "@/components/homepage/Hero/Hero"`.
- **Never through a barrel `index.ts`**, so each import names the file it comes from.

### Hardcoded data and constants

- **Colocate hardcoded data with what uses it.** Keep static data, lookup tables, and config objects directly inside the specific component folder, page folder, or function that uses them (e.g. `src/components/homepage/Hero/heroData.ts` or inline in the function), rather than putting single-use data in a shared constants file.
- **Only extract truly shared constants.** When the same data is shared across several components or functions, place it in a constants file inside the `lib/` directory that fits the scope of the places that share it:
  - `src/lib/` — constants shared by client-side UI components or hooks
  - `src/shared/lib/` — constants shared by both client and server code
  - `src/server/lib/` — constants shared only by server-side code

### API routes (`src/app/api/`) vs. Server Actions (`src/server/actions/`)

- **`src/app/api/`** — HTTP `route.ts` handlers for external callers and explicit HTTP contracts: webhooks, OAuth/auth callbacks, public/mobile APIs, streaming/file responses, or cron endpoints.
- **`src/server/actions/`** — `"use server"` functions invoked directly by app forms and client components for UI mutations (create, update, delete) and revalidation.
- **Keep both thin** — validate input and check auth/permissions at the boundary, then delegate business logic and database work to `src/server/lib/`.

### Tests (`tests/`)

| Folder | Contains | Runner | File name |
| --- | --- | --- | --- |
| `tests/unit/` | One function, hook or component in isolation | Vitest | `*.test.ts(x)` |
| `tests/integration/` | Several modules working together, e.g. a Server Action with its `src/server/lib/` code | Vitest | `*.test.ts(x)` |
| `tests/e2e/` | Flows through the running app | Playwright | `*.spec.ts` |
| `tests/helpers/` | Fixtures, setup files and stubs. No tests | — | — |

- **Every runner is limited to its own folders.** Playwright gets `testDir: "./tests/e2e"` and Vitest gets an `include` per project. Without both limits, each runner picks up the other's files.
- **Mirror the `src/` path** inside `unit/` and `integration/`: `src/lib/formatPrice.ts` is tested by `tests/unit/lib/formatPrice.test.ts`. Move or delete the test together with its source file.
- **Import through the aliases:** `@/` for application code and `@tests/` for helpers, never `../../..`.
- **Set up or change the configuration from [testing-setup.md](testing-setup.md).** It has the required files, and alternatives for Vite 7, Jest and `node:test`.
- **Existing tests and runners:** if the project already has tests (another runner, or tests living outside `tests/`, such as beside components), ask once whether to reconfigure them to this layout and runner before touching them.
  - **If they agree,** move the tests under `tests/` (mirroring `src/`) and set up or switch the runner per [testing-setup.md](testing-setup.md).
  - **If they decline,** keep the existing runner, configuration and test location; add no second runner, no competing configuration and no mirrored copy, and write new tests in the project's existing convention. Record the exception in `docs/project-structure-decisions.md`.
