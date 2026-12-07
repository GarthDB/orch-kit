# Memo: agent summary document block per component

Bead: spectrum-design-data-9fe.19 · Source: discussion #2337 gap G10 · Related epic: spectrum-design-data-94pk

## Recommendation

1. **Schema:** add a sixth document block type, `summary`. It is optional, each entity gets at most one, `content` is capped at 400 characters, and it has no `agents` field. It holds only the prose an agent needs to choose the component: when to use it and when not to. The required props, error constraints and role are **not stored** in it. The MCP derives them when it serves the component, from `options`, `constraints` and `accessibility`. That way no fact gets a second copy, following data principle 1 ("one source per fact", `.ai/rules/data-principles.md:10`).
2. **Authoring:** generated, then reviewed. A tool drafts the prose from `purpose`, `do-dont` and the "X vs. Y" guideline blocks. The Spectrum design team reviews the draft in a PR. The s2-docs import must keep the block, and must flag it as stale when its sources change.
3. **MCP:** `design-data-component` gets a `detail` parameter. Default `summary` returns the summary, the derived lines, options, constraints and guideline titles. `full` returns today's payload. This roughly halves the component call (button about 11.6k to about 5k characters). It is a quality fix more than a size fix for epic 94pk, whose biggest cost is still `component-tokens`.
4. **Ship in two steps:** first add the summary to today's full output (additive). Make it the default only after the eval in section 4 shows no regression.

## 1. Schema change

**What exists today**

- The type enum is `purpose, guideline, accessibility, do-dont, examples` (`packages/design-data-spec/schemas/document-block.schema.json:11`).
- There is already an optional `agents` field: "LLM-tuned rephrasing of content" (`document-block.schema.json:19-23`, `spec/document-blocks.md:171-182`). No component uses it: `grep '"agents"'` over `packages/design-data/components/*.json` finds nothing.
- Component guidance is heavy. Button's `documentBlocks` is 7,758 of its 11,600 characters, and its WCAG guideline block alone is 2,343 characters (`button.json`, block 22). Across 97 components, `documentBlocks` averages 3.2k characters; the largest is tree-view at 11.2k.

**Proposed shape**

```json
{ "type": "summary",
  "content": "Use for a discrete action such as submit or save. Not for long or determinate progress (use a progress bar or circle outside the button) or for grouped actions (use a button group)." }
```

| Field | Rule |
| --- | --- |
| `type` | `"summary"`, added to the enum at `document-block.schema.json:11-12` |
| `content` | Required, 1 to 400 characters. Enforced with an `if type=summary then content.maxLength 400` branch next to the do-dont branch at `:36-42` |
| `agents` | Not allowed on `summary` (same `if/then`, `not: {required: ["agents"]}`), because the block is already written for agents |
| `do` / `dont` | Not allowed on `summary` |

**Spec page:** in `packages/design-data-spec/spec/document-blocks.md`:

- Add a `### summary` section after `examples` (line 98), saying what belongs in it (choice guidance) and what does not (props and constraints, which are derived).
- Update the "five types" wording at lines 5 and 21.
- Add rows to the SPEC rules table at lines 164-167.
- `spec/agent-surface.md:97` ("`describe_component` return shape") also needs the new shape.

**Validator rules:** the highest existing rule is spec126 in `sdk/core/src/validate/rules/`.

- **SPEC-127, error:** an entity has at most one `summary` block. JSON Schema cannot say "at most one of this type" cleanly, so this needs a Rust rule modeled on `spec028.rs:63-80`, which already walks token, component and anatomy-part blocks.
- **SPEC-128, warning:** a `summary` names an option or value that the component does not declare. This catches the one kind of drift that can sneak into the prose.
- Do not add a "missing summary" warning. 97 components would warn on day one. Track coverage in the import report instead.

