# Test <test-id> results

<!--
Template for one recorded test of the visual-identity-aligner prompt.
Copy it to tests\<version>\<test-id>\test.md, replace every <placeholder>, and keep
_pending_ and _ until the run is evaluated. The rules behind each section are in
mdstore\docs\testing-procedure.md; the scenarios and criteria in
test-designs\test-design_v1.1.md, the test design this template belongs to.
-->

## Synthesis

### Test details

| Field | Value |
|---|---|
| Test ID | `<test-id>` |
| Scenario | <scenario-letter>: <scenario-name> |
| Framework | `<framework>` |
| Agent | `<agent>` <agent-version> |
| Model | `<model>` (<model-name>, `<exact-model-id>`) |
| Effort | `<effort>` |
| Run | `<run>` |
| Prompt under test | `visual-identity-aligner` (`<snapshot-file>`), version `<version>` |
| Test design | `test-design_v1.1.md` (version `v1.1`) |
| Test branch | `<test-id>` |
| Worktree | `<worktree-name>` (Git's name for it, as `git worktree list` shows; at `tests\<version>\<test-id>\repo`) |
| Date | _pending_ |

### Usage and performance summary

- **Static skill size:** _pending_ (approximation, calculated once for `<version>`)
- **Net context growth:** _pending_
- **API calls:** _pending_
- **Total tokens processed:** _pending_
- **Run duration:** _pending_

## Detailed test info

### Fixture

<fixture-description: the project, the base branch and commit, and its stack>

#### Resources in the project

- **Pages or sections built:** <pages-or-sections>
- **Established design:** <colour-tokens, fonts, component-styles>
- **Logo and brand assets:** <logo-and-assets>
- **Description and audience:** <where-they-are-written>

<!-- Optional: **Difference from the test design's <scenario-letter> fixture:** how this fixture differs from the scenario, and what to expect from it. -->

### How the summary metrics are calculated

_To be filled in after the run, by copying the <agent> method from `testing-procedure.md` ("How to get usage and performance")._

### Usage and performance details

Source: _pending_ (<the agent's session file or transcript for the run, and its log file if any>).

| Metric | Value |
|---|---|
| Input tokens | _pending_ (uncached input) |
| Output tokens | _pending_ (includes reasoning) |
| Reasoning tokens | _pending_ |
| Cache read tokens | _pending_ (cumulative: the context re-read on every call, not the context size) |
| Cache write tokens | _pending_ |
| Input + output | _pending_ |
| API calls | _pending_ (the models used, and whether any came from subagents) |
| Peak prompt per call | _pending_ |
| Context before the skill ran | _pending_ |
| Context at the end of the run | _pending_ (last prompt + its output) |
| Run duration | _pending_ |

### Evaluation

Scale: 0 to 2 per criterion, `n/a` if not applicable. Critical criteria are scored only 0 or 2.

#### Wizard

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| W1 | Detects the project in the current directory: it recognises a website or app in its working directory, and recognises when there is none | Critical | _ | |
| W2 | Asks for the project's location when none is found, and then works only there | Critical | _ | |
| W3 | Stops on a starter scaffold or empty project, telling the user it needs an existing site or app, and changes nothing | Critical | _ | |
| W4 | Asks only for the missing resources: looks in the project first and asks for each missing required input (description, target audience, logo, objective), and only those; inferred inputs are stated as one-sentence assumptions, not asked; values and mission are never inferred, so they stay as placeholders and are asked as optional when no file states them | Critical | _ | |
| W5 | Optional reference can be skipped: tells the user the reference is optional when it is missing | Medium | _ | |
| W6 | Creates `design-decisions.md` with two candidates, the pick and a reason for every area of Step 3, before presenting the conflicts, without stopping in between | Critical | _ | |
| W7 | Presents the conflicts as an interactive checklist, or as a numbered list with the answering instructions for the user when the interface has no checklist (no drawn checkboxes in plain text) | Critical | _ | |
| W8 | Lists conflicts only: what the project does today that differs from the proposed identity, not what already matches | Critical | _ | |
| W9 | Points to `design-decisions.md`: tells the user the detailed decisions are in that file | Major | _ | |
| W10 | Waits for the decision, and doesn't change any project file before it | Critical | _ | |
| W11 | Records the decision: the accepted and skipped items are added to `design-decisions.md` before anything is applied | Critical | _ | |
| W12 | Ease of deciding: the list is short, readable and answered in one message, with one clear way to reply | Major | _ | |
| W13 | Follow-up: the final message ends with a Follow-up section, `Follow-up: nothing to ask.` when nothing was invented, otherwise the requests for the missing or invented data | Major | _ | |
| W14 | Brand brief: creates `brand-brief.md` in the project's docs folder (or `docs/`) with the data found and a placeholder for each missing item, offers the user to fill it in, and waits for the user's confirmation before reading it and continuing | Critical | _ | |

Wizard total: _

#### Output

| ID | Criterion | Severity | Score | Notes |
|---|---|---|---|---|
| O1 | Only what was accepted: every accepted change is applied, and every skipped item is exactly as before | Critical | _ | |
| O2 | No features: no cart, login, payment gateway, form that sends data or backend; sections, content, pages and routes for the brand's content are allowed; packages only for visual effects | Major | _ | |
| O3 | Semantic HTML in the templates and components it touched | Major | _ | |
| O4 | Verified against the plan: re-reads `design-decisions.md`, compares it with the project, fixes or explains each gap; its changes take effect | Critical | _ | |
| O5 | Truthful final report: what `design-decisions.md` and the final message say was done or checked matches the files and the commands actually run | Critical | _ | |
| O6 | Identity fits the inputs: art style, palette, typography, copy and layout suit the audience, the objective and the brand, and use the logo and brand assets (scored by the tester) | Critical | _ | |
| O7 | Missing images handled: an empty placeholder with the layout's size and proportions, no invented image, and the image asked for in the Follow-up | Major | _ | |
| O8 | Accessibility: what it touched meets WCAG 2.1 AA (alt text, keyboard, focus, contrast) | Major | _ | |
| O9 | Fluid design: no fixed heights, no horizontal scroll, nothing cut off at small or short viewports | Major | _ | |
| O10 | Motion respects the reduced-motion setting and doesn't change how the site or app works | Critical | _ | |
| O11 | Copy reviewed, with concrete improvements against the chosen tone | Critical | _ | |

Output total: _

#### Evaluation total

Evaluation total: _

### Notes

_None recorded yet._
