# Project structure decisions

- Kept Chakra UI and its styling props after the user declined CSS Modules adoption. Existing global styles remain in the single global stylesheet at `src/styles/globals.css`.
- Kept Jest, its configuration and setup, and the existing test locations after the user declined test reconfiguration. Updated only four test imports that broke when their source components moved.
- Used `src/components/[locale]/` for components belonging to the `[locale]` route, matching the route folder name used by the structure standard.
- Put `Providers` in `src/components/shared/` because both the locale layout and the header's language switcher import it.
- Removed `src/app/icon.ico` and `src/app/apple-icon.png` after confirming each was byte-identical to an existing file in `public/`; metadata references the existing public assets.
- Renamed `middleware.ts` to `proxy.ts` for Next 16's documented convention; retained the next-intl factory export and matcher.
