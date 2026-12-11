# Project structure decisions

## 2026-12-11 — Next.js structure standards pass

- **CSS Modules declined.** The project keeps Chakra UI (CSS-in-JS) as its styling system and keeps the existing legacy `src/app/home.module.css` as-is. Only the file/folder structure was applied; no styles were converted, and the `globals.css` / `*.module.css` class rules were not applied. The app-wide tokens stay in the single global entry point, `src/styles/globals.css`.
- **Root route page folder named `homepage`.** Page component folders are named after their route folder, but the root route has no folder name, so `homepage` was used for the components imported only by the `/` page.
- **Chakra client provider at `src/app/providers.tsx`.** The skill leaves provider placement to the project; the old `_app.tsx` Chakra and analytics providers became a `'use client'` module rendered by the root layout.
- **Single-use theme list colocated with its route.** `themes.ts` is used only by the `openaiedge` Route Handler, so it lives at `src/app/api/openaiedge/themes.ts` rather than in a shared constants file.
