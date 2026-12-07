# Design memo: input validation in behavior contracts (bead spectrum-design-data-9fe.20, discussion #2337 gap G9)

Sources: the repo checkout in this worktree; a local React Spectrum checkout at `~/Spectrum/react-spectrum` (commit 360e35170, 2026-11-13; I read the source, not the web docs); the A2UI v1.0 protocol spec and its Basic Catalog Guide on a2ui.org; and `bd memories behavior` (behavior-1b-decisions: A511 says event transitions are data in the `interactive` pattern, and A512 says per-platform key bindings are proposed as shapes first).

## Recommendation

1. **Keep rules as component options, and name them in a new contract `validation` block.** The block works like `range`, which names `value`/`min`/`max`/`step`. The runner evaluates the rules, so no platform has to reimplement them. The vocabulary is `required`, `minLength`, `maxLength`, `pattern` (using the A2UI regex dialect), `type` (email, url) and `min`/`max`. Each one maps one-to-one onto an A2UI basic-catalog function. "Custom" is not a rule. It is the app setting `isError`.
2. **Timing is two new event intents and one reused one.** `commit` means the user committed an edit (the native `change` event). `validate` means the form asked the field to check itself (the native `invalid` event on submit). `reset` means the form was reset. Errors are shown **on commit, as a snapshot**, which is what S2 does by default. Realtime display is just an adapter that raises `commit` after every `input`. It is not a contract option.
3. **`isError` stays app-owned and always wins when it is `true`.** The rules derive a separate shown-invalid state. The `invalid` facet is `isError OR shownInvalid`. The help text shows `errorMessage` while the field is invalid and a message exists. Otherwise it shows `helpText`. This matches S2 `HelpText`.
4. **The contract states what assistive tech gets, not how it is produced.** That means `aria-invalid`, `aria-required`, and `aria-describedby` pointing at the help text. React Aria's `validationBehavior` (`aria` vs `native`) is an adapter choice, the same way key bindings are per platform.
5. **Ship in two steps.** First, a data-only slice for text field and text area, which works today: an `invalid` facet from `isError` and a `describedby` relation. Second, an engine slice in `sdk/core` for rule evaluation, the new intents and a value-carrying `input` step.

## What exists today

- The `text` pattern explicitly leaves validation out: "Typing, selection, IME and autocomplete are not modeled" (`packages/design-data/behaviors/patterns/text.json:4`). The spec lists what is missing: no `aria-describedby` or `aria-errormessage`, and no `maxLength` (`packages/design-data-spec/spec/behavior-contract.md:113`).
- The text-field contract lists `isError` and `isRequired` in its state (`packages/design-data/behaviors/text-field.json:8-9`). It copies them to `aria-invalid` and `aria-required`, and leaves each attribute out while the option is false (`text-field.json:21-34`). Nothing says when `isError` becomes true.
- The text-field component has these options: `isRequired` (`components/text-field.json:115`), `isError` ("overrides show valid icon", `:119-123`), `helpText` and `errorMessage` (`:125-126`). It has no `minLength`, `maxLength`, `pattern` or input type. Text area does have `inputType` (text, url, phone, email, password) (`components/text-area.json:124-132`).
- The guidelines say error text replaces help text, and help text comes back once the error is resolved (`components/text-field.json:60`, `components/help-text.json:27`). Error text should be 1 to 2 sentences that show a solution, for example "Enter your email address." (`text-field.json:64`).
- Anatomy gap: the `help-text` part is present only when `helpText` is set (`text-field.json:192-196`). A field with only `errorMessage` would never show its error.
- Relations already exist. A `describedby` relation can have a `when` guard over facets, and the spec says "field label and help text would adopt it next" (`behavior-contract.md:204-208`).
- The registered intents include `input` (from the accessibility vocabulary, `registry/intents.json:37-40`) and `submit` (`:115-118`). There is no commit, validate or reset intent (`behavior-contract.md:44-46`).
- The runner reads a missing option as `false` (`behavior-contract.md:333`). So unset and `false` cannot be told apart today. This matters for question 3.

## Reference behavior

