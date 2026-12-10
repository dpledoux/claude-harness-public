---
name: component-design
description: Spec a UI component before implementation — props, variants, states, accessibility, persona-specific considerations, and Tailwind/shadcn integration notes. Use before building any new shared component.
---

# component-design

## Philosophy & when to use

Implementing a component without spec'ing it = rebuilding it three times. The first time is what you guessed; the second time is when you discover the loading state; the third time is when someone asks "what does it look like for an investor vs. a broker?"

A component spec catches all three rounds upfront.

**Invoke when:**
- A new shared component is needed (lives in `prototype/src/components/`).
- An existing component is gaining a major variant or new state.
- A component will have persona-specific behavior.

**Skip when:**
- The "component" is a one-off layout for a single route.
- It's a wrapper over a shadcn component with no new behavior.

## Structural rules

Component spec files MUST include:

1. **Component name** + 1-line purpose
2. **Props** — TypeScript interface, with each prop documented (when to set, default, edge cases)
3. **Variants** — visual variations (intent, size, density). Table format.
4. **States** — loading, empty, error, disabled, success. Each described.
5. **Accessibility** — keyboard nav, ARIA attributes, focus management, screen reader behavior
6. **Persona considerations** — if the component renders differently per persona, document each
7. **Composition** — what shadcn primitives it uses; what other components it composes with
8. **Mockup** — link to or inline an HTML mockup
9. **Out of scope** — what this component is NOT responsible for

## Naming & storage

- File path: `design/component-library/{ComponentName}.md`
- ComponentName is PascalCase (matches React convention).
- One file per component. Variants live inside, not as sibling files.

## Worked example outline

```markdown
# DealCard

A summary card for a single deal — used on the pipeline page, the investor home, and the broker dashboard.

## Props

```ts
interface DealCardProps {
  deal: Deal;                       // required, from Zod schema
  perspective: PersonaId;           // investor | broker | lender | attorney | title
  density?: "comfortable" | "compact";  // default: comfortable
  onOpen?: (id: string) => void;
  highlighted?: boolean;            // for keyboard nav focus
}
```

## Variants

| Variant | When used | Visual |
|---|---|---|
| Comfortable | Pipeline page (broker), investor home | 240px height, full metric strip |
| Compact | Search results, list contexts | 80px height, name + status only |

## States

| State | Trigger | Render |
|---|---|---|
| Loading | `deal === undefined` | Skeleton, 240px height, no shimmer |
| Empty | N/A — never empty (always has a deal or doesn't render) | — |
| Error | `deal.error` truthy | Card border red, error icon, retry button |
| Highlighted | keyboard focus | 2px coral outline, no shadow change |

## Accessibility

- Wrapped in `<article role="article">` so screen readers announce it as a region.
- Card is keyboard-focusable (`tabindex=0`); Enter or Space invokes `onOpen`.
- Status badge has `aria-label` with full status name (badge text may be abbreviated).
- All metric values include unit in `aria-label` (e.g., "Cap rate: 7.2 percent").

## Persona considerations

- **Investor:** shows cap rate, IRR target, LTV, days-in-DD. Accent color: blue.
- **Broker:** shows status, last activity, primary contact, days-on-market. Accent: green.
- **Lender:** read-only view — same data as investor but with "VIEW ONLY" tag.
- **Attorney:** N/A (attorneys see deal-level views, not cards).
- **Title:** N/A.

## Composition

- Uses shadcn `Card`, `Badge`, `Avatar`.
- Composes with `MetricStrip`, `StatusPill`, `PersonaIndicator`.

## Mockup

See `design/mockups/deal-room/deal-card.html` — renders both densities and all 4 persona variants.

## Out of scope

- This component does NOT fetch the deal — parent provides it.
- This component does NOT handle deletion or editing.
- Compact variant does NOT show metric strip (use full deal page for full metrics).
```

## Quality checklist

Before publishing:

- [ ] Props are a TypeScript interface, not prose. Each prop has at least a comment explaining when to set it.
- [ ] Variants table has ≥2 rows. If there's only one variant, you don't need this spec.
- [ ] States section covers loading, empty, error explicitly (write "N/A" if not applicable — don't omit).
- [ ] Accessibility section has ≥3 specific items (not just "it's accessible").
- [ ] Persona considerations addresses ALL 5 personas (mark N/A where not applicable).
- [ ] Composition section names actual shadcn primitives used.
- [ ] Mockup file exists and is linked.
- [ ] Out of scope section is non-empty.

## Anti-patterns

- ❌ Specifying styling values inline ("padding: 16px") — that's the design system's job. Reference tokens.
- ❌ Treating the component like a snowflake — assume it'll have variants even if you only need one today.
- ❌ Skipping persona considerations because "it's a generic component" — if a component renders ANY user data, persona is in play.

## Related

- Agent: `designer` writes; `frontend-engineer` implements.
- Composes with: `design-system-html` (token source), `verify-ui` (validation after build).
