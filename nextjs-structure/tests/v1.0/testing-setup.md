# Test setup

Configuration for the `tests/` layout described in [SKILL.md](SKILL.md#tests-tests).

Checked in December 2026 with Next 16.5, Vitest 5.1, Vite 8.4, Playwright 1.65 and Node 24. Check the docs again if your major versions differ.

## Standard setup (Vitest and Playwright)

### 1. Requirements

- Node `^22.12`, `^24` or `>=26` (required by Vitest 5)
- Dev dependencies:

```powershell
npm install -D vitest vite @next/env @playwright/test
npm install -D jsdom @testing-library/react @testing-library/dom  # only for component tests
npx playwright install  # downloads the browsers
```

### 2. `tsconfig.json`: the aliases

Aliases are declared here only. Vitest and Playwright both read them from this file.

```json
{
  "compilerOptions": {
    "paths": {
      "@/*": ["./src/*"],
      "@tests/*": ["./tests/*"]
    }
  }
}
```

- The `include` list must cover `tests/`, because Vite applies `paths` only to files that `tsconfig.json` includes. Next's default `**/*.ts` and `**/*.tsx` already do.
- This also means `next build` type-checks the tests, so a type error in a test fails the build.

### 3. `vitest.config.mts`

```ts
import { fileURLToPath } from "node:url";
import nextEnv from "@next/env";
import { defineConfig } from "vitest/config";

// Vitest does not load .env files into process.env the way Next does.
// Default import on purpose: @next/env is CommonJS, so a named import fails.
nextEnv.loadEnvConfig(process.cwd());

export default defineConfig({
  resolve: {
    tsconfigPaths: true,
    // The real "server-only" package throws outside a Next server build.
    // `next build` still enforces it, so tests can safely replace it.
    alias: {
      "server-only": fileURLToPath(new URL("./tests/helpers/emptyModule.ts", import.meta.url)),
    },
  },
  test: {
    // Each project has its own `include`, so Vitest never picks up tests/e2e.
    projects: [
      {
        extends: true,
        test: {
          name: "unit",
          include: ["tests/unit/**/*.test.{ts,tsx}"],
          // Remove this line if the project has no component tests.
          setupFiles: ["tests/helpers/cleanupDom.ts"],
        },
      },
      {
        extends: true,
        test: { name: "integration", include: ["tests/integration/**/*.test.{ts,tsx}"] },
      },
    ],
  },
});
```

`tests/helpers/emptyModule.ts`:

```ts
export {};
```

`tests/helpers/cleanupDom.ts` (without Vitest globals, Testing Library does not unmount between tests on its own):

```ts
import { cleanup } from "@testing-library/react";
import { afterEach } from "vitest";

afterEach(cleanup);
```

Tests run in the `node` environment by default. A component test asks for a DOM in its first line:

```tsx
// @vitest-environment jsdom
```

**Env files:** in tests, Next reads `.env.test.local`, `.env.test` and `.env`, and skips `.env.local`. Put test values in `.env.test` or `.env.test.local`. If your shell already sets `NODE_ENV` to something else, `.env.test` is not read.

### 4. `playwright.config.ts`

```ts
import { defineConfig } from "@playwright/test";

export default defineConfig({
  // Without this, Playwright also picks up the Vitest *.test.ts files.
  testDir: "./tests/e2e",
  use: { baseURL: "http://localhost:3000" },
  webServer: {
    command: "npm run dev",
    url: "http://localhost:3000",
    reuseExistingServer: !process.env.CI,
  },
});
```

### 5. `package.json` scripts

```json
{
  "scripts": {
    "test": "vitest run",
    "test:unit": "vitest run --project unit",
    "test:integration": "vitest run --project integration",
    "test:e2e": "playwright test"
  }
}
```

To run one file: `npm run test -- tests/unit/lib/formatPrice.test.ts`.

### 6. `.gitignore`

```gitignore
/test-results/
/playwright-report/
/blob-report/
/playwright/.cache/
```

## Other configurations

The folder layout stays the same. Only the configuration changes.

### Vite 7 or 6 (no `resolve.tsconfigPaths`)

Install `vite-tsconfig-paths` as a dev dependency. In `vitest.config.mts`, remove `tsconfigPaths: true` and add:

```ts
import tsconfigPaths from "vite-tsconfig-paths";

export default defineConfig({
  plugins: [tsconfigPaths()],
  // resolve.alias and test stay as above
});
```

### Aliases without a plugin

Works on any Vite version, but each alias now lives in two places: keep them in step with `tsconfig.json`. Remove `tsconfigPaths: true` and extend `alias`:

```ts
alias: {
  "@tests": fileURLToPath(new URL("./tests", import.meta.url)),
  "@": fileURLToPath(new URL("./src", import.meta.url)),
  // keep the "server-only" entry
},
```

### Jest

`next/jest` reads the `tsconfig.json` aliases, handles `server-only` and CSS Modules, and loads the env files, so none of the Vitest workarounds are needed. It does need `roots`, or Jest also picks up the Playwright specs:

```js
// jest.config.js
const nextJest = require("next/jest");

const createJestConfig = nextJest({ dir: "./" });

module.exports = createJestConfig({
  roots: ["<rootDir>/tests/unit", "<rootDir>/tests/integration"],
});
```

Component tests need `jest-environment-jsdom` and `/** @jest-environment jsdom */` at the top of the file.

### `node:test`

For server and utility code only: it cannot import CSS Modules, so it is not suitable for component tests. Install `tsx` as a dev dependency; it resolves the `tsconfig.json` aliases.

```json
{
  "scripts": {
    "test": "node --conditions=react-server --env-file=.env.test --import tsx --test \"tests/{unit,integration}/**/*.test.ts\""
  }
}
```

- `--conditions=react-server` makes `server-only` load as an empty module.
- `--env-file` fails if the file does not exist, and loads only the files you name.

## Limits

- **Async Server Components:** Vitest does not support rendering them (Next's own testing guide says so). Cover them in `tests/e2e/`.
- **Integration tests that need a database or another service:** this setup does not start one. Document in the project how to start it and which `.env.test` values point to it.
