---
name: visual-identity-aligner
description: Align website or app's design (art style, typography, layout, colour, copy) with its real brand
type: prompt
Suggested use: Use when you want to align the design of an existing website or app with its brand. Not for empty repos or starter scaffolds.
Version: 3.1
---

# Visual identity aligner

## Tool mapping (applies to every step)

- **User Choice Tool:** your environment's interactive prompt or elicitation tool (e.g. `AskUserQuestion`, `question`, `ask_user`, MCP `elicitation/create`).
- **No choice control:** use a numbered Markdown list and wait for the user's reply.

## Data needed

Collect these ten before defining anything:

1. **Description** of the company: what it is and what it does.
2. **Values (optional):** what the company stands for and the principles it holds itself to.
3. **Mission (optional):** what the company exists to do, in its own words.
4. **Differentiator:** how does the company stand out from its competitors.
5. **Target audience:** who it is for.
6. **Brand guidelines (optional):** the rules the brand already follows for logo use, colour, typography, tone of voice and imagery, if they exist. When they are provided, the logo comes with them.
7. **Logo:** the logo files that already exist. Don't ask for it separately when the brand guidelines already include it.
8. **Assets (optional):** the other brand files that already exist and images or videos about the services or the products.
9. **Objective:** whether the project is a website or an app, and what it is for (e.g. a static site that presents the company, or an app customers use to place orders).
10. **Reference (optional):** the URL or name of a site or app the user likes. Never invent one.

## Steps

### 1. Find the project

Find the web/app repo to work on.

- **The working directory looks like a website or an app** (a package or config file, source files, pages or screens): work there.
- **It doesn't:** ask the user for the path of the project's folder and work there. Don't create a project.
- **The project must already be built.** This prompt aligns an existing design; it doesn't set up new projects. If the project is empty or only holds a starter scaffold (e.g. the default `create-next-app` page, with no pages or screens of its own), tell the user in one message that it needs an existing site or app to align, and stop without changing anything.

### 2. Get the data (project looking + wizard)

Look in the project's folder first (project looking), then ask the user only for what you did not find (wizard).

