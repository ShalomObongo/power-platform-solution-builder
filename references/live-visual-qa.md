# Live Visual QA

## Contents

- When to use this workflow
- Proven capture path
- Dead ends to avoid
- App URL discovery
- Dia relaunch and browser attach
- Capture plan structure
- Capture-plan mapping rules
- Recommended breakpoint set
- Image review checklist
- Real defects this workflow caught

## When to Use This Workflow

Use this when source review is not enough and you need real screenshots from an imported canvas app:

- before declaring a Power App responsive
- when the user reports clipping, overlap, or broken spacing
- when checker output is clean but the UI still looks wrong
- when you need evidence from the live player, not from unpacked YAML

Prefer real imported-app screenshots over guessing from formulas.

## Proven Capture Path

The reliable path on macOS was:

1. Use the user’s real authenticated Dia browser profile.
2. Relaunch Dia with remote debugging and AppleScript JavaScript enabled.
3. Attach with `playwright-core` over CDP.
4. Open the live player URL in a fresh tab inside that authenticated browser.
5. Capture the app content from `iframe#fullscreen-app-host`.
6. Scroll `#publishedCanvasContainer` inside the iframe for long screens.
7. Review the images, not just the formulas.

This was tested end-to-end against a real imported Power App and produced screenshots for representative screen types:

- landing or dashboard
- entry form
- confirmation or summary
- list or gallery
- detail or insights

at `1366`, `1024`, and `768` widths.

## Dead Ends to Avoid

These approaches were tried and were not reliable enough:

- copying Chromium profiles and expecting the Power Apps session to survive
- macOS `screencapture` for browser content in restricted environments
- assuming `pac test run` alone would solve authentication on macOS
- inspecting only unpacked `.fx.yaml` files and calling that “visual QA”

If the user is already logged into Microsoft in Dia, use that session instead of fighting a parallel browser profile.

## App URL Discovery

You need the real player URL:

```text
https://apps.powerapps.com/play/e/<environment-id>/a/<app-id>?tenantId=<tenant-id>
```

Good ways to get the pieces:

- `pac admin list`
- Dataverse query against the canvas app table to retrieve the app id
- maker portal if already authenticated

Prefer exact environment ids and tenant ids over friendly names.

## Dia Relaunch and Browser Attach

Relaunch Dia with the skill script:

```bash
/Users/shalom/.codex/skills/power-platform-solution-builder/scripts/relaunch_dia_for_powerapps.sh
```

What this does:

- kills the old Dia process
- relaunches Dia with `--remote-debugging-port=9223`
- enables `--enable-applescript-javascript`
- uses the `Default` profile unless overridden

Check that CDP is live:

```bash
curl -sf http://127.0.0.1:9223/json/version
```

If it fails, do not continue with screenshot work until the port responds.

## Capture Runner

Use the plan-driven runner:

```bash
NODE_PATH=/path/to/node_modules \
node /Users/shalom/.codex/skills/power-platform-solution-builder/scripts/powerapp_live_capture.js \
  /path/to/capture-plan.json
```

Requirements:

- `playwright-core` available through `NODE_PATH` or local resolution
- Dia already running on the configured CDP port
- a valid live player URL

The runner:

- attaches to Dia over CDP
- resizes the outer browser window so the iframe width matches the target app width
- waits for the host iframe and a ready text inside the canvas app
- executes a step sequence per width
- captures iframe screenshots
- records a `manifest.json` with width, screen, state, and scroll metrics

## Capture Plan Structure

Use a small JSON plan per app. The hard browser work stays in the script; only selectors and flow steps change.

There is a generic scaffoldable example here:

- `assets/project-template/config/powerapp-capture-plan.example.json`

Example skeleton:

```json
{
  "name": "my-solution-live-qa",
  "appUrl": "https://apps.powerapps.com/play/e/<environment-id>/a/<app-id>?tenantId=<tenant-id>",
  "readyText": "<unique visible text on the first screen>",
  "widths": [1366, 1024, 768],
  "dateOffsetDays": 5,
  "widthModes": {
    "1366": "submit",
    "1024": "readonly",
    "768": "readonly"
  },
  "sequences": {
    "submit": [
      { "type": "capture", "screen": "landing", "state": "default" },
      { "type": "click", "locator": "text", "text": "<primary CTA text>" },
      { "type": "wait", "ms": 1200 },
      { "type": "captureScrollable", "screen": "form" },
      { "type": "scroll", "position": "top", "waitMs": 400 },
      { "type": "fill", "locator": "label", "label": "<field label 1>", "value": "Codex Capture {{stamp}}" },
      { "type": "fill", "locator": "label", "label": "<field label 2>", "value": "Sample Value" },
      { "type": "click", "locator": "role", "role": "button", "nameRegex": "<date picker trigger name regex>" },
      { "type": "click", "locator": "role", "role": "button", "name": "{{dateLabel}}" },
      { "type": "evaluate", "code": "const button = document.querySelector('button.appmagic-datepicker-ok-button'); if (!button) throw new Error('datepicker confirm button not found'); button.click();" },
      { "type": "fill", "locator": "label", "label": "<email field label>", "value": "qa.{{stamp}}@example.com" },
      { "type": "fill", "locator": "label", "label": "<long-text field label>", "value": "Live screenshot QA run for responsive validation." },
      { "type": "click", "locator": "role", "role": "button", "name": "<submit button accessible name>" },
      { "type": "waitText", "text": "<confirmation headline>" },
      { "type": "captureScrollable", "screen": "confirmation" },
      { "type": "click", "locator": "role", "role": "button", "name": "<navigate to list/detail screen accessible name>" },
      { "type": "waitText", "text": "<list screen headline>" },
      { "type": "capture", "screen": "list", "state": "selected" },
      { "type": "click", "locator": "role", "role": "button", "name": "<open detail/insights accessible name>" },
      { "type": "waitText", "text": "<detail screen headline>" },
      { "type": "captureScrollable", "screen": "detail" }
    ],
    "readonly": [
      { "type": "capture", "screen": "landing", "state": "default" },
      { "type": "click", "locator": "text", "text": "<primary CTA text>" },
      { "type": "wait", "ms": 1200 },
      { "type": "captureScrollable", "screen": "form" },
      { "type": "click", "locator": "role", "role": "button", "name": "<return-home accessible name>" },
      { "type": "waitText", "text": "<unique visible text on the first screen>" },
      { "type": "click", "locator": "role", "role": "button", "name": "<open list/detail screen accessible name>" },
      { "type": "waitText", "text": "<list screen headline>" },
      { "type": "click", "locator": "label", "label": "<row select accessible label>", "first": true },
      { "type": "capture", "screen": "list", "state": "selected" },
      { "type": "click", "locator": "role", "role": "button", "name": "<open detail/insights accessible name>" },
      { "type": "waitText", "text": "<detail screen headline>" },
      { "type": "captureScrollable", "screen": "detail" }
    ]
  }
}
```

Use the first width for flows that must create a confirmation screen. Keep later widths read-only where possible to avoid unnecessary email, Teams, or Planner side effects.

Prefer accessible button names over visible text when screens remain mounted in the DOM. Hidden screens can leave duplicate text matches behind.

## Capture-Plan Mapping Rules

Map the plan to the actual app before running anything:

- `readyText`: a unique phrase that proves the first screen finished rendering
- `screen`: your own file label for the screenshot set, not a required Power Apps concept
- `state`: your own file label such as `default`, `top`, `bottom`, `selected`, or `error`
- `submit` sequence: only for the width where you intentionally allow record creation or flow side effects
- `readonly` sequence: navigation-only path for the remaining widths
- `label` locators: preferred for form fields
- `role` locators with accessible names: preferred for buttons when visible text is duplicated across hidden screens
- `evaluate`: use only for controls the accessibility tree does not expose cleanly, such as some date picker confirm buttons

Do not reuse example screen names like `landing`, `form`, `list`, or `detail` unless they actually fit the app. They are naming conventions for artifacts, not required architecture.

## Recommended Breakpoint Set

At minimum test:

- `1366`
- `1024`
- `768`

Then add:

- `600`
- `480`

when the app claims to be usable on narrower layouts.

The runner adjusts outer browser chrome separately; think in terms of target app width, not raw browser window width.

## Image Review Checklist

Review each screenshot with these checks:

- Is every visible button label present, or is a control rendering blank text?
- Are any titles or subtitles cut off at the top or bottom?
- Do card heights actually contain their body text?
- Does gallery metadata wrap cleanly, or does it crash into adjacent content?
- Are note blocks readable without words being cut mid-line?
- Is the selected state obvious but not visually ugly?
- Does any screen require scrolling for content that should fit at that breakpoint?
- Is the live player showing an environment banner or toast that hides critical content?

In the Codex desktop app, use `view_image` on the generated files instead of relying only on terminal logs.

## Real Defects This Workflow Caught

This workflow surfaced defect classes that formula review alone did not make obvious:

- visible button labels disappearing even though the control exists
- card headings clipped at the top or bottom
- gallery metadata overflowing and truncating words on wider layouts
- action areas sitting below the initial viewport unless the screen is captured in a scrolled state

Treat this as proof that live screenshot review is a release gate for responsive Power Apps work.