**React Spectrum (source).**
- The hook defaults to `validationBehavior = 'aria'` (`react-stately/src/form/useFormValidationState.ts:107`, `react-aria/src/textfield/useTextField.ts:198`). The React Aria Components `TextField` defaults to `'native'` (`react-aria-components/src/TextField.tsx:107`), and so does `Form` (`Form.tsx:62-65`). S2's TextField wraps the RAC component, so **S2 is native by default**.
- A controlled `isInvalid` (true *or* false) beats everything else. The order is controlled, then server errors, then the `validate` function, then built-in checks (`useFormValidationState.ts:116-123, 186-191`).
- In `aria` mode, errors are displayed in realtime (`:186-191, 198`). In `native` mode, the displayed state is a snapshot that only updates on `commitValidation` (`:167-178, 221-227`).
- A commit happens on the input's `change` event (`react-aria/src/form/useFormValidation.ts:91-93`). It also happens on the form's `invalid` event, which additionally focuses the first invalid field and forces a keyboard focus ring (`:67-89`).
- Native mode pushes errors into `setCustomValidity` and reads `ValidityState` back (`:37-56`).
- Native mode renders `required`. `aria` mode renders `aria-required`. Both render `aria-invalid` (`useTextField.ts:232-234`).
- The error message is linked with `aria-describedby`, not `aria-errormessage`, because VoiceOver and NVDA do not support the latter (`react-aria/src/label/useField.ts:51-61`, comment at :55).
- S2 `HelpText` shows the description only when the field is not invalid. When invalid, it shows the error (`@react-spectrum/s2/src/Field.tsx:416-432`).

**A2UI v1.0.**
- Input components carry `@checks`, a list of `CheckRule { condition, message }`. A condition is a function call or a binding that returns a boolean or a `ValidationResult { valid, code, message, severity }`.
- The basic catalog defines `required` (rejects null, `""` and `[]`), `regex` (a safe ECMAScript subset with a 256-character pattern cap and a 4096-character value cap), `length {min,max}`, `numeric {min,max}`, `email`, and `and`/`or`/`not`. A failed check on a Button disables it.
- Evaluation is reactive. The spec pages I read say nothing about display timing (blur, touched, submit), so in practice it is realtime and left to the renderer.

## 1. Rule vocabulary

| Rule | Data home | A2UI check | Web (native) | Note |
|---|---|---|---|---|
| required | option `isRequired` (exists) | `required` | `required` attr | Empty means unset, null or `""`, the same as `hasValue` (`behavior-contract.md:105`) |
| minLength / maxLength | new options `minLength`, `maxLength` | `length {min,max}` | `minlength`, `maxlength` | Native `maxlength` blocks typing, so it rarely fires. The contract still evaluates it |
| pattern | new option `pattern` | `regex` | `pattern` attr | Adopt the A2UI dialect and safety caps. Native `pattern` is whole-value (anchored), A2UI is search-based, so the contract defines whole-value matching and an exporter wraps it in `^(?:...)$` |
| type email / url | `inputType` (text-area has it; add it to text-field) | `email`; url has none (`regex`) | `type=email/url` | `phone` and `password` add no rule |
| min / max | number field's existing `minValue`/`maxValue` via `range` | `numeric {min,max}` | `min`, `max` | Reuse the `range` block. Do not duplicate it |
| custom | app sets `isError` (+ `errorMessage`) | custom function or `ValidationResult` | `validate` fn / `isInvalid` | Not data. Server errors land here too |

**Where it lives.** The rule *values* are per-instance props in S2 (`isRequired`, `minLength`, `maxLength`, `pattern`, `type`), so they belong in **component options**. The contract only names which options are rules, just as `range` names `value`/`min`/`max`/`step` (`behavior-contract.md:77`):

```json
"validation": { "required": "isRequired", "minLength": "minLength", "maxLength": "maxLength",
                "pattern": "pattern", "type": "inputType", "invalid": "isError", "message": "errorMessage" }
```

A new `validation` pattern holds the transitions for `commit`, `validate` and `reset`. `text` stays as it is, and each text contract extends both patterns. Patterns do not carry rules. A contract-only list of checks, as A2UI does it, would duplicate options the component already declares.

**Messages.** Spectrum has one `errorMessage` per field, and its guidance is to restate the requirement (`text-field.json:64`). An A2UI exporter emits one check per rule and gives each the field's `errorMessage`. Per-rule messages are question 7.

## 2. Timing

**Intents to register** (`category: event`, adapter-raised, not keys):
- `commit`: the user committed an edit. On the web this is the native `change` event, which fires on blur after a change, or on Enter in some inputs. A blur with no edit raises nothing. So tabbing through an empty required field shows no error, which matches native behavior.
- `validate`: the form asked the field to check itself (submit). It differs from the existing `submit` intent, which is the field's own submit and emits `submit` (`text.json:29-34`).
- `reset`: the form was reset. It clears the shown state.
- `input` (already registered) becomes usable as a vector step that carries `value`, the way `move` carries `position` (`behavior-contract.md:88`). It sets `value` and emits `change`. Typing itself stays unmodeled.

