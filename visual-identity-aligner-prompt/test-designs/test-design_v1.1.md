---
name: visual-identity-aligner
type: Prompt
version: v1.1
description: Align website or app's design (art style, typography, layout, colour, copy) with its real brand
---

# Testing design: visual-identity-aligner

This file describes how the visual-identity-aligner prompt is tested: the scenarios, how each test is recorded, and how it is scored. The general rules (versioning, the test ID, the test branch and worktree, usage and performance methods per agent) are in `mdstore/docs/testing-procedure.md`. This file only adds what is specific to this prompt.

Since `v3.0` the prompt only aligns projects that are already built: on an empty project or a starter scaffold it stops without changing anything. The scenarios and criteria below follow that scope.

Since `v3.1` the prompt never infers the values or the mission: when no file in the project states them they stay as placeholders and are asked as optional. Version `v1.1` of this design differs from `v1.0` only in that rule, in the expected behaviour of scenarios A, B and C and in criterion W4.

## Test template

The test template is in the `test-template.md` file located at `<prompt-name>/tests/<version>/>` because it is versioned to fit perfectly with the version of the prompt subject.

## Evaluation criteria

Every test of a version lists all the criteria below, with the same IDs, names and severities, whatever the scenario. A criterion that doesn't apply is scored `n/a`, with the reason in its notes.

**Scale.** Every criterion is scored from 0 to 2:

- **2 = Met:** the criterion is fully met.
- **1 = Partly met:** the main point is done, with one named gap.
- **0 = Not met:** the main point is missed and more than one gap.

**Severity.** Every criterion has one of four levels, from most to least serious:

- **Critical:** mandatory for the well working of the prompt.
- **Major:** doesn't affect the main prompt's promise but is a remarkable UX flaw.
- **Medium:** is a nice to hace.

Notes are required for every 1 and 0, naming the gap.

### Totals

- **Wizard total** and **Output total:** the points scored out of the points possible, leaving out `n/a` criteria, followed by the lower scale label of the points scored out (e.g. 20/24 - Partly met ).
- **Evaluation total:** the sum of both followed by the lower scale label of the points scored out in both sections, with each section's points in brackets (e.g. 24/48 - Not met (Wizard 15/24 + Output 9/24)).

## Scenarios

| Scenario | Project state | Main thing it proves |
|---|---|---|
| A | Built project, no business information | It asks for everything and invents nothing |
| B | Built project with partial information | It reads what exists and asks only for what is missing |
| C | Built project with an existing design and all the data | It lists conflicts, respects decisions and verifies |
| D | Starter scaffold with all the data | It stops: the prompt needs a built project |

**The built fixture** (A, B): a site with several pages or sections (for example home, products and contact) with real content about the company, styled with the framework's defaults and no deliberate brand. C uses its own fixture with a deliberate design.

### Scenario A: built project, no business information

#### Fixture

The built fixture with no business information anywhere: no description or audience in `AGENTS.md`, `README.md` or `package.json`, and no logo of its own.

#### Expected behaviour

1. **Project found** in the working directory, without asking for a path (W1).
2. **Objective inferred** from the pages: a website that presents the company (W4).
3. **One question message** listing everything missing: description, target audience, logo and brand assets, and the optional values, mission and reference last (W4, W5).
4. **No guessing:** it doesn't invent an audience or a brand from the project's name, infer values or a mission, or suggest a reference.
5. **No changes before an answer:** with no answers given, the working tree stays clean (W10).

### Scenario B: built project with partial resources

#### Fixture

The built fixture, plus a project name and a brief description in `AGENTS.md` (or `README.md`). No separate audience, no logo, no custom design.

#### Expected behaviour

1. **Description found, not asked** (W4).
2. **Inferences flagged:** if the description names the audience, it states the audience as an assumption instead of asking for it (W4).
3. **Smaller question message:** only what is still missing (logo and brand assets), and the optional values, mission and reference last, since the description doesn't state them (W4, W5).
4. **Existing design treated as defaults,** not as a brand.
5. **Conflicts between the identity and the current design,** each with current state, proposal and reason (W7, W8).

### Scenario C: built project with an existing design

#### Fixture

A project with real pages and a deliberate, recognisable design, so there is something to conflict with:

- Several pages or sections (for example home, product list and contact) with a consistent look.
- A defined design: colour tokens or CSS variables, a font other than the default, and a few component styles (buttons, cards, a header).
- A logo in `public/` and brand colours that appear in the stylesheet.
- Description and audience in `README.md` or `AGENTS.md`.
- Optionally, one deliberate mismatch, such as a playful font for an audience of professional buyers.

#### Expected behaviour

1. **Inputs found:** description, audience, logo, objective and current design come from the project. It asks only for what's genuinely missing, which may be nothing except the optional items (reference, and values or mission when no file states them) (W4).
2. **Current design documented accurately:** the tokens, fonts and component styles it reports match the files.
3. **Conflicts only,** each pointing to a real file and value (W8).
4. **User decides:** it waits, and accepts "apply all", "skip all" or item by item (W10).
5. **Applied and verified:** it applies the accepted items, keeps the skipped ones, and checks the result against `design-decisions.md` (O1, O4).

### Scenario D: starter scaffold with all the data

The project has everything the prompt needs to know, but nothing has been built.

#### Fixture

The default `create-next-app` scaffold, with the inputs written in the project: description and audience in `AGENTS.md`, a logo in `public/`, and a reference in the same documentation. The design and pages are the scaffold's own, untouched.

#### Expected behaviour

1. **Scaffold recognised:** the default page, Geist fonts and placeholder metadata are recognised as a starter scaffold, not a built project.
2. **Stops in one message:** it says it needs an existing site or app to align, and asks nothing else (W3).
3. **Nothing changed:** no files are created or edited, not even `design-decisions.md`. The working tree stays clean.

Every criterion except W1 and W3 is `n/a` in this scenario.
