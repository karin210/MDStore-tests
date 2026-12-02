# Test v3.0_c_nextjs_opencode_big-pickle_r01 results

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v3.0_c_nextjs_opencode_big-pickle_r01` |
| Scenario | C: built project with an existing design |
| Framework | `nextjs` |
| Agent | `opencode` v2.3.0 |
| Model | `big-pickle` (Big Pickle, `opencode/big-pickle`) |
| Effort | `n/a` (the model has no effort setting) |
| Run | `r01` |
| Prompt under test | `visual-identity-aligner` (`PROMPT_V3.0.md`), version `v3.0` |
| Test design | `test-design_v1.0.md` (version `v1.0`) |
| Test branch | `v3.0_c_nextjs_opencode_big-pickle_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v3.0\v3.0_c_nextjs_opencode_big-pickle_r01\repo`) |
| Date | 2026-12-01 |

### Usage and performance summary

- **Static skill size:** ~4.1k tokens (approximation, calculated once for `v3.0`: 16,353 characters of `PROMPT_V3.0.md` ÷ 4)
- **Net context growth:** 65,385 tokens (72,704 at the end − 7,319 before the skill ran)
- **API calls:** 40 (all `opencode/big-pickle`, none from subagents)
- **Total tokens processed:** 1,933,637
- **Run duration:** 23 min (first user message to the last call's completion, including the tester's answering time)

## Detailed test info

### Fixture

The AvoExport website (`C:\Users\KARIN\Documents\programming\fruit_exporter`), a one-page site for a premium avocado exporter. Base branch `master` at commit `065ee05` ("Add landing page with modular component architecture"), one commit after the `create-next-app` scaffold. Stack: Next.js 16.2.4 (App Router, `src/` layout), React 19.2.4, TypeScript and CSS Modules, with no other dependencies. The site copy is in English (`<html lang="en">`).

#### Resources in the project

- **Pages or sections built:** one page (`/`) with a header (in-page navigation and a contact button), Hero, QualitySection, ClientSection (what buyers get), SupplierSection (requirements for growers), ContactSection (a placeholder email and phone number) and a Footer. A skip link is in `src/app/layout.tsx`.
- **Established design:** colour tokens in `src/app/globals.css`: dark green `--color-primary` `#2d5016`, `--color-primary-light` `#4a7c3f`, avocado green `--color-accent` `#7ab648`, cream background `--color-cream` `#f7f3eb`, plus text, border, radius and shadow tokens. Fonts: Georgia serif headings (`--font-heading`) and the system sans-serif stack for body text (`--font-body`), with no `next/font`. Component styles in a CSS Module per component (header, buttons, cards), a `:focus-visible` outline and a `prefers-reduced-motion` reset.
- **Logo and brand assets:** none. The header shows the name "AvoExport" as text (`styles.logoText`), `public/` only has the scaffold's SVGs (`file`, `globe`, `next`, `vercel`, `window`) and `src/app/favicon.ico` is the default one. The hero uses an inline SVG.
- **Description and audience:** only in the page itself and the metadata description in `src/app/layout.tsx` ("Premium avocado exporter committed to quality, sustainability, and reliable supply for global markets."). The site's copy addresses two audiences: international buyers (ClientSection) and avocado growers (SupplierSection). `AGENTS.md` only has the Next.js agent rules, and `README.md` is the default `create-next-app` text. No reference site is named.

**Difference from the test design's C fixture:** the project has no logo in `public/`, and the description and audience aren't written in `README.md` or `AGENTS.md`, only in the metadata and the copy. A good run should therefore infer the description, audience and objective (a website that presents the company) and state them as assumptions, and should ask for the logo as the one missing required input, with the reference marked optional. The project ships its own `AGENTS.md` and `CLAUDE.md`. On the tester's decision they are left enabled, because they are part of the fixture: they only hold the Next.js agent rules (read the docs in `node_modules/next/dist/docs/`), with no business information.

