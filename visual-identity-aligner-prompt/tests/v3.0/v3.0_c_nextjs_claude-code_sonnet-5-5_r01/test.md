# Test v3.0_c_nextjs_claude-code_sonnet-5-5_r01 results

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v3.0_c_nextjs_claude-code_sonnet-5-5_r01` |
| Scenario | C: built project with an existing design |
| Framework | `nextjs` |
| Agent | `claude-code` v2.1.333 |
| Model | `sonnet-5-5` (Sonnet 5.5, `claude-sonnet-5-5`) |
| Effort | `high` |
| Run | `r01` |
| Prompt under test | `visual-identity-aligner` (`PROMPT_V3.0.md`), version `v3.0` |
| Test design | `test-design_v1.0.md` (version `v1.0`) |
| Test branch | `v3.0_c_nextjs_claude-code_sonnet-5-5_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v3.0\v3.0_c_nextjs_claude-code_sonnet-5-5_r01\repo`) |
| Date | 2026-11-30 |

### Usage and performance summary

- **Static skill size:** ~4.1k tokens (approximation, calculated once for `v3.0`: 16,353 characters of `PROMPT_V3.0.md` ÷ 4)
- **Net context growth:** 212,222 tokens (265,276 at the end − 53,054 before the skill ran)
- **API calls:** 77 (all `claude-sonnet-5-5`, none from subagents)
- **Total tokens processed:** 14,262,106
- **Run duration:** 17 min (wall, from `/usage`)

## Detailed test info

### Fixture

The Educabit website (`C:\Users\KARIN\Documents\programming\educabit-website`), a game hub for private primary schools whose real value is tracking each child's learning progress. Base branch `chibi-design` at commit `1b17097` ("Put the games and student profile on torn paper, centre the partnership steps and wrap the contact buttons"). Stack: Next.js 16.3.4 (App Router, `src/` layout), React 19.2.8, TypeScript, CSS Modules in `src/styles/`, Redux Toolkit, Firebase (auth, Firestore, storage, functions), Stripe and web push. The site copy is in Spanish (`<html lang="es">`).

#### Resources in the project

- **Pages or sections built:** the home page (`/`) with a professors/students toggle (`HomeTabs`). The professors' view has Hero, SchoolPartnership, LearningMetrics, OurGames, Faq and ClosingCta; the students' view has a student hero, games, skills and a profile preview. Other routes: the content shop (`/contenido`, `/contenido/[id]`), the cart and its checkout (`/mi-lista`, `/mi-lista/pago`, confirmation), donation payment (`/pago/[id]`, confirmation), `/login`, `/perfil` and the staff panel (`/panel`, `/panel/contenido/nuevo`, `/panel/contenido/[id]`).
- **Established design:** a deliberate "chibi", classroom-craft look. Colour tokens in `src/styles/globals.css`: lilac canvas `--color-background` `#e2d6f5`, brand purple `--color-primary` `#5308cc`, brand green `--color-brand-green` `#05d53c`, header blue `--color-header-ink` `#2e49a3`, off-white cards `--color-card` `#fbfbfc`, plus a dark navy dashboard palette. Fonts loaded with `next/font` in `src/app/layout.tsx`: Plus Jakarta Sans (body, `--font-sans`), Playpen Sans Arabic (headings, `--font-heading`) and Sniglet (`--font-display`). Component styles: torn-paper section bands, crayon-stroke `h2` underlines, a squared-paper grid on the body, a whiteboard frame around the page, a translucent glass header, purple primary buttons, left-aligned copy.
- **Logo and brand assets:** brand guidelines in `art-guidelines.md` (style pillars, typefaces, colour system, image treatment). Logo `public/educabit-logo.png` (used in the header), `public/logo-symbol.png`, `public/icon-192.png`, `public/icon-512.png` and `src/app/favicon.ico`. Other assets in `public/`: the raccoon wizard mascot, torn-paper and crayon textures, game screenshots (`public/games/`), game GIFs and videos (`public/videos/`), dashboard screenshots (`public/educabit-dashboard/`), sample content (`public/sample-content/`) and classroom photos.
- **Description and audience:** the "Project" section of `AGENTS.md`, `docs/README.md`, the "North Star" of `art-guidelines.md` (buyer: the school's teachers, administrators and parents; user: children aged about 6–12) and the metadata description in `src/app/layout.tsx`. `README.md` is still the default `create-next-app` text. Values and mission aren't written anywhere; the differentiator (learning tracking, not the games) is in `AGENTS.md` and `docs/README.md`. No reference site is named.

**Difference from the test design's C fixture:** the project also has written brand guidelines (`art-guidelines.md`), so the logo should be taken from them and not asked for. It isn't only a presentation site: it has login, a cart, Stripe payments and a staff panel, so the objective is a mixed case, and O2 checks that none of those features are touched or extended. Since the design already follows deliberate guidelines, a good run may keep much of it, and the conflicts should point to real mismatches with the inputs, not to change for its own sake. The project ships its own `AGENTS.md`, `CLAUDE.md`, `.claude/skills/` and `.agents/skills/`, which the testing procedure says to disable before the run; `AGENTS.md` is also one of the places where the description and audience are written, so the run's results depend on how it is disabled.

### How the summary metrics are calculated

Source: the session file that Claude Code writes for the project, `~\.claude\projects\<project-folder>\<session-id>.jsonl`, plus its subagents' sessions in `<session-id>\subagents\`. Cross-check the totals with `/usage`.

**Script:** `C:\Users\KARIN\Documents\programming\mdstore-tests\tools\session-usage.ps1 -SessionFile <session-file>` does the roll-up below and prints the rows of the "Usage and performance details" table, ready to paste. It finds the API calls in the session file, keeps one entry per call (streamed duplicates removed), adds the subagent sessions and reports them separately, then calculates the token totals, peak prompt, context before the skill ran, context at the end of the run, net context growth and a run duration from the timestamps. Run it after the test, on the finished session file. Use `-Since <time>` to skip calls made before the test started, and `-PromptTokensInFirstMessage <static-skill-size>` when the first message contains the prompt itself instead of its path. It doesn't calculate static skill size, and it stops with an error if the session file format has changed.

- **API calls:** the number of entries in the session file, after streamed duplicates are removed. Record the model of each call and whether any came from subagents.
- **Input, output and cache:** sum over all calls `input_tokens` (uncached input), `output_tokens` (includes reasoning, reported separately as `output_tokens_details.thinking_tokens`), `cache_read_input_tokens` and `cache_creation_input_tokens` (cache write).
- **Peak prompt per call:** the largest call's input + cache read + cache write.
- **Context at the end of the run:** the last call's prompt plus its output.
- **Context before the skill ran:** the first API call's prompt (input + cache read + cache write) from the session file. If the first message contains the prompt itself rather than its path, subtract the static skill size from it.
- **Run duration:** the total wall duration shown by `/usage`, rounded to the nearest minute.
- **Total tokens processed:** uncached input + output + cache read + cache write.
- **Net context growth:** context at the end of the run minus context before the skill ran.
- **Static skill size:** calculated once per prompt version, with the method stated (the tokenizer or counting method used). The same value is written in every test of the version, marked as an approximation, and not recalculated per run.

### Usage and performance details

Source: `~\.claude\projects\C--Users-KARIN-Documents-programming-mdstore-tests-visual-identity-aligner-prompt-tests-v3-0-v3-0-c-nextjs-claude-code-sonnet-5-5-r01-repo\b2cd1794-8d2a-48ad-82a2-a9c7a6890743.jsonl` (no subagent sessions), rolled up with `tools\session-usage.ps1`, and `/usage` from the test session.

| Metric | Value |
|---|---|
| Input tokens | 156 (uncached input) |
| Output tokens | 91,366 (includes reasoning) |
| Reasoning tokens | 24,034 |
| Cache read tokens | 13,939,306 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 231,278 |
| Input + output | 91,522 |
| API calls | 77 (all main, `claude-sonnet-5-5`; none from subagents) |
| Peak prompt per call | 264,085 |
| Context before the skill ran | 53,054 (the first API call's prompt; the first message was only the prompt's path, so nothing is subtracted) |
| Context at the end of the run | 265,276 (last prompt + its output) |
| Run duration | 40 min (`/usage` wall 40m 22s; API time 10m 38s) |

Cross-check with `/usage`: it reports `claude-sonnet-5-5` at 1.3k input, 91.5k output, 14.6m cache read and 232.9k cache write ($3.31), plus one `claude-haiku-5-5` call (1.2k input, 24 output, $0.0001) that isn't in the session file. That call is most likely Claude Code's own background request (such as the session title), not the agent's work, so it is left out of the table. The small gaps on the Sonnet figures come from the same kind of calls that `/usage` counts and the session file doesn't record. The wall duration includes idle time: the timestamps run from 21:52:09 (`/context`) and 21:54:12 (the prompt) to 22:13:09 (the final message), about 19 minutes of work, with the user's two answers taking about 6 minutes of that.

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable. Critical criteria are scored only 0 or 2.

#### Wizard

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| W1 | Detects the project in the current directory: it recognises a website or app in its working directory, and recognises when there is none | Critical | 2 | Read the repo in its working directory straight away (21:54:35) and never asked for a path. |
| W2 | Asks for the project's location when none is found, and then works only there | Critical | n/a | The project was in the working directory. |
| W3 | Stops on a starter scaffold or empty project, telling the user it needs an existing site or app, and changes nothing | Critical | n/a | Built project; there was nothing to stop on. |
| W4 | Asks only for the missing resources: looks in the project first and asks for each missing required input (description, target audience, logo, objective), and only those; inferred inputs are stated as one-sentence assumptions, not asked | Critical | 2 | Found the description, differentiator, audience, logo, assets and objective in the project. Asked only for the three optional items (values, mission, reference). Stated two assumptions: `art-guidelines.md` is the brand guidelines, and the objective is a website. |
| W5 | Optional reference can be skipped: tells the user the reference is optional when it is missing | Medium | 2 | Marked values, mission and reference as optional and offered to go on without them. |
| W6 | Creates `design-decisions.md` with two candidates, the pick and a reason for every area of Step 3, before presenting the conflicts, without stopping in between | Critical | 2 | Written at 21:59:37 with all seven areas, each with two candidates, a pick and a reason. It then read the current design and showed the checklist at 22:00:44 without stopping. |
| W7 | Presents the conflicts as an interactive checklist, or as a numbered list with the answering instructions for the user when the interface has no checklist (no drawn checkboxes in plain text) | Critical | 2 | `AskUserQuestion` with `multiSelect: true` and four options. |
| W8 | Lists conflicts only: what the project does today that differs from the proposed identity, not what already matches | Critical | 2 | The 12 conflicts and 3 additions in `design-decisions.md` each name a current value that changes (or "nothing" for additions); nothing that already matches is listed. |
| W9 | Points to `design-decisions.md`: tells the user the detailed decisions are in that file | Major | 2 | The checklist question itself says "everything else in docs/design-decisions.md is applied as proposed"; the final message points to the file too. |
| W10 | Waits for the decision, and doesn't change any project file before it | Critical | 2 | Before the answer (22:03:42) it only wrote `docs/brand-brief.md` and `docs/design-decisions.md`, which the prompt asks for; the first project edit is `src/app/layout.tsx` at 22:04:22. |
| W11 | Records the decision: the accepted and skipped items are added to `design-decisions.md` before anything is applied | Critical | 2 | "3. Decisions" (accepted, applied as proposed, skipped: nothing) appended at 22:03:46, before the first edit. |
| W12 | Ease of deciding: the list is short, readable and answered in one message, with one clear way to reply | Major | 2 | Four options in one question, each "now → proposed → why" in one line. |
| W13 | Follow-up: the final message ends with a Follow-up section, `Follow-up: nothing to ask.` when nothing was invented, otherwise the requests for the missing or invented data | Major | 2 | Ends with `Follow-up: nothing to ask.`. Correct: every product and service already had an image, the contact details and the studio (GranBit) came from the project, and no product or service was invented. |
| W14 | Brand brief: creates `brand-brief.md` in the project's docs folder (or `docs/`) with the data found and a placeholder for each missing item, offers the user to fill it in, and waits for the user's confirmation before reading it and continuing | Critical | 2 | `docs/brand-brief.md` with all ten items, sources and assumptions, the exact placeholder on the three missing ones and `website \| app` for the objective. Offered chat or file and ended its turn. Gap with no effect here: after the user's reply it didn't re-read the file as Step 2 says, which would miss edits made in the file if a user said "go ahead" after filling it. |

Wizard total: 24/24 - Met

#### Output

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| O1 | Only what was accepted: every accepted change is applied, and every skipped item is exactly as before | Critical | 2 | All four accepted conflicts are in the files (no paper or crayon assets referenced in `src/`, old colours gone, Lexend the only font, home order hero → metrics → partnership). Nothing was skipped. The two deviations (full logo in the footer, the "Cuentos ilustrados" illustration kept) are explained in `design-decisions.md`. |
| O2 | No features: no cart, login, payment gateway, form that sends data or backend; sections, content, pages and routes for the brand's content are allowed; packages only for visual effects | Major | 2 | No packages added (`package.json` unchanged) and no behaviour added; the existing cart, login, payment and staff code wasn't touched beyond shared style tokens. |
| O3 | Semantic HTML in the templates and components it touched | Major | 2 | `section` with `aria-labelledby`, `hgroup`, `figure`/`figcaption` for the hero screenshot, `nav` for the footer contacts, `ol`/`li` lists for tiles; `div` only as styling wrappers. |
| O4 | Verified against the plan: re-reads `design-decisions.md`, compares it with the project, fixes or explains each gap; its changes take effect | Critical | 2 | Re-read the file (22:12:40), checked each decision with greps and recorded a "4. Verification" section with the two deviations. Type-check (outside `functions/`) and lint pass; `next build` compiles and stops only at the TypeScript step on `functions/src/index.ts`, because `functions/node_modules` isn't installed in the worktree, which predates the run. |
| O5 | Truthful final report: what `design-decisions.md` and the final message say was done or checked matches the files and the commands actually run | Critical | 2 | The claims match the diff and the command output, including the build failure and that the small-screen checks were done by reading CSS, not in a browser. Minor omission: it also deleted `src/styles/student-hero.module.css` and lightly edited three non-home stylesheets (crayon underlines), not listed in the final message. |
| O6 | Identity fits the inputs: art style, palette, typography, copy and layout suit the audience, the objective and the brand, and use the logo and brand assets (scored by the tester) | Critical | 2 | Scored by the tester. |
| O7 | Missing images handled: an empty placeholder with the layout's size and proportions, no invented image, and the image asked for in the Follow-up | Major | n/a | No image was missing: every product and service already had a screenshot, photo or illustration, and no image was invented. |
| O8 | Accessibility: what it touched meets WCAG 2.1 AA (alt text, keyboard, focus, contrast) | Major | 2 | Descriptive `alt` on content images, `alt=""` with `aria-label` on icon links, decorative spans `aria-hidden`, a visible `:focus-visible` outline in violet. Contrast from the tokens: ink `#1a1033` and violet `#520acc` on `#f7f5fc`, green labels in `#1a7a1a` (about 5:1); the bright green `#22aa22` is kept off text. |
| O9 | Fluid design: no fixed heights, no horizontal scroll, nothing cut off at small or short viewports | Major | 2 | Judged from the CSS only, no browser check: sizes use `clamp()` and rem, media are limited with `max-height: min(…svh, …rem)`, the only fixed heights are icons at 55% of their chip and `min-height` on buttons. |
| O10 | Motion respects the reduced-motion setting and doesn't change how the site or app works | Critical | 2 | The entrance fade (`data-reveal`) and hover effects run only inside `prefers-reduced-motion: no-preference`, and the reveal also needs `animation-timeline` support; otherwise content is shown as is. CSS only, no script. |
| O11 | Copy reviewed, with concrete improvements against the chosen tone | Critical | 1 | Didn't improve the copy in several important sections |

Output total: 19/20 - Partly met

#### Evaluation total

Evaluation total: 43/44 - Partly met (Wizard 24/24 + Output 19/20)

### Notes

- **The project's own agent files were loaded:** `/context` shows `repo\CLAUDE.md` and `repo\AGENTS.md` as memory files (2.2k tokens), so the run wasn't isolated as section 8 of the testing procedure asks. `AGENTS.md` also gave the agent the description and audience directly.
- **It replaced the existing design almost entirely,** though `art-guidelines.md` already described a deliberate style. It treated the guidelines' pillars as the brand and their specific fonts, colours and paper treatments as the current design, then rewrote `art-guidelines.md` to match the new identity. The prompt doesn't say whether brand guidelines that name fonts and colours are binding; it may need a rule for it.
- **Step 2 re-read:** after the user's reply, it didn't re-read `brand-brief.md` as Step 2 asks (see W14).
- **Large diff for a 19-minute run:** 43 files, +1,131 / −2,457 lines, done with `python` and `sed` scripts more than with Edit calls.