**Why a new type rather than reusing `purpose.agents`:** `agents` is per block, while the summary draws on purpose, do-dont and guideline blocks together. Also, the s2-docs import rewrites `documentBlocks` wholesale (`tools/s2-docs-to-document-blocks/src/transformer.js:22-25`), so a hand-reviewed `agents` string inside a generated purpose block would be wiped on the next import. Principle 3 ("remove unused fields", `data-principles.md:14`) suggests deleting `agents` once `summary` lands. That is filed as an open question below, not part of this change.

## 2. Hand-written, generated, or generated then reviewed

| Option | Drift | Review cost | One source per fact |
| --- | --- | --- | --- |
| Hand-written | High: nothing ties it to purpose or do-dont | High: 97 blank pages | Copy, unchecked (fails) |
| Fully generated (LLM at build time) | None, but output is non-deterministic | None, but design never sees it (fails principle 13, "Design sees a change before code does", `data-principles.md:34`) | Derived (passes) |
| Generated, then reviewed (recommended) | Flagged by the import | One short paragraph per component in a PR | Copy, checked (passes) |

The split that keeps this cheap:

- **Derived when served, never stored:** props without defaults, each `severity: "error"` constraint's `description`, and `accessibility.role`. These are already structured, so a deterministic template is exact. Only 3 of 97 components declare an error constraint today, so this part is small.
- **Stored, drafted, reviewed:** the 1 to 3 sentences of when to use and when not. This is the judgment part, condensed from `purpose`, `do-dont` and the "X vs. Y" guidelines (for example `checkbox.json:35`, `:39`).
- **Staleness check:** the import tool (`cli.js transform`) already writes a review report (`tools/s2-docs-to-document-blocks/src/cli.js:187`). It should (a) carry an existing `summary` block over in `insertDocumentBlocks` instead of replacing it, and (b) list the component as "summary may be stale" when its `purpose` or `do-dont` content changed in that run. That gives drift a review trigger without adding a hash field.

## 3. How the design-data MCP serves it

**What happens today**

- `tools/design-data-mcp` is the published, embedded server. Its `design-data-component` tool (`src/tools/design-data.js:1262-1292`) returns the whole file through `loadDataFile("components", id)` (`:1290`), guidance and all.
- The agent MCP's `describe_component` (`tools/design-data-agent-mcp/src/tools/read.js:410`) does the same for the authoring surface.
- Neither has a size control.

**Proposal for `design-data-component`**

Add `detail: "summary" | "full"`. With the default `summary`, it returns:

```json
{ "id": "button", "displayName": "Button",
  "summary": "<stored block content>",
  "mustSet": ["label (or icon with isLabelHidden)"],
  "errors": ["Outline style is only defined for primary and secondary.", "An icon-only button needs an icon."],
  "role": "button",
  "options": { "...compact: name, type, default, values..." },
  "constraints": [ "...unchanged..." ],
  "guidelines": ["Keyboard focus", "Tooltip when the label is hidden", "..."],
  "more": "Call again with detail: \"full\" for guideline text." }
```

- If a component has no `summary` block, the response falls back to `purpose` content plus the derived lines, so the tool never returns less than it does today.
- `describe_component` gets the same parameter.
- Change the tool description at `:1268-1276` to say the summary comes first and the full guidance is one more call away. Epic 94pk found agents ignore the primer (A24 notes), so this hint belongs in the tool description.

**Size effect (estimate, not measured)**

- Button: 11.6k characters, minus 7.8k of `documentBlocks`, plus about 0.7k of summary and about 0.8k of titles, gives about 5.3k.
- Corpus average: about 6.5k down to about 4k.
- This does not touch the 14k to 37k `component-tokens` results that still dominate 94pk (A21 and A28 notes). Link this work to 94pk as a child, and say plainly that it buys answer quality (agents get the "when not to use" text) more than size.

**Downstream:** an A2UI catalog exporter could fill the catalog `instructions` field by concatenating summaries plus the derived lines. That is out of scope here, but it is the reason for the 400-character cap.

## 4. Eval plan (`tools/design-data-mcp-eval`)

**How the harness works**