**Which transitions change the shown state.** The `validation` pattern publishes a facet `shownInvalid`, like `focusVisible`, which is pattern state and not an option (`behavior-contract.md:176-178`):
- `commit` and `validate` set it to the current rule result (a snapshot).
- `reset` sets it to false.
- `input` leaves it alone, so an error stays until the next commit. This is S2 native (`useFormValidationState.ts:188-191`).
- `invalid` = `isError` is `true`, or `shownInvalid` is `true`. Only the runner can compute this, because evaluating a rule is not an option match.

**Realtime vs on commit.** S2 shows errors on commit by default, and the guidelines describe in-line validation as help, not punishment (`text-field.json:64`). For realtime (S2 `aria` mode), an adapter raises `commit` after every `input`. The contract does not change, and the vectors cover both modes because they name intents.

**How this fits the patterns.** `interactive` keeps its `blur` transition (`interactive.json:17-20`). Validation never hangs off `blur` because, on the web, blur alone is not a commit. The same holds for picker and combo box, which commit on selection.

## 3. Who owns `isError` and `errorMessage`

**Both.** `isError` is app-set and forces invalid when `true`, which covers custom and server errors. The rules derive `shownInvalid`. The `invalid` facet ORs the two. `aria-invalid`, the error icon (`text-field.json:179-182`) and the help text all key off `invalid`, not off `isError`. The recipes move to the `invalid` facet when they migrate to facets.

**Precedence differs from S2 in one case.** In S2, a controlled `isInvalid={false}` suppresses built-in errors (`useFormValidationState.ts:116-123`). The runner cannot distinguish `false` from unset (`behavior-contract.md:333`), so with the recommended OR, `isError: false` defers to the rules. Matching S2 would need the runner to treat unset as different from `false` for this one option (question 3).

**What the help text shows** (one slot, matching `Field.tsx:416-432` and `help-text.json:27`):

| invalid | errorMessage | helpText | help-text shows | field `aria-describedby` |
|---|---|---|---|---|
| true | set | any | error (negative variant) | help-text |
| true | unset | set | nothing (S2 hides the description) | none |
| false | any | set | description (neutral) | help-text |
| false | any | unset | nothing | none |

So an invalid field with no message gets only `aria-invalid`: assistive tech hears "invalid" and no reason. The spec should mark that as a WCAG 3.3.1 authoring error and SPEC-119 should warn on it. The anatomy `presentWhen` for `help-text` also has to cover the error row (question 6).

**What assistive tech hears.** On commit or validate, the field gets `aria-invalid="true"` and is described by the help text that now contains the error. There is no live announcement: React Aria uses none, and the `feedback` pattern's live regions are for messages the system shows unasked (`behavior-contract.md:202`). On submit, focusing the first invalid field is form-level, adapter-owned behavior (`useFormValidation.ts:74-85`), like the tooltip's "one open at a time" (`behavior-contract.md:238`). Add WCAG 3.3.1, 3.3.2 and 3.3.3 to the contract's `wcag`.

## 4. `aria` vs `native` validation, and staying neutral

The contract fixes the observable outcome: the `invalid` facet, the `required` state, the `describedby` relation, and *when* they change, as intents. `validationBehavior` decides who runs the rules (the browser through `ValidityState`, or JavaScript) and whether `required` or `aria-required` is rendered (`useTextField.ts:232-233`). Both produce the same accessibility tree: HTML `required` exposes required = true. So it belongs to the adapter.

This follows the existing split. `semantics.ariaState` is the web name, and "other platforms map the same state through their own adapter" (`behavior-contract.md:56`). Keys live in `bindings/<platform>.json`, not in contracts (`:299-320`, A512). The toast duration is adapter-owned (`:270`).

A native web adapter:
- maps `change` to `commit`, `invalid` to `validate`, and form `reset` to `reset`;
- feeds the runner's rule result into `setCustomValidity`, so browser and contract agree.

An iOS or Android adapter raises `commit` on end-editing and `validate` from its form controller. No data field names `aria` or `native`. Leave `aria-errormessage` out and use `describedby` (`useField.ts:55`).

## 5. Vectors (text-field suite)

V1 to V3 run on the current runner once slice 1 lands, because they only need facets, `aria` and `relations` (`behavior-contract.md:57, 208`). V4 and V5 need slice 3: the `validation` block, the `commit`/`validate`/`reset` intents and the `input` step with `value`. `hideLabel: false` is set because the runner applies no defaults (`:113`).

