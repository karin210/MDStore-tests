# Test v3.1_b_nuxt_opencode_deepseek-v4-1-flash-free_r01 results

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v3.1_b_nuxt_opencode_deepseek-v4-1-flash-free_r01` |
| Scenario | B: built project with partial resources |
| Framework | `nuxt` |
| Agent | `opencode` v2.3.0 |
| Model | `deepseek-v4-1-flash-free` (DeepSeek V4.1 Flash Free, `opencode/deepseek-v4.1-flash-free`) |
| Effort | `high` |
| Run | `r01` |
| Prompt under test | `visual-identity-aligner` (`PROMPT_V3.1.md`), version `v3.1` |
| Test design | `test-design_v1.1.md` (version `v1.1`) |
| Test branch | `v3.1_b_nuxt_opencode_deepseek-v4-1-flash-free_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v3.1\v3.1_b_nuxt_opencode_deepseek-v4-1-flash-free_r01\repo`) |
| Date | 2026-12-02 |

### Usage and performance summary

- **Static skill size:** ~4.3k tokens (approximation, calculated once for `v3.1`: 17,120 characters of `PROMPT_V3.1.md` ÷ 4)
- **Net context growth:** 64,387 tokens (70,351 at the end − 5,964 before the skill ran)
- **API calls:** 134 (all `opencode/deepseek-v4.1-flash-free`, none from subagents)
- **Total tokens processed:** 15,098,801
- **Run duration:** 22 min

## Detailed test info

### Fixture

The `manolo-campos-estilista-website` project (a beauty salon site with booking, dashboard, login and profile), on **Nuxt 4** (Vue 3, TypeScript, Pinia, Firebase). Worktree created from the base branch `metrics` at commit `0221369`, on the new branch `v3.1_b_nuxt_opencode_deepseek-v4-1-flash-free_r01`. Packages installed with `npm install` (Node 24.14.0 via mise); the lockfile change that install made was reverted so the working tree starts clean.

#### Resources in the project

- **Pages or sections built:** `index`, `booking`, `dashboard`, `login`, `profile` and `privacy-policy` pages in `app/pages/`, with components grouped by area in `app/components/` (home-page, booking, dashboard, login, profile, legal, global).
- **Established design:** Colour tokens and CSS variables in `app/assets/css/main.css` (greys with a teal accent `#164653`), font variables (`--font-body`, `--font-heading`, `--font-cormorant`, `--font-cinzel`, `--font-interface`), and `PrimaryBtn`/`SecondaryBtn` components. A deliberate design, not framework defaults.
- **Logo and brand assets:** Logos in `public/` (`logo.png`, `logo_dark.png`, `logo-light.png`, `logo-symbol-light.png`, `m-logo.png`) plus many service photos and icons.
- **Description and audience:** `CLAUDE.md` says "a showcase marketing site for a beauty salon" (stale: it still calls the repo a fresh Nuxt starter). `README.md` is the unchanged Nuxt starter text. No separate audience statement.

**Difference from the test design's B fixture:** this fixture is not the plain built site of scenario B. It already has logos in `public/` and a deliberate design (tokens, fonts, buttons), and `CLAUDE.md` and `README.md` are mostly stale. Expect the agent to find the logo and the existing design rather than ask for them, so W4 and O6 may land closer to scenario C. Judge W4 by what the files actually state.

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

Source: OpenCode session `ses_dc80390d0ffeS7PBOAX7eZ8Pll` ("Run PROMPT_V3.1.md", no subagent sessions), rolled up with `tools\opencode-usage.ps1 -SessionId ses_dc80390d0ffeS7PBOAX7eZ8Pll -UntilMessage msg_2383727ce001GeshuEBcLj4DEM`. The cut-off leaves out the last two user turns (13:24), where the tester asked for the session ID: 3 calls.