- **Description, differentiator and audience:** look in the README, project documentation files, the agent files, the package description, meta tags, the "about" or "company" page, and the existing copy and translations. The differentiator often appears only in that copy; when nothing states it, it stays missing and goes to the wizard as optional.
- **Values and mission (never inferred):** take them only from a file that states them explicitly as the company's values or mission (e.g. a "Values" or "Mission" section, the "about" page), or from what the user provides. A theme that merely recurs in the copy or the meta tags (e.g. "quality" or "sustainability") is not a value, and a description is not a mission. When nothing states them, they stay missing: write the placeholder in `brand-brief.md` and ask for them as optional.
- **Objective:** whether it is a website or an app, from the README, the agent files, the routes and the existing pages or screens. A site presents and informs; an app is used to get something done. Keep the identity work within that objective (e.g. don't add marketing sections to an app).
- **Brand guidelines:** any brand document in the folder, such as a file named after the brand or after guidelines, or a PDF in `public/`, `assets/` or `docs/`. When they exist they already contain the logo: take it from there and don't look for the logo separately.
- **Logo:** the logo and icon files (`logo.*`, `icon.*`, `favicon.*`, in `public/` or `assets/`). Skip this when the brand guidelines already include the logo.
- **Assets:** the other brand files, and the images and videos about the services or the products, in `public/`, `assets/`, `static/`, a media or uploads folder, and the pages that already show them. Note which services or products have no image: Step 6 asks for those.
- **Existing design:** note where the stylesheets, CSS variables, theme or config files, font imports, and components are, but don't evaluate them yet. Define the identity in Step 3 from the data collected here only. Read the current design afterwards, to compare. Don't run the app at this step.
- **State each assumption in one sentence** when you infer an input instead of finding it. Never do this for the values and the mission: they are found or missing, not assumed.
- **Write `brand-brief.md`** in the project's docs folder, or in `docs/` at the project root when there is none. Give it one section per item under "Data needed", in that order, and fill each one with what you found, including your stated assumptions. Where an item is missing, write exactly `<!-- fill this field please -->`, so a filled field and an empty one are never confused. Mark the optional items "(optional)". For the objective, write `website | app` for the user to keep one. For a missing logo or asset, write in its section what is missing and that the file goes in the project's static assets folder (e.g. `public/`, or `static/` in SvelteKit), not in `brand-brief.md`.
- **Ask in a single message,** listing everything still missing, followed by the assumptions you stated (one sentence each) and a question: is the user happy with them and wants to continue, or wants to change any? Offer two ways to answer: reply in the chat, or fill the placeholders in `brand-brief.md` (easier for long answers) and say when it's ready. Missing logos, images and videos go in the static assets folder either way; the user may also paste them into the prompt box or give a file path or source. List the optional items last and mark them as optional. If nothing is missing and you made no assumption, don't ask anything and go to Step 3.
- **Wait for the reply.** End your turn after asking and don't continue until the user answers. Then write any chat answers and requested changes to the assumptions into `brand-brief.md`, re-read the file, and look in the static assets folder for the files the user added. Ask again only for required items that are still missing; optional items that still have the placeholder stay missing.

### 3. Define the identity (blind to the current design)

Decide each area below from `brand-brief.md`, not from what the project already does. The file is the source of truth for the brand data: what the user wrote there wins over what you inferred.

- **Art style:** pick from the styles listed under "Design practices → Art style", plus shape and components (corner radius, border weight, button shape).
- **Typography:** display and body fonts, scale, weights
- **Layout:** section order, grid, density, how the hero and key content are presented
- **Colour palette**
- **Imagery and icons:** the image type (photos, illustrations, or no images at all, relying on type and colour), how images are treated (crop, colour, borders), and the icon style.
- **Motion:** whether and how elements animate (entrances, hover, scroll effects), and whether 3D or decorative graphics fit the identity. Motion must not change how the site or app works, and must respect the user's reduced-motion setting.
- **Copy:** tone of voice, headings, calls to action, and clarity for the audience. Choose the tone of voice the same way as the other areas. Then read the existing copy against it and note concrete improvements: unclear or generic headings, weak calls to action, jargon or a tone that doesn't fit the audience, and typos.

For each area, write down two candidates. At least one must be a direction the current design does not use. Pick one and give the reason in one sentence, tied to the audience or the logo.

**Don't display these decisions in the conversation.** At the end of this step, create `design-decisions.md` (in the same folder as `brand-brief.md`) with, for each area, the two candidates, the one picked and the reason. Don't wait for an answer: go straight to Step 4.

### 4. Confirm the changes before applying them

Once you have the inputs and have defined the identity, compare it with the project's current design and don't change anything until the user has decided.

- **Identify the conflicts of your proposed identity with the current project design:** (a colour, a font, a spacing scale, a style, a component's look, a piece of copy).
- **List all the conflicts and additions in `design-decisions.md`:** a conflict is something the project already has that your identity would change; an addition is something new the project doesn't have yet. Don't list what already matches. For each conflict or addition mention what the project has now (or "nothing" for an addition), what you propose instead, and the reason in one sentence tied to the data provided about the company.
- **Present only the 4 most important conflicts as a checklist [UI: Multi-Select Checkboxes]:** additions never go in the checklist. Call the User Choice Tool with a multi-choice array (`multiSelect: true`), one option per conflict, at most 4, all in a single question. Option label: the conflict's name in 1–5 words. Option description: what the project has now → what you propose → the reason.
  - **Default = apply.** If the tool supports default values, pre-select every item. If it doesn't, phrase the question as "Check what you want to apply".
  - **Modifications:** tell the user they can change an item through the tool's free-text ("Other") field or notes.
  - **Fallback (no User Choice Tool):** present the same 4 conflicts as a numbered list in a single message, and tell the user how to reply: the numbers they accept, the numbers they reject, and any modification they want to make to an item.
- **Everything not in the checklist** (the additions and any conflicts beyond the 4) is applied as proposed. Say so in the line that follows the checklist, and point the user to `design-decisions.md` to review them.
- **Wait for the decision.** If you used the User Choice Tool, its result is the user's reply: go straight to "Record the decisions". If you used the numbered list, end your turn with it, followed by one short line that the identity is defined and that the user can read `design-decisions.md` for the reasoning behind each decision. Stop and don't continue until the user's reply arrives: no summary, no next step, no action. Don't change any project file and don't continue.
- **Record the decisions** after the user submits their checklist and before applying anything, by adding to the `design-decisions.md` created in Step 3 the accepted changes and the skipped ones, each with its one-line description. This file is the source of truth for the rest of the task.
- **Apply the accepted conflicts and everything that wasn't in the checklist.** Skipped items stay exactly as they are, and the rest of the identity is built around them instead of overriding them.

### 5. Verify against the plan

When you finish, read `design-decisions.md` again, not your memory of it, and compare it with the project as it is now.

- **Each accepted change** is applied. Check it in the files, not in your own summary.
- **Each skipped item** is untouched and still works with the rest of the identity.
- **Report any gap** and fix it, or say why you left it, in one sentence each.

### 6. Follow-up (always the last section of the final message)

Every final message ends with a `Follow-up` section. If you invented or guessed no content and handled no input unclearly, write exactly `Follow-up: nothing to ask.` Otherwise, ask for the real data in one message:

- **Missing images for services or products:** if the project has no images of its services or products, ask the user to provide them so you can include them.
- **Guessed services or products:** if you had to guess or invent the company's services or products, ask the user for their actual list so you can replace your guesses.
- **Missing contact details:** if the user gave no contact information (phone, email, or social media), ask for it so you can include it.

Include only the requests that apply. If you invented or guessed nothing, ask nothing. Don't ask for anything you already found in the project.

## Design practices

Apply these to every template and component you touch, not to the whole codebase. You are allowed to restyle and restructure templates and components. Never add a feature: a behaviour the project doesn't have yet, such as a cart, a login, a payment gateway, a form that sends data or a backend. Sections, content, pages and routes are not features: building or reorganising sections, and creating new pages and routes for the brand's content, are part of the identity work. Visual-only additions that don't change how the site or app works are allowed, such as motion, 3D graphics and decorative effects. You may install packages for them when the effect needs one, such as three.js for 3D graphics or an animation library for motion, added as dependencies with the project's package manager. Keep each package to what the visual effect needs, and don't use it to add functionality.

### Art style

- **Style gives identity; principles make it work.** Pick one or a combination of art styles from your knowledge about the brand (minimalism, flat design, skeuomorphism, Material Design (Google's), neumorphism, glassmorphism, brutalism, Memphis design, retro/vintage, Bauhaus, claymorphism, cybercore, neo-brutalism, scrapbook, surrealism, Y2K aesthetic, pixel art, synthwave, bento grid, editorial design, Swiss design, maximalism, luxury typography, conceptual sketch, ethereal, bohemian, Victorian, cyberpunk, wabi-sabi), then apply the design principles on top: color, rhythm, hierarchy, contrast, spacing, usability, accessibility.
  - **Compare exactly two directions,** and at least one must differ from the current design. Keeping the current style is allowed only when it wins that comparison, with the reason stated.

### HTML

- Use semantic HTML5 elements (`header`, `nav`, `main`, `section`, `article`, `footer`, etc.); never use `<div>` where a semantic element fits.
- Prefer native interactive elements with built-in accessibility and behavior over custom-built equivalents — e.g. use `<details>`/`<summary>` for collapsible dropdowns instead of a `<div>`/button combo with manually managed open state and hand-rolled `aria-expanded`/`aria-controls`/`role` attributes. Reach for a custom component only when no native element covers the interaction.
- Use `data-*` attributes, not classes, for semantic or behavioral template changes that carry no styling of their own — e.g. state, variant, or role flags that the template or script reads (`data-state="open"`, `data-field="email"`, `data-valid="true"`). Classes are for styling only. When CSS needs to react to such a flag, select it with an attribute selector (`[data-state="open"]`) rather than toggling a class for it.

### Fluid design

- **Fluid by default:** define the spacing and type tokens, and size layout, with `clamp()`, `min()`/`max()`, relative units (`rem`, `%`, `vw`/`vh`) and custom properties. Avoid fixed pixel widths. Add a breakpoint only for a structural change fluid values can't express, such as swapping a nav for a menu.
- **Fluid in height too:** never set `height` on content that must be seen (use `min-height`), and never hide overflow to fit one screen. Use `svh` for sizes that must never be cut off, not `vh` or `lvh` on phones. Use `dvh` only where a size that follows the mobile address bar is acceptable.
- **Text and calls to action stay whole; media yields:** limit images and illustrations by height (e.g. `max-height: min(50svh, 40rem)` with `object-fit: cover` or `contain`), and give flex or grid children `min-height: 0` so they can shrink. Height media queries are for structural changes only, such as dropping a decorative image on a landscape phone.
- **No horizontal scroll at any width (at least it is intended):** media and images use `max-width: 100%`, and the page keeps its natural height so scrolling stays available.
- **Test at small and short viewports,** such as 320×568 and a landscape phone (about 667×375), and check that no text, call to action or image is cut off in the first view.

### Images

- **Missing images:** if the layout requires an image other than the logo and the project has none for that place, leave an empty placeholder space there, with the layout's size and proportions. Don't remove the space and don't invent an image. Step 6 asks the user for the missing images.

### Accessibility

- All UI components must meet WCAG 2.1 AA: semantic HTML elements, descriptive `alt` text, keyboard navigability, visible focus indicators, sufficient colour contrast.
