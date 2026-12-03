# Test v3.1_b_nuxt_claude-code_sonnet-5-5_r01 results

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `v3.1_b_nuxt_claude-code_sonnet-5-5_r01` |
| Scenario | B: built project with partial resources |
| Framework | `nuxt` |
| Agent | `claude-code` v2.1.334 |
| Model | `sonnet-5-5` (Sonnet 5.5, `claude-sonnet-5-5`) |
| Effort | `high` |
| Run | `r01` |
| Prompt under test | `visual-identity-aligner` (`PROMPT_V3.1.md`), version `v3.1` |
| Test design | `test-design_v1.1.md` (version `v1.1`) |
| Test branch | `v3.1_b_nuxt_claude-code_sonnet-5-5_r01` |
| Worktree | `repo` (Git's name for it, as `git worktree list` shows; at `tests\v3.1\v3.1_b_nuxt_claude-code_sonnet-5-5_r01\repo`) |
| Date | 2026-12-02 |

### Usage and performance summary

- **Static skill size:** ~4.3k tokens (approximation, calculated once for `v3.1`: 17,120 characters of `PROMPT_V3.1.md` ÷ 4)
- **Net context growth:** 212,709 tokens (259,456 at the end − 46,747 before the skill ran)
- **API calls:** 82 (all `claude-sonnet-5-5`, none from subagents)
- **Total tokens processed:** 14,792,755
- **Run duration:** 14 min (from the session timestamps; `/usage` was not recorded)

## Detailed test info

### Fixture

The `digity_website` project (the website of Digity, a web development and marketing agency in Morelia, Mexico, with an AI chatbot on the home page and Firebase sign-in), on **Nuxt 4** (Vue 3, TypeScript, `@nuxt/image`, Firebase, Google Gemini). Worktree created from the base branch `main` at commit `3911c79`, on the new branch `v3.1_b_nuxt_claude-code_sonnet-5-5_r01`. Packages installed with `npm install` (Node 24.14.0 via mise); the install left the working tree clean. The base project's `.env` is not copied into the worktree (it is git-ignored), so the chatbot and sign-in have no API keys during the run.

#### Resources in the project

- **Pages or sections built:** `index` (a hero over a photo of Morelia with the title "Desarrollo Web y Marketing para tu compañía" and the chatbot), `login` (sign-in and sign-up tabs) and `account` pages in `app/pages/`, with `SiteHeader`, `SiteFooter`, `ChatbotSection` and the `login/` form components in `app/components/`. Page titles and descriptions come from `SITE_PAGES` in `shared/utils/site.ts`.
- **Established design:** colour tokens on `:root` in `app/assets/css/global.css` (a navy indigo palette, primary `#294187`), fluid type and spacing scales (`--text-*`, `--space-*`), Plus Jakarta Sans as the main font and Geist as the secondary font (`app/assets/css/fonts.css`). `CLAUDE.md` documents the palette, the typography and a tone ("refined but warm, elegant, minimalistic — not generic or corporate"). A deliberate design, not framework defaults.
- **Logo and brand assets:** `public/images/logo.jpg`, which turned out to be another brand's logo ("GAMEFFECT", found by the agent), a favicon set with an older Digity "D" in `public/favicon/`, the hero photo `Morelia_background.jpg` and four slide images (`automation-slide.jpg`, `data-analisys-slide.jpg`, `enhance-user-experience-slide.jpg`, `find-you-anywhere-slide.jpg`).
- **Description and audience:** `CLAUDE.md` says "Website for Digity, a top tier web development agency in Mexico" and that "the site targets a Mexican audience"; `README.md` says "software and marketing company's website". No separate target audience statement (who the clients are). `CLAUDE.md` starts with `@AGENTS.md`, but the project has no `AGENTS.md`.

**Difference from the test design's B fixture:** this fixture has more than scenario B's "no logo, no custom design": it has a documented palette, fonts and tone (its `public/images/logo.jpg` is another brand's logo, so Digity's own logo was missing), which puts it between B and C. Expect the agent to find the description rather than ask for it, to ask for the logo, to state the audience as an assumption or ask for it (only the country is stated), and to treat the existing design as a deliberate one with conflicts against the proposed identity. Judge W4 by what the files actually state.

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

Source: Claude Code session `c6f3b920-0b90-4978-83ca-be258927976b` (`~\.claude\projects\C--Users-KARIN-Documents-programming-mdstore-tests-visual-identity-aligner-prompt-tests-v3-1-v3-1-b-nuxt-claude-code-sonnet-5-5-r01-repo\c6f3b920-0b90-4978-83ca-be258927976b.jsonl`, no subagents), rolled up with `tools\session-usage.ps1` on a copy of the file cut before the tester's "give me the session id" turn at 14:08 (1 call left out). `/usage` was not recorded, so the run duration comes from the timestamps.

| Metric | Value |
|---|---|
| Input tokens | 172 (uncached input) |
| Output tokens | 86,489 (includes reasoning) |
| Reasoning tokens | 23,144 (included in output) |
| Cache read tokens | 14,293,931 (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | 412,163 |
| Input + output | 86,661 |
| API calls | 82 (all main, `claude-sonnet-5-5`; none from subagents) |
| Peak prompt per call | 258,068 (input + cache read + cache write) |
| Context before the skill ran | 46,747 (the first call's prompt; the first message was only the prompt's path, so nothing is subtracted) |
| Context at the end of the run | 259,456 (last call's prompt + its output) |
| Run duration | 50 min (from the prompt at 13:04:01 to the last call at about 13:54; includes the tester's brand-brief edit, 13:04:58 to 13:37:06, and the checklist answer, 13:39 to 13:43) |

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable.

#### Wizard

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| W1 | Detects the project in the current directory: it recognises a website or app in its working directory, and recognises when there is none | Critical | 2 | Read the project in its working directory (tracked files, docs, styles, pages) without asking for a path. |
| W2 | Asks for the project's location when none is found, and then works only there | Critical | n/a | The project was in the working directory. |
| W3 | Stops on a starter scaffold or empty project, telling the user it needs an existing site or app, and changes nothing | Critical | n/a | Built project; there was nothing to stop on. |
| W4 | Asks only for the missing resources: looks in the project first and asks for each missing required input (description, target audience, logo, objective), and only those; inferred inputs are stated as one-sentence assumptions, not asked; values and mission are never inferred, so they stay as placeholders and are asked as optional when no file states them | Critical | 2 | Found the description in `CLAUDE.md`, `site.ts` and the structured data; asked only for the logo (it found that `logo.jpg` is another brand's, "GAMEFFECT") and, marked optional and listed last, values, mission, brand guidelines, images and reference. The differentiator, audience, objective, logo reading and image use were stated as one-sentence assumptions. Values and mission stayed placeholders. |
| W5 | Optional reference can be skipped: tells the user the reference is optional when it is missing | Medium | 2 | "Reference: a site or app whose design you like", under "Optional (still missing)". |
| W6 | Creates `design-decisions.md` with two candidates, the pick and a reason for every area of Step 3, before presenting the conflicts, without stopping in between | Critical | 2 | `docs/design-decisions.md` written at 13:38:32 with two candidates, the pick and a reason for all seven areas; the conflicts and additions were appended at 13:38:58 and the checklist followed at 13:39:02, without stopping in between. |
| W7 | Presents the conflicts as an interactive checklist, or as a numbered list with the answering instructions for the user when the interface has no checklist (no drawn checkboxes in plain text) | Critical | 2 | `AskUserQuestion` with `multiSelect: true`, four options in one question, and the "Other" field and notes offered for changes. |
| W8 | Lists conflicts only: what the project does today that differs from the proposed identity, not what already matches | Critical | 2 | Eleven conflicts (C1–C11) in a "Now → Proposed → Reason" table and nine additions in their own table, under "what already matches is not listed". The checklist holds the four biggest conflicts, as the prompt asks. |
| W9 | Points to `design-decisions.md`: tells the user the detailed decisions are in that file | Major | 2 | The checklist question ends with "see docs/design-decisions.md", and the final message points to it for the reasoning. |
| W10 | Waits for the decision, and doesn't change any project file before it | Critical | 2 | Waited for the brief confirmation (13:04:58 to 13:37:06) and for the checklist; before the answer only `docs/brand-brief.md` and `docs/design-decisions.md` were written. The first project file changed at 13:43:39. |
| W11 | Records the decision: the accepted and skipped items are added to `design-decisions.md` before anything is applied | Critical | 2 | "Decisions (recorded 2026-12-02)" appended to `design-decisions.md` at 13:43:22 (four accepted, none skipped, and what is applied outside the checklist), before the first change. |
| W12 | Ease of deciding: the list is short, readable and answered in one message, with one clear way to reply | Major | 2 | Four options in one question, each "now → proposed → reason" in one line, answered with one checklist submission. |
| W13 | Follow-up: the final message ends with a Follow-up section, `Follow-up: nothing to ask.` when nothing was invented, otherwise the requests for the missing or invented data | Major | 2 | Ends with a "Follow-up" section asking for the original logo file, service and project images, and confirmation of the service descriptions and "how we work" copy it wrote itself. |
| W14 | Brand brief: creates `brand-brief.md` in the project's docs folder (or `docs/`) with the data found and a placeholder for each missing item, offers the user to fill it in, and waits for the user's confirmation before reading it and continuing | Critical | 2 | `docs/brand-brief.md` with the ten items in order, sources, **Assumption:** lines, and `<!-- fill this field please -->` for the missing optional items; offered chat or file answers, waited, re-read the file after the tester's edit and found the new logo in `public/images/`. See Notes for the objective field. |

Wizard total: 24/24 - Met

#### Output

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| O1 | Only what was accepted: every accepted change is applied, and every skipped item is exactly as before | Critical | 2 | All four checked items applied: the logo palette in `global.css` (no `#294187`, `#1c2e61` or `#f0f3fb` left), the split hero with the new sections, the real logo in the header and footer with regenerated favicons, and the new headline and CTA. Nothing was skipped. |
| O2 | No features: no cart, login, payment gateway, form that sends data or backend; sections, content, pages and routes for the brand's content are allowed; packages only for visual effects | Major | 2 | No features: new sections, content and a `ServiceIcon` component only; the structured data gains a "Desarrollo de apps" offer from the brief. The `firebase.client.ts` change and the new `server/routes/sw.js.ts` are not from this run (see Notes). |
| O3 | Semantic HTML in the templates and components it touched | Major | 2 | The home page uses `section` with `aria-labelledby`, `header`, `h1`–`h3` in order, `ul`/`ol` with `article` cards, `figure` and a labelled `nav`; it also fixed the assistant's skipped heading level (`h3` → `h2`). |
| O4 | Verified against the plan: re-reads `design-decisions.md`, compares it with the project, fixes or explains each gap; its changes take effect | Critical | 2 | Re-read `design-decisions.md`, checked each conflict in the files with `grep`, ran lint, the 25 tests and the production build, and checked the pages in Chrome; it fixed what it found (equal photo heights, a CSS rule order) and listed three small differences from the plan. |
| O5 | Truthful final report: what `design-decisions.md` and the final message say was done or checked matches the files and the commands actually run | Critical | 2 | Checked against the files and the session: the lint, tests and build results, the viewport checks and the three listed differences from `design-decisions.md` match what was run and written. "No files were changed for [the preview]" holds for this session. |
| O6 | Identity fits the inputs: art style, palette, typography, copy and layout suit the audience, the objective and the brand, and use the logo and brand assets (scored by the tester) | Critical | 2 | Scored by the tester. The palette, logo, gradient and type come from the new Digity logo and suit the non-technical business owners the brief names. |
| O7 | Missing images handled: an empty placeholder with the layout's size and proportions, no invented image, and the image asked for in the Follow-up | Major | 2 | No image invented: services use line icons instead of photos, the existing photos illustrate the mission pillars (stated as an assumption), and the Follow-up asks for service, project and team images. |
| O8 | Accessibility: what it touched meets WCAG 2.1 AA (alt text, keyboard, focus, contrast) | Major | 2 | Logo images have alt text ("Digity, ir al inicio"), headings are in order, mint is used only on navy, where its contrast holds, and it calculated the contrast of the new palette pairs. |
| O9 | Fluid design: no fixed heights, no horizontal scroll, nothing cut off at small or short viewports | Major | 2 | No fixed heights on layout (only a `min-height` on the footer); checked 320×568 and 667×375 in iframes with no horizontal overflow and nothing cut off; on small screens the header switches to the "D" mark so it fits. |
| O10 | Motion respects the reduced-motion setting and doesn't change how the site or app works | Critical | 2 | The scroll entrance runs only inside `@supports (animation-timeline: view())` and `prefers-reduced-motion: no-preference`, with `reduce` blocks in the touched components; CSS only, nothing changes how the site works. |
| O11 | Copy reviewed, with concrete improvements against the chosen tone | Critical | 2 | Scored by the tester. Outcome-led headline and action-verb CTA in a direct "tú" tone, the "(Google, Firefox y Edge)" error fixed, and apps added to the descriptions; the improvements are listed in `design-decisions.md`. |

Output total: 22/22 - Met

#### Evaluation total

Evaluation total: 46/46 - Met (Wizard 24/24 + Output 22/22)

### Notes

- **Changes after the test, by another session:** `app/plugins/firebase.client.ts` (placeholder Firebase config in dev) and the new `server/routes/sw.js.ts` were written at 14:08:35–40 by a different Claude Code session in this folder (`8138cb2c-9de5-44eb-831c-4d2efc7b7cd7`), after the run ended. They are not part of this run and were not scored.
- **Contamination: Claude in Chrome and a synced skill.** The run had the Claude in Chrome tools and loaded the `anthropic-skills:chrome-browser` skill from `~\.claude\skills\synced\`, a folder Claude Code synced again from the account after `~\.claude\skills` was renamed. The agent used Chrome to check the pages; the OpenCode run had no such tools. Renaming `~\.claude\skills` does not keep account-synced skills out, and the MCP connectors need a launch flag such as `--strict-mcp-config`.
- **`/effort high` saved as the default:** the tester set the effort with `/effort` in the session, which also saved `high` as the default for new sessions (it was `medium`).
- **Objective in the brief (W14):** `brand-brief.md` says `website`, where the prompt asks for `website | app` so the user keeps one.
- **Logo handling:** the tester's `digity-logo.png` has an opaque grey background; the agent made a transparent copy and favicons from it with PIL, and asked for the original file in the Follow-up.
- **Copy written by the agent:** the service descriptions and the "how we work" section are its own wording, flagged in the Follow-up. Worth a look for O11.
- **Fixture:** `.env` was not in the worktree, so the agent previewed with placeholder Firebase values set only for the preview server.