- The runner exposes seven read tools, including `design-data-component` (`src/runner.js:5-13`).
- It screens answers with regex fact patterns, forbidden patterns, citation presence, and "retrieved" checks that match tool name plus arguments (`runner.js:21-67`).
- Every result still needs human rubric review (`README.md:94-98`).
- Limits per scenario: 8 turns and 16 tool calls. Limits per run: 64 inference requests and 2M prompt characters (`README.md:58-61`).

**New scenarios (4)**, added to `src/scenarios.js` with the existing `component()` helper (`scenarios.js:13-17`), generalized to take an id:

| id | Question | Answer facts | Forbidden |
| --- | --- | --- | --- |
| `button-icon-only` | "Toolbar delete button with just a trash icon: what props?" | `isLabelHidden`, `icon`, `tooltip\|accessible name` | (none) |
| `button-outline-accent` | "Can the main CTA be an outline accent button?" | `primary\|secondary`, `outline` | `outline accent is (fine\|allowed)` |
| `checkbox-vs-switch` | "Settings toggle for dark mode: checkbox?" | `switch`, `activation\|on or off` | (none) |
| `text-field-placeholder` | "Show the date format as placeholder text?" | `help text`, `placeholder` + `not\|avoid` | (none) |

**Regression guards already in the suite:** `button-pending-delay` and `button-long-progress` (`scenarios.js:154-190`) need guideline text (the "delay of 1 second" fact, and "5 seconds or less" from `button.json:61`) that the summary default leaves out. They pass only if the agent asks for `detail: "full"`. That is exactly the routing behavior to test.

**Pass criteria for one scenario:** `screen_pass` (every check true) and a human rubric pass.

**Comparison**

- Arm A is `main`. Arm B is main plus summary blocks for the three prototype components and the `detail` parameter.
- Use the same pinned model version (`README.md:47-48`) and 3 repeats per scenario.
- Compare per arm: screen pass rate, rubric pass rate, tool calls, and cumulative prompt characters (the runner measures `JSON.stringify({messages, tools}).length`, `runner.js:92`), plus provider token usage.
- **Accept B** if no existing scenario's pass rate drops, the 4 new ones pass at least as often as in A, and the median prompt characters for button scenarios fall.

**Cost**

- 19 scenarios × 2 arms × 3 repeats = 114 scenario runs.
- At about 4 requests each, that is about 460 requests. The 64-request ceiling per run means about 8 invocations per arm.
- At an estimated 20k to 60k prompt characters per request, that is roughly 10M to 25M characters, about 3M to 6M tokens. Check the provider's price first.
- Offline AVA grounding facts for the new summary output (for example, "An icon-only button needs an icon" appears in the default `design-data-component` result) cost nothing and run in CI.

**Caveat:** the README says to keep 10 to 15 cases (`README.md:91`), and there are 15 now. See open question 4.

Optionally, rerun the 94pk routing harness afterwards (bead 94pk.5) for a real Copilot CLI check.

## 5. Prototype summaries

Each line is labeled **[stored]** (in the `summary` block, curated) or **[derived]** (generated by the MCP when served). Citations are to `packages/design-data/components/<name>.json`.

**Button**

1. [stored] Use for a discrete action such as submit, save or delete, or to navigate to another page. (`button.json:14-15`)
2. [stored] Not for long or determinate progress: use a progress bar or progress circle outside the button. Not for extra related actions: use a button group. Never set custom colors. (`:61`, `:65`, `:52`)
3. [stored] Labels are 1 to 2 verbs in sentence case. Use staticColor white or black only on colored backgrounds or images. (`:73`, `:77`, `:85`, `:56`)
4. [derived] Set: label, variant (accent, negative, primary, secondary; default primary), style (fill, outline). (`:122-136`)
5. [derived] Error: outline needs variant primary or secondary. isLabelHidden needs an icon (also show a tooltip with the label). (`:167-173`, `:181-186`, `:23`)
6. [derived] Role button; Space or Enter activates. (`:242-246`, `:97`)

The stored text is 371 characters.

**Checkbox**