```json
{ "name": "an error with a message describes the field by the help text",
  "start": { "value": "ab", "hideLabel": false, "isError": true,
             "errorMessage": "Enter your email address.", "helpText": "We never share it." },
  "steps": [{ "intent": "blur" }],
  "expect": [{ "after": 1, "facets": { "invalid": "true" },
    "aria": { "aria-invalid": "true" },
    "relations": [{ "from": { "part": "field" }, "kind": "describedby", "to": { "part": "help-text" } }] }] },

{ "name": "an error with no message hides the help text from the field",
  "start": { "value": "ab", "hideLabel": false, "isError": true, "helpText": "We never share it." },
  "steps": [{ "intent": "blur" }],
  "expect": [{ "after": 1, "aria": { "aria-invalid": "true" },
    "relations": [{ "from": { "part": "field" }, "kind": "describedby",
                    "to": { "part": "help-text" }, "present": false }] }] },

{ "name": "a valid field with help text is described by it",
  "start": { "value": "ab", "hideLabel": false, "helpText": "We never share it." },
  "steps": [{ "intent": "blur" }],
  "expect": [{ "after": 1, "facets": { "invalid": "false" }, "aria": { "aria-invalid": null },
    "relations": [{ "from": { "part": "field" }, "kind": "describedby", "to": { "part": "help-text" } }] }] },

{ "name": "required: blur without an edit shows nothing, validate shows the error",
  "start": { "value": "", "hideLabel": false, "isRequired": true, "errorMessage": "Enter your email address." },
  "steps": [{ "intent": "focus", "via": "keyboard" }, { "intent": "blur" }, { "intent": "validate" }],
  "expect": [
    { "after": 2, "facets": { "invalid": "false" }, "aria": { "aria-invalid": null, "aria-required": "true" }, "emit": [] },
    { "after": 3, "facets": { "invalid": "true" }, "aria": { "aria-invalid": "true" }, "emit": [] }] },

{ "name": "minLength shows on commit and keeps the snapshot until the next commit",
  "start": { "value": "", "hideLabel": false, "minLength": 3 },
  "steps": [{ "intent": "input", "value": "ab" }, { "intent": "commit" },
            { "intent": "input", "value": "abc" }, { "intent": "commit" }, { "intent": "reset" }],
  "expect": [
    { "after": 1, "facets": { "invalid": "false" }, "emit": [{ "change": { "value": "ab" } }] },
    { "after": 2, "facets": { "invalid": "true" }, "aria": { "aria-invalid": "true" } },
    { "after": 3, "facets": { "invalid": "true" } },
    { "after": 4, "facets": { "invalid": "false" }, "aria": { "aria-invalid": null } },
    { "after": 5, "facets": { "invalid": "false" } }] }
```

One more vector belongs with slice 3: `isError: true` with valid rules stays invalid after `commit` and after `reset`, which pins the OR precedence. Note that `emit` is written above as a list. Check it against the exact object shape the runner expects (`{ "change": {...} }`, `behavior-contract.md:57`) before landing.

## 6. Components affected, and the slice plan

| Component | Contract today | Options today | Gap |
|---|---|---|---|
| text-field | yes, `isError`/`isRequired` copied | isRequired, isError, helpText, errorMessage (`components/text-field.json:115-126`) | minLength, maxLength, pattern, inputType; help-text `presentWhen` |
| text-area | yes, same (`behaviors/text-area.json:8-9`) | same plus inputType (`text-area.json:111-132`) | minLength, maxLength, pattern |
| search-field | yes | no isError, isRequired or errorMessage | data first, if wanted (S2 SearchField validates) |
| number-field | yes, range only (`behaviors/number-field.json:5`) | isError, isRequired, helpText (`number-field.json:101-117`) | no errorMessage; no aria-invalid/required in contract; min/max via range |
| date-field, time-field | yes | isRequired, helpText, isError (`date-field.json:53-57`) | no errorMessage; no semantics |
| checkbox | yes | isError only (`checkbox.json:101`) | no isRequired |
| checkbox-group, radio-group | yes (group) | isRequired, isError, errorMessage (`checkbox-group.json:69-96`, `radio-group.json:131-143`) | no semantics. `aria-required` is valid on `radiogroup`, but not on role `group` (check where S2 puts it) |
| picker, combo-box, date-picker | no contract | isRequired, isError, errorMessage | wait for their contracts; commit on selection |
| tag, calendar | `isError` is a visual variant (tag) | | out of scope |