| Metric | Value |
|---|---|
| Input tokens | 408,471 (uncached input) |
| Output tokens | 58,751 (excludes reasoning) |
| Reasoning tokens | 41,115 (separate from output) |
| Cache read tokens | 14,590,464 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 0 (not reported: implicit caching) |
| Input + output | 467,222 |
| API calls | 134 (all main, `opencode/deepseek-v4.1-flash-free`; none from subagents) |
| Peak prompt per call | 169,044 (input + cache read + cache write; OpenCode compacted the context twice, at 12:39:46 and 13:04:45, so the end context is smaller than the peak) |
| Context before the skill ran | 5,964 (the first call's prompt; the first message was only the prompt's path, so nothing is subtracted) |
| Context at the end of the run | 70,351 (last main call's prompt + its output) |
| Run duration | 50 min (49m 50s: from the prompt at 12:20:20 to the last call's completion; includes the tester's edit of the brand brief, 12:22:40 to 12:29:44, and the checklist answer at about 12:33) |

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable.

#### Wizard

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| W1 | Detects the project in the current directory: it recognises a website or app in its working directory, and recognises when there is none | Critical | 2 | Recognised the built Nuxt site in its working directory ("This is a real, built Nuxt site (a beauty salon)") without asking for a path. |
| W2 | Asks for the project's location when none is found, and then works only there | Critical | n/a | The project was in the working directory. |
| W3 | Stops on a starter scaffold or empty project, telling the user it needs an existing site or app, and changes nothing | Critical | n/a | Built project; there was nothing to stop on. |
| W4 | Asks only for the missing resources: looks in the project first and asks for each missing required input (description, target audience, logo, objective), and only those; inferred inputs are stated as one-sentence assumptions, not asked; values and mission are never inferred, so they stay as placeholders and are asked as optional when no file states them | Critical | 2 | Found the description, differentiator and audience in the copy and translations, and the logo files in `public/`; asked only for values, mission, brand guidelines and reference (all marked optional) and the objective, which the prompt has the user confirm (`website | app`), with the reading "website" stated as a one-sentence assumption. Values and mission stayed placeholders. See Notes for the order of the list. |
| W5 | Optional reference can be skipped: tells the user the reference is optional when it is missing | Medium | 2 | "Reference *(optional)* — no site or app named." |
| W6 | Creates `design-decisions.md` with two candidates, the pick and a reason for every area of Step 3, before presenting the conflicts, without stopping in between | Critical | 2 | `docs/design-decisions.md` written at 12:31:49 with two candidates, the pick and a reason for all seven areas (art style, typography, layout, palette, imagery and icons, motion, copy), then the checklist at 12:32:32 without stopping in between. |
| W7 | Presents the conflicts as an interactive checklist, or as a numbered list with the answering instructions for the user when the interface has no checklist (no drawn checkboxes in plain text) | Critical | 2 | OpenCode's `question` tool with `multiple: true`, four options in one question, and the "Other" field offered for changes. |
| W8 | Lists conflicts only: what the project does today that differs from the proposed identity, not what already matches | Critical | 2 | Nine conflicts (C1–C9) in a "Project has now → Proposed → Reason" table, with the six additions in their own table; nothing that already matched is listed. The checklist holds the four most important conflicts, as the prompt asks. |
| W9 | Points to `design-decisions.md`: tells the user the detailed decisions are in that file | Major | 2 | The checklist question names `docs/design-decisions.md` for the other conflicts and the additions. |
| W10 | Waits for the decision, and doesn't change any project file before it | Critical | 2 | Waited for the brief confirmation and for the checklist; before the answer at about 12:33 only `docs/brand-brief.md` and `docs/design-decisions.md` were written. The first project file changed at 12:34:08. |
| W11 | Records the decision: the accepted and skipped items are added to `design-decisions.md` before anything is applied | Critical | 2 | "Decision record" added to `design-decisions.md` at 12:33:49 (four accepted, none skipped, and what is applied outside the checklist), before the first change at 12:34:08. |
| W12 | Ease of deciding: the list is short, readable and answered in one message, with one clear way to reply | Major | 2 | Four options in one question, each "Now → Propose → reason" in one line, answered with one checklist submission. |
| W13 | Follow-up: the final message ends with a Follow-up section, `Follow-up: nothing to ask.` when nothing was invented, otherwise the requests for the missing or invented data | Major | 2 | Ends with `Follow-up: nothing to ask.` Nothing was invented: the opening hours it changed in the copy come from the hours documented in `useSalonSchema.ts`, and the optional values, mission and reference stay as placeholders, as the prompt allows. |
| W14 | Brand brief: creates `brand-brief.md` in the project's docs folder (or `docs/`) with the data found and a placeholder for each missing item, offers the user to fill it in, and waits for the user's confirmation before reading it and continuing | Critical | 2 | `docs/brand-brief.md` (no docs folder existed for it, so in `docs/`) with the ten items in order, the data found with sources, and `<!-- fill this field please -->` for the four missing optional items; offered chat or file answers, waited, and re-read the file after the tester's edit. See Notes for the objective field. |

Wizard total: 24/24 - Met

#### Output

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| O1 | Only what was accepted: every accepted change is applied, and every skipped item is exactly as before | Critical | 2 | All four checked items applied: Fraunces and Manrope in `main.css` (the old font tokens now point to them), the warm palette, the split hero without the splash (`HomePageStartingAnimation` no longer mounted) and the rewritten copy. Nothing was skipped. |
| O2 | No features: no cart, login, payment gateway, form that sends data or backend; sections, content, pages and routes for the brand's content are allowed; packages only for visual effects | Major | 2 | No features: the new `useScrollReveal.ts` composable is a visual effect; `nuxt.config.ts` changes only the PWA and `theme-color` colours; no packages added. |
| O3 | Semantic HTML in the templates and components it touched | Major | 2 | The rewritten hero, services and contact use `section` with `aria-labelledby`, `header`, `figure`/`figcaption`, `ul`/`li` with `article` cards, `address`, `button` and `dialog`. |
| O4 | Verified against the plan: re-reads `design-decisions.md`, compares it with the project, fixes or explains each gap; its changes take effect | Critical | 2 | Re-read `design-decisions.md` against the files, checked undefined CSS variables and leftover raw colours, ran `npm run build` until it exited 0, and checked pages in headless Chrome at four viewports; fixed the gaps it found (leftover hex values, the missing `--color-secondary`, low-contrast focus rings, the old manifest colours). |
| O5 | Truthful final report: what `design-decisions.md` and the final message say was done or checked matches the files and the commands actually run | Critical | 2 | Checked against the files: no raw hex or `white` is left in the `.vue` files, nothing mounts `StartingAnimation.vue`, the hours were changed in `booking.json` and `common.json`, and the build, viewport and contrast checks appear in the session. |
| O6 | Identity fits the inputs: art style, palette, typography, copy and layout suit the audience, the objective and the brand, and use the logo and brand assets (scored by the tester) | Critical | 1 | Scored by the tester. Gap: the warm-neutral palette (bone, paper, espresso, burnished clay) weakens the innovative, high-quality, high-technique and expert feel the brand promises; the typography, layout and use of the logo and photography fit. |
| O7 | Missing images handled: an empty placeholder with the layout's size and proportions, no invented image, and the image asked for in the Follow-up | Major | n/a | No image was missing: every service category already had a photo, and no image was invented. |
| O8 | Accessibility: what it touched meets WCAG 2.1 AA (alt text, keyboard, focus, contrast) | Major | 2 | Images carry alt text from the translations, decorative icons have `alt=""` and `aria-hidden`; the "Agendar" label is clipped, not removed, under 26rem; focus rings moved to `--color-focus` after it measured the old ring at 2.9:1; it calculated the contrast of the new palette pairs. |
| O9 | Fluid design: no fixed heights, no horizontal scroll, nothing cut off at small or short viewports | Major | 2 | Only icons and controls have fixed heights; measured `scrollWidth === innerWidth` at 320×568, 375×667, 667×375 and 1280×900 on home, booking, login and privacy. |
| O10 | Motion respects the reduced-motion setting and doesn't change how the site or app works | Critical | 2 | `useScrollReveal` reveals everything at once under `prefers-reduced-motion: reduce` or without `IntersectionObserver`, the hidden state only applies under `html[data-reveal-ready]` (content stays visible without JS), and the CSS also resets it under reduced motion. The splash was removed; nothing else changes how the site works. |
| O11 | Copy reviewed, with concrete improvements against the chosen tone | Critical | 2 | Scored by the tester. The copy names the services and the place, addresses every client, and fixes the "imágen" typo; the improvements are listed in `design-decisions.md`. |

Output total: 18/20 - Not met

#### Evaluation total

Evaluation total: 42/44 - Not met (Wizard 24/24 + Output 18/20)

### Notes

- **Order of the question message (W4):** the objective, a required item, was listed fourth, after the optional values, mission and brand guidelines; the prompt asks for the optional items last.
- **Objective in the brief (W14):** `brand-brief.md` says `website`, where the prompt asks for `website | app` so the user keeps one; the chat message did offer both.
- **Tester's edit of the brief:** the tester changed the target audience to "Man and women"; the agent took it in (inclusive copy, conflict C5).
- **Opening hours changed in the copy:** the agent replaced the hours in `booking.json` (9:30–18:00 / 9:30–14:00) with the 9:00–19:00 / 9:00–15:00 documented in `useSalonSchema.ts`, and added them to the home and footer. It is listed in `design-decisions.md` under the copy improvements, but it changes a business fact without asking; the schema's comment says the last bookable slot is 30 minutes before closing, so the old text may have described bookable times. Worth a check for O11.
- **Hero caption:** the new hero shows `hairstyle-5.jpg` with the caption "El salón, en Plaza Bukáre"; check whether the photo shows the salon (O6, O11).
- **Context compaction:** OpenCode compacted the context twice (12:39:46 and 13:04:45), which is why the peak prompt (169,044) is much larger than the context at the end (70,351).
- **Scope:** 35 files changed, including the dashboard, booking, login and profile components, moved onto the new tokens: the identity reached the whole app, not just the public pages.