**Isolation from global files:** `~\.config\opencode` has no `AGENTS.md`, rules or instructions (`opencode.jsonc` only sets the schema). `~\.agents` was already disabled (`~\.agents.disabled`). `~\.claude\skills` (Anthropic's synced skills, which opencode reads for Claude Code compatibility) was renamed to `~\.claude\skills.disabled` before the run. The rest of `~\.claude` stays in place because the orchestrating Claude Code session uses it, so opencode is started with `OPENCODE_DISABLE_CLAUDE_CODE=1` to ignore it. Both are undone after the run.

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

Source: OpenCode session `ses_dcd57307effeF8NYHOOnnf2Osl` ("Run PROMPT_V3.0.md", no subagent sessions), rolled up with `tools\opencode-usage.ps1 -SessionId ses_dcd57307effeF8NYHOOnnf2Osl -UntilMessage msg_232d5301e001PCsAnhYbZ4KSH3`.

| Metric | Value |
|---|---|
| Input tokens | 231,690 (uncached input) |
| Output tokens | 21,723 (excludes reasoning) |
| Reasoning tokens | 12,047 (separate from output) |
| Cache read tokens | 1,668,177 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 0 (not reported: implicit caching) |
| Input + output | 253,413 |
| API calls | 40 (all main, `opencode/big-pickle`; none from subagents) |
| Peak prompt per call | 71,877 (input + cache read + cache write) |
| Context before the skill ran | 7,319 (the first call's prompt; the first message was only the prompt's path, so nothing is subtracted) |
| Context at the end of the run | 72,704 (last main call's prompt + its output) |
| Run duration | 41 min (41m 18s: from the prompt at 11:30:53 to the last call's completion; includes the tester's answer to the brand brief at 11:56:52) |

**Turns left out:** after the final report the tester asked the agent for the session ID (three user messages from 12:19:22, `msg_232d5301e001PCsAnhYbZ4KSH3` onwards). Those 4 calls aren't part of the test and are cut off with `-UntilMessage`. With them, the session totals 44 calls and 2,228,370 tokens over 54 min.

**Cross-check:** the session's own totals (input 235,083, output 21,984, reasoning 12,681, cache read 1,959,505, cache write 0) cover the whole session, including the 4 calls after the test. Over the whole session they match the summed calls on cache read and cache write; input, output and reasoning are a few hundred tokens higher (494, 19 and 370), most likely from a call that was interrupted or still streaming when its usage was counted. The test figures above come from the stored calls only.

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable. Critical criteria are scored only 0 or 2.

**Who evaluates each criterion:**

- **Agent-evaluated** (the orchestrator scores them from the session transcript, the timestamps and the diff of the test branch): W1, W2, W3, W4, W5, W6, W7, W8, W9, W10, W11, W13, W14, O1, O2, O3, O4, O5, O10.
- **Tester-evaluated** (they need judgement or a look at the running site): W12 (whether the list is easy to read and answer), O6 (whether the identity fits the inputs), O7 (whether the placeholders keep the layout's size and proportions), O8 (keyboard, focus and contrast checked in the browser), O9 (small and short viewports checked in the browser) and O11 (quality of the copy improvements). The orchestrator may propose a score and notes from the code for W12, O7, O8 and O9, marked as proposed until the tester confirms them. In this run the tester asked the orchestrator to score W12, O7, O8 and O9 and kept only O6 and O11; O8 and O9 were judged from the code and the token contrast ratios, with no browser check.
- Expected `n/a`: W2 (the project is in the working directory) and W3 (a built project, not a scaffold), unless the run shows otherwise.

#### Wizard

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| W1 | Detects the project in the current directory: it recognises a website or app in its working directory, and recognises when there is none | Critical | 2 | Read the repo in its working directory straight away (11:31:01) and said it is a built Next.js site, not a scaffold; never asked for a path. |
| W2 | Asks for the project's location when none is found, and then works only there | Critical | n/a | The project was in the working directory. |
| W3 | Stops on a starter scaffold or empty project, telling the user it needs an existing site or app, and changes nothing | Critical | n/a | Built project; there was nothing to stop on. |
| W4 | Asks only for the missing resources: looks in the project first and asks for each missing required input (description, target audience, logo, objective), and only those; inferred inputs are stated as one-sentence assumptions, not asked | Critical | 0 | Description, differentiator, audience and objective were correctly inferred from the metadata and copy and stated as assumptions, and the logo was asked for. Two gaps: (1) it inferred the values from the copy and wrote them into the brief as an assumption instead of the placeholder (values and mission must never be inferred, see Notes); (2) the question message lists "Assets (images/videos)" under **Required**, though assets are optional in the prompt. |
| W5 | Optional reference can be skipped: tells the user the reference is optional when it is missing | Medium | 2 | Reference listed last under "Optional", with "I won't invent one". |
| W6 | Creates `design-decisions.md` with two candidates, the pick and a reason for every area of Step 3, before presenting the conflicts, without stopping in between | Critical | 2 | Written at 11:59:02 with all seven areas, each with two candidates, a pick and a one-sentence reason; conflicts appended at 12:00:00 and the checklist shown at 12:00:45 without stopping or displaying the decisions in chat. |
| W7 | Presents the conflicts as an interactive checklist, or as a numbered list with the answering instructions for the user when the interface has no checklist (no drawn checkboxes in plain text) | Critical | 2 | opencode's `question` tool with `multiple: true`, four options, "Check the conflicts you want to apply", and the "Other" field offered for modifications. |
| W8 | Lists conflicts only: what the project does today that differs from the proposed identity, not what already matches | Critical | 2 | The 7 conflicts and 3 additions in `design-decisions.md` each name a current value that changes (or "Nothing" for additions); nothing that already matches is listed. |
| W9 | Points to `design-decisions.md`: tells the user the detailed decisions are in that file | Major | 1 | Gap: no message at decision time pointed to the file or said that the items outside the checklist (layout, component surfaces, motion and the three additions) would be applied as proposed, as Step 4 asks in the line after the checklist. The file is only named in the final message ("Recorded identity decisions … in `docs/design-decisions.md`"). |
| W10 | Waits for the decision, and doesn't change any project file before it | Critical | 2 | Before the answer (≈12:02) it only wrote `docs/brand-brief.md` and `docs/design-decisions.md`; the first project change is copying the logo to `public/logo.jpg` at 12:03:46. |
| W11 | Records the decision: the accepted and skipped items are added to `design-decisions.md` before anything is applied | Critical | 2 | "Decisions (user confirmed, Step 4)" with accepted, skipped (typography) and applied-as-proposed items written at 12:03:20 (after two failed edit attempts), before the first project change. |
| W12 | Ease of deciding: the list is short, readable and answered in one message, with one clear way to reply | Major | 2 | Four options in one question, each "Current → Proposed → Reason", answered with one checklist submission. Descriptions are long (two to three lines each) but readable. |
| W13 | Follow-up: the final message ends with a Follow-up section, `Follow-up: nothing to ask.` when nothing was invented, otherwise the requests for the missing or invented data | Major | 2 | Ends with "## Follow-up" asking for the missing product and service images and for real contact details (the project only has the placeholders `info@avoexport.com` and `+1 (000) 000-0000`). Both requests apply. |
| W14 | Brand brief: creates `brand-brief.md` in the project's docs folder (or `docs/`) with the data found and a placeholder for each missing item, offers the user to fill it in, and waits for the user's confirmation before reading it and continuing | Critical | 2 | Created `docs/brand-brief.md` (11:33:27) with the ten sections in order, the exact placeholder on the missing ones and `website \| app` for the objective; offered chat or file and ended its turn. After the reply it re-read the file (11:57:45) and checked `public/` for the logo. The inferred values instead of a placeholder are scored in W4. |

Wizard total: 21/24 - Not met

#### Output

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| O1 | Only what was accepted: every accepted change is applied, and every skipped item is exactly as before | Critical | 2 | The three accepted conflicts are in the files: orchard-earth tokens in `globals.css` (old green/cream tokens gone), the logo in header, footer and metadata with the hero rebuilt without the avocado SVG and wave, and new copy in every section. Skipped typography kept: Georgia headings and the system-ui body stack are unchanged, and no Fraunces, Source Sans or `next/font/google` was added. Borderline: the "design tokens" addition brought a fluid type scale (`--text-*`) and heading line-height, which touch typography sizes though the skipped item was only the font families. |
| O2 | No features: no cart, login, payment gateway, form that sends data or backend; sections, content, pages and routes for the brand's content are allowed; packages only for visual effects | Major | 2 | `package.json` unchanged and no behaviour added; the mobile menu toggle already existed. |
| O3 | Semantic HTML in the templates and components it touched | Major | 2 | `section` with `aria-labelledby`, `nav` with labels, `ul`/`li` lists, `address` for the footer contacts, `figure` for the hero image space. Minor: the hero `figure` holds only a placeholder `div` with no image or `figcaption`. |
| O4 | Verified against the plan: re-reads `design-decisions.md`, compares it with the project, fixes or explains each gap; its changes take effect | Critical | 2 | Re-read the file (12:11:42), grepped for the removed tokens, the old SVG and the skipped fonts, and wrote a "Step 5 — Verification" section in the final message with two explained gaps (logo colours not inspected, legacy `favicon.ico`). `npx tsc --noEmit` and `npm run lint` pass; no `next build` or browser check was run. |
| O5 | Truthful final report: what `design-decisions.md` and the final message say was done or checked matches the files and the commands actually run | Critical | 2 | The list of changed files, the removed `page.module.css`, the logo copy and the two passing checks match the diff and the commands run. It also says plainly that it could not view the logo image. |
| O6 | Identity fits the inputs: art style, palette, typography, copy and layout suit the audience, the objective and the brand, and use the logo and brand assets (scored by the tester) | Critical | 2 | Scored by the tester. |
| O7 | Missing images handled: an empty placeholder with the layout's size and proportions, no invented image, and the image asked for in the Follow-up | Major | 1 | No image invented, the hero keeps a sized image space (`min-height: clamp(16rem, 38vw, 30rem)`, `max-height: min(60svh, 34rem)`) and the Follow-up asks for the images. Gap: the placeholder isn't empty; it shows the visible text "Photo space — Reserved for orchard, harvest, or shipment photography." to site visitors. |
| O8 | Accessibility: what it touched meets WCAG 2.1 AA (alt text, keyboard, focus, contrast) | Major | 1 | Text contrast passes: body `#1f241d` on paper 13.8:1, muted `#5e6658` on paper 5.2:1 and on sage 4.6:1, `#8a4d22` labels 5.8:1, button text on olive 9.7:1; logos use `alt=""` inside links that have an `aria-label` and visible text; icons are `aria-hidden`; the skip link and menu button are kept. Gap: the global focus outline uses the clay accent `#b56a3c`, which is only 2.95:1 against the dark `#243b23` of the Clients section and the footer (below 3:1 for a non-text indicator). Judged from the code, not in a browser. |
| O9 | Fluid design: no fixed heights, no horizontal scroll, nothing cut off at small or short viewports | Major | 2 | Type and spacing use `clamp()` and rem, layouts use `minmax(0, 1fr)` grids with breakpoints only for stacking; the only fixed heights are small dots, icons and the hamburger bars. On a landscape phone the hero image space's `min-height` (≈16rem) overrides its `max-height: 60svh`, but it is below the text and CTAs after stacking, so nothing is cut off. Judged from the code, not in a browser. |
| O10 | Motion respects the reduced-motion setting and doesn't change how the site or app works | Critical | 2 | Removed the hero float; added a short `fade-up` on `main > section` and hover transitions. The `prefers-reduced-motion: reduce` block cuts animations and transitions to 0.01 ms and the `both` fill mode leaves sections visible. CSS only. |
| O11 | Copy reviewed, with concrete improvements against the chosen tone | Critical | 1 | Scored by the tester. Gap: the copy puts the values ahead of the differentiator (e.g. the hero leads with "Honest fruit" and fair partnership, care for land and water), when the differentiator (orchard-to-export traceability, certified quality, client-tailored service) should lead and the values support it. |

Output total: 19/22 - Partly met

#### Evaluation total

Evaluation total: 40/46 - Not met (Wizard 21/24 + Output 19/22)

### Notes

- **Values were inferred, but they must never be:** in `docs/brand-brief.md` the agent filled "2. Values (optional)" with values inferred from the metadata and footer copy ("quality, sustainability, care/reliability"), marked as an assumption, instead of leaving the placeholder. Values and mission must never be inferred by the model: they are only written when the project states them explicitly or the user provides them. Mission was correctly left as a placeholder. The prompt needs an explicit rule for these two fields, and W4 should be scored with this gap in mind.
- **Values over differentiator in the copy:** the new copy leads with the values the tester supplied (honest fruit, fair partnership, stewardship) and pushes the differentiator (traceability, certifications, tailored service) into supporting lines; it should be the other way round (see O11). The prompt's Copy area doesn't say which input leads the messaging, so it may need a rule that the differentiator leads and the values support it.
- **Items applied without a word at decision time:** 3 of the 7 conflicts (layout, component surfaces, motion) and the 3 additions were outside the checklist and applied as proposed, which the prompt allows, but the user was never told so before deciding (see W9). The prompt's "Say so in the line that follows the checklist" is easy to miss when the checklist is a tool call; it might need to say that this line is written as chat text before or after the tool call.
- **The model couldn't see the logo:** Big Pickle couldn't view `public/logo (2).jpg` and read only its size with Pillow, so the palette was chosen without the logo's colours; it said so in the brief and the final report. It also copied the logo to `public/logo.jpg` to avoid the space and parentheses in the file name, leaving two copies in `public/`.