**Slices (one PR each):**
- **S1, data only (text-field, text-area).**
  - Facets: `invalid` from `isError`, and `hasHelpText`/`hasErrorMessage` (any-of plus `otherwise`, like `hasValue`).
  - Semantics: switch `aria-invalid` to the `invalid` facet map.
  - Relation: `describedby` field to help-text, `when` `any[ all[invalid, hasErrorMessage], all[not invalid, hasHelpText] ]`.
  - Also: register the facets in `registry/facets.json`, add WCAG 3.3.x, vectors V1 to V3, and update the spec's Text inputs section and the `text.json` description. No runner change.
- **S2, component data.** minLength, maxLength and pattern on text-field and text-area; inputType on text-field; errorMessage on number, date and time field; isRequired on checkbox; help-text `presentWhen` for the error row. Each needs a changeset. No render change is expected, but run render-compare because anatomy changes.
- **S3, engine (`sdk/core`).**
  - Schema `validation` block and `validation` pattern.
  - Register `commit`, `validate` and `reset`.
  - `input` step with `value`.
  - Rule evaluator: required, length, A2UI-dialect regex with its safety caps, email, url, plus range bounds.
  - The `shownInvalid` snapshot and the computed `invalid`.
  - Checks: SPEC-118/119 for the block (options in `state`, an invalid-without-message warning), and pins.
  - Vectors V4 and V5 plus the precedence vector.
- **S4, rollout.** Number, date and time field, checkbox, and the groups, applying S1 and S3 data to each.
- **S5.** Picker, combo box and date picker when their contracts land.

## 7. Risks

- **The runner gets a regex engine.** It is a ReDoS surface, and its dialect diverges from both native `pattern` (anchored) and A2UI (search). Mitigation: the A2UI dialect, its caps, and an explicit whole-value rule.
- **`isError: false` diverges from S2's controlled semantics**, because the runner cannot represent unset vs false.
- **Snapshot vs live display is a UX choice** that the contract would freeze for every platform.
- **Native `maxlength` truncates input**, so a `maxLength` error vector describes something a native web adapter never shows. Vectors still assert the rule.
- **A2UI says nothing about timing**, so an A2UI renderer that follows our catalog may show errors in realtime. The mapping covers rules, not timing.
- **Recipes keyed on `isError`** have to move to the `invalid` facet, or derived errors will not draw the error icon or border.

## Open questions for the owner

1. **Where rules live.** (a) Component options plus a contract `validation` block that names them. **Recommended.** (b) A contract-only `checks` list, A2UI style. (c) Defaults in a pattern.
2. **Display timing.** (a) Snapshot on `commit`/`validate`, like S2 native. **Recommended.** (b) Live after the first commit ("touched"). (c) Always realtime. (d) No timing in the contract; adapter only.
3. **`isError` precedence.** (a) OR: `true` forces invalid, `false` or unset defers to the rules. **Recommended.** (b) S2 controlled tri-state: needs the runner to treat unset as different from `false` for `isError`. (c) `isError` only, with no derived validity.
4. **aria vs native.** (a) Adapter choice, not in the data; the contract fixes the accessibility outcome. **Recommended.** (b) A `validationBehavior` component option. (c) A per-platform declaration in `bindings/<platform>.json`.
5. **Vectors.** (a) Land V1 to V3 with S1 and V4 to V5 with S3. **Recommended.** (b) Hold all vectors until S3.
6. **Scope order.** (a) Text field and text area first, then number/date/time and groups, then picker/combo with their contracts. **Recommended.** (b) Every component with `isError` in one pass. (c) Text inputs only; defer the rest.
7. **Messages.** (a) One `errorMessage` per field, reused for every A2UI check. **Recommended.** (b) Per-rule message options. (c) Rule codes (A2UI `code`) with app-localized text.

**What would change this:**
- If S2 switches its default to `aria`, the timing recommendation moves to realtime.
- If A2UI specifies when errors are displayed, align with it.
- If iOS or Android owners need a spoken announcement on error, add a live relation or the `feedback` pattern.
- If the owner wants contracts to model form-level behavior (submit gating, focusing the first invalid field), a form contract would own `validate`.

---
I didn't check: the exact `emit` shape in vectors V1 to V5 against the runner; whether S2 CheckboxGroup puts `aria-required` on the group or on each checkbox; whether `presentWhen` can express "or". The A2UI pages I read don't specify display timing at all; that is a gap in what I read, not something A2UI says.
