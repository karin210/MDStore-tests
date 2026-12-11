# Project structure decisions

## Tailwind CSS kept (CSS Modules declined)

The project styles with Tailwind CSS 4. When asked, the user declined converting to CSS Modules. The Tailwind setup, `postcss.config.mjs` and `src/app/globals.css` stay as the single global entry point. No second styling system was added, no styles were converted, and the CSS Module / `src/styles/` rules were skipped.

## Colocated Jest tests kept (tests/ reconfiguration declined)

The project already had Jest tests colocated beside the source. When asked, the user declined moving them under `tests/` and reconfiguring the runner. Jest, `jest.config.mjs` and the colocated test location stay. A test that covered a moved source file moved with it; no `tests/` folder, second runner, competing configuration or mirrored copy was added.

## Root-layout component placed under `shared/`

`ThemeToggle` is imported only by the root layout, which is not a page. Because the root layout wraps every page and the skill's table only names pages, it was placed in `src/components/shared/ThemeToggle/` (the "more than one page" case) rather than in a page folder.
