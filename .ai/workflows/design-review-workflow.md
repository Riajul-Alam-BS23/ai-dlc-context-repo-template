# Design Review Workflow

Turn a design delivery (Figma or similar) into developer-ready module specs. Skip it for projects without a UI.

**Use it when** designs arrive for a module marked "Design pending".
**Output:** an updated module doc with confirmed screens, states and components, plus any new design tokens.

```
Delivery received -> 1 Identify modules -> 2 Extract tokens -> 3 Review screens -> 4 Update module doc -> 5 Update design-system docs -> 6 Log open questions
```

## 1. Identify affected modules

- [ ] Match screen names to modules in `docs/05-breakdown/modules/`
- [ ] Note screens that span modules, or that have no ticket yet
- [ ] Decide if any ticket must be split or merged

## 2. Extract design tokens (first delivery or a redesign)

| Token | Value | Usage |
|---|---|---|
| Primary | {hex} | Buttons, active states |
| Error | {hex} | Error text and borders |
| Text primary | {hex} | Body text |
| Background | {hex} | Screen background |

Typography: style, font, size, weight, usage. Spacing and radius too if the design defines them.
Record them in the architecture or design-system doc, then update the theme files in the **code repo**.

## 3. Review each screen

```
### {Screen name}
Navigation: where it sits in the flow
Layout: sections top to bottom, fixed elements, scroll behaviour
Components: each interactive element and its states; reusable vs screen-specific
States: empty, loading, error, success
Navigation triggers: tap X -> Y; back -> Z
Edge cases shown by the designer
Open questions
```

## 4. Update the module doc

1. Remove the "Design pending" banner.
2. Set each UI ticket's design status to Designed, and expand its description.
3. Split a ticket that now covers several screens. Add tickets for screens nobody planned.
4. Note key design decisions ("address form is a bottom sheet, not a new screen").

## 5. Update design-system docs

- [ ] Design-system doc updated if it exists
- [ ] New reusable components listed as work to build

## 6. Log open questions

| # | Screen | Question | Status |
|---|---|---|---|
| 1 | | | Pending |

Keep them in the module doc or `docs/05-breakdown/modules/{NN}-{module}-open-questions.md`.

## Done when a developer

1. knows exactly which screens to build,
2. knows the states each screen must handle,
3. knows which components are reusable,
4. knows the navigation flow,
5. has no blocking questions.