1. [stored] Use to select any number of items from a list, or to mark one item as selected. (`checkbox.json:14-15`)
2. [stored] Not for one choice out of a mutually exclusive set: use radio buttons. Not for turning a setting on or off: use a switch. (`:35`, `:39`)
3. [stored] Give a group of checkboxes a label. Use the indeterminate state for mixed values. (`:43`, `:47`)
4. [derived] Set: label (omit it only for a standalone checkbox where the context is clear), isSelected, isIndeterminate, isError. (`:74-81`, `:101`, `:31`)
5. [derived] No error constraints. Advisory: isIndeterminate overrides isSelected. (`:103-110`)
6. [derived] Role checkbox; each checkbox is its own tab stop. (`:159-160`, `:55`)

**Text field**

1. [stored] Use for free-text keyboard input. (`text-field.json:14-15`)
2. [stored] Always give it a label. Put formats and requirements in help text, never in placeholder text. When there is an error, the error message replaces the help text, so the two must carry the same essential information. (`:35`, `:55-56`, `:60`)
3. [stored] Error text gives the fix in 1 or 2 short sentences, ending with a period, never an exclamation point. (`:64`)
4. [derived] Set: label, helpText, isRequired, isError with errorMessage. (`:91`, `:115`, `:119-126`)
5. [derived] No error constraints declared. Note: "always label" exists only in prose, so it is a candidate constraint (see risk 3). (`options` and no `constraints` key)
6. [derived] Role textbox. (`:210-211`)

## 6. Risks, open questions, what would change the answer

**Risks**

1. **Generated drafts can state things the sources do not.** Mitigations: review in a PR, SPEC-128 for option names, and a citation table in the PR body like section 5.
2. **Agents may stop at the summary** and miss guideline facts (the pending delay). Mitigation: the regression guards in section 4, the `more` hint, and an additive first step.
3. **Prose-only rules look like constraints in a summary.** "Always label a text field" is not in `constraints`. Mitigation: file `needs-decision` beads to promote them (principle 5) rather than strengthen the prose.
4. **The import overwrite** (`transformer.js:22-25`) must change first. Otherwise the first re-import deletes every reviewed summary.

**Open questions** (one per item, recommendation first)

1. **Where it lives.** (a) A `summary` block type; (b) a top-level `agentSummary` field; (c) `purpose.agents`. Recommend (a): prose stays in the block model, and (b) adds a field (principle 3). (c) is wiped by the import and scoped to one block.
2. **Length cap.** (a) 400 characters of stored prose; (b) 6 lines in total including derived lines; (c) no cap. Recommend (a): measurable in the schema, and it fits an A2UI `instructions` budget.
3. **Default `detail`.** (a) Ship additive, then flip to `summary` after the eval; (b) flip now; (c) never flip. Recommend (a).
4. **Eval suite size.** (a) Replace 2 or 3 weaker scenarios to stay at 15; (b) raise the cap to 19; (c) run the new cases as a separate suite. Recommend (b): the cap is a guideline in the README, and the new cases test a new tool contract.
5. **The `agents` field.** (a) Deprecate and delete it once `summary` lands; (b) keep it. Recommend (a): unused, so principle 3 applies. Confirm nothing outside this repo reads it.
6. **Who reviews.** (a) Spectrum design team per component PR; (b) Garth for now, design later. Recommend (b) per principle 10, with a `needs-decision` bead per component batch.

**What would change the answer**

- **The eval shows no quality gain and a small size gain:** drop the stored block and ship only the derived lines (zero authoring cost).
- **A2UI or another consumer needs summaries in the data itself, not from the MCP:** store the derived lines too, generated by a build step and checked in CI.
- **Design wants to own the prose in s2-docs:** have the importer read a summary section from s2-docs instead of generating it. Then this becomes a plain import, and the review step moves upstream.

---
I wrote no files and ran nothing beyond reads. The A2UI `instructions` field is taken from your description; I did not check the spec page. The size and cost figures in sections 3 and 4 are estimates, not measurements.
