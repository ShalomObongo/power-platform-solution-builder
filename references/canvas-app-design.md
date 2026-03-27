# Canvas App Design

## Contents

- Design principles
- App settings
- Layout rules
- Responsive patterns
- Modern control caveats
- Formula patterns
- Visual QA
- Official references

## Design Principles

Build the app like a finished internal product:

- Clear information hierarchy
- Minimal but strong visual system
- Short, task-focused copy
- Strong empty states and validation states
- Consistent spacing and naming
- No instructional clutter unless the brief explicitly requires it

Aim for:

- Professional
- Modern
- Calm
- High-contrast and readable
- Easy to scan at a glance

## App Settings

Default tablet/web baseline:

- Design width: `1366`
- Design height: `768`
- `Scale to fit = false`
- `Lock aspect ratio / Maintain aspect ratio = false`

Choose screen sizing intentionally:

- True fluid layout:
  - `Width = App.Width`
  - `Height = App.Height` or `Height = Max(App.Height, <content-bottom> + padding)`
- Minimum-safe layout:
  - `Width = Max(App.Width, App.MinScreenWidth)`
  - `Height = Max(App.Height, App.MinScreenHeight)`

Use the fluid pattern when avoiding forced horizontal scroll matters more than preserving a desktop minimum width. Use the minimum-safe pattern when the app becomes unusable below a known floor.

Tune `App.SizeBreakpoints` if the default breakpoints do not match the design.

## Layout Rules

- Prefer formulas over drag-positioned fixed geometry.
- Use containers where they make the structure clearer.
- Base size and position on `Parent.Width`, `Parent.Height`, sibling positions, or breakpoint-aware formulas.
- Avoid fixed heights for labels, summary blocks, and note areas when text can wrap.
- Use `AutoHeight` for long labels and summary bodies.
- Make card heights depend on their content.
- Make form layouts stack below a breakpoint instead of squeezing two columns into unreadable widths.

## Responsive Patterns

Use these patterns repeatedly:

### Header

- Auto-height title and subtitle
- Action buttons that stack on smaller widths
- Reduced headline size on smaller widths

### Cards

- Width switches from multi-column to single-column below a breakpoint
- Height grows from content:

```powerfx
Height = Max(148, BodyLabel.Height + 80)
```

### Two-column form

- Desktop: side-by-side inputs
- Tablet/phone: stacked inputs
- Buttons stack below a smaller breakpoint

### Detail or confirmation screen

- Labels stay fixed height
- Values use `AutoHeight`
- Card height depends on the last value or last button

### Galleries

- Increase `TemplateSize` on narrower widths
- Stack metadata and notes under the title instead of forcing a four-column row
- Keep selection affordances visible at all widths

## Modern Control Caveats

Do not assume legacy properties exist on modern controls. In particular:

- Modern buttons do not behave like legacy buttons for `Fill`
- Runtime-generated formulas like `ColorFade(Self.Fill, -15%)` can fail if the control does not expose `Fill`
- Prefer the control's supported properties such as `Appearance`, `BasePaletteColor`, and `FontColor`

When checker results show formulas referencing `Self.Fill`, `Self.Color`, or similar on modern controls, inspect the packaged app and remove or normalize those stale runtime formulas before shipping.

## Formula Patterns

Useful patterns:

### Breakpoint-driven sizing

```powerfx
Width = If(App.Width < 860, Parent.Width - 48, 160)
```

### Auto-height text

```powerfx
AutoHeight = true
Width = Parent.Width - 48
```

### Responsive card row

```powerfx
Width = If(App.Width < 1200, Parent.Width - 48, (Parent.Width - 88) / 3)
X = If(App.Width < 1200, 24, PrevCard.X + PrevCard.Width + 20)
Y = If(App.Width < 1200, PrevCard.Y + PrevCard.Height + 16, FirstCard.Y)
```

### Dynamic screen height

```powerfx
Height = Max(App.Height, LastControl.Y + LastControl.Height + 24)
```

### Correct `DateDiff` unit

Use `TimeUnit.Days`, not `Days`.

## Visual QA

Test at minimum:

- 1366x768
- 1024x768
- ~900px width
- ~768px width
- ~600px width
- ~480px width if the app must be usable there

When you need real screenshots from an imported app, read [live-visual-qa.md](live-visual-qa.md).

Look for:

- Clipped labels
- Truncated titles
- Buttons off-screen
- Buttons whose visible label disappears even though the control exists
- Overlapping cards
- Galleries with hidden metadata
- Gallery metadata that wraps into adjacent content or cuts words mid-line
- Forced horizontal scroll
- Huge fonts inside tiny boxes
- Empty-state text that wraps outside its card
- Card headings clipped at the top or bottom
- Confirmation actions or footer controls hidden below the first viewport

If possible, capture screenshots after import or in a live maker session. If authentication prevents screenshots, state that limitation explicitly and ask the user to verify specific screens.

## Official References

- [Create responsive layouts in canvas apps](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/create-responsive-layout)
- [Responsive design guidelines for canvas apps](https://learn.microsoft.com/en-us/power-apps/guidance/coding-guidelines/responsive-design-guidelines)
- [Change screen size and orientation of canvas apps](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/set-aspect-ratio-portrait-landscape)
- [Canvas command group](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/canvas)
