# Troubleshooting

## Contents

- Formula and checker failures
- Visual inconsistencies
- Packaging failures
- Auth and environment failures
- Import failures
- Toolchain failures

## Formula And Checker Failures

### `ColorFade(Self.Fill, -15%)` or `Self.Fill` invalid

Cause:

- Modern controls do not expose the same properties as legacy controls
- Stale runtime formulas may survive inside packaged app metadata

Actions:

- Check whether the control is modern or legacy
- Replace formulas with supported control properties such as `BasePaletteColor`, `Appearance`, and `FontColor`
- Inspect packaged JSON for stale runtime formulas and normalize them before final delivery

### `Days` is not recognized in `DateDiff`

Cause:

- Power Fx expects `TimeUnit.Days`

Fix:

```powerfx
DateDiff(Today(), SomeDate, TimeUnit.Days)
```

### Record field name not recognized on app variables

Cause:

- Global record variables initialized with plain `Blank()` can lose type information

Fix:

- Initialize with `Defaults(<table>)` when the variable will hold records of that entity type

### Checker output includes unrelated or stale findings

Cause:

- Stale `AppCheckerResult.sarif`
- Sample source files or inherited placeholder files left in the package

Fix:

- Remove inherited sample artifacts before packaging
- Rebuild the app and solution from clean source

## Visual Inconsistencies

Symptoms:

- Text cut off in small boxes
- Huge fonts inside fixed-height labels
- Controls overlap at narrower widths
- Gallery rows only work on desktop widths

Fix patterns:

- Use `AutoHeight` on labels that can wrap
- Make card height depend on the last child control
- Stack two-column forms below a breakpoint
- Increase gallery `TemplateSize` on narrow widths
- Use breakpoint-aware `X`, `Y`, `Width`, and `Height` formulas instead of fixed coordinates

## Packaging Failures

### App packages but official validate fails

Actions:

- Unpack with official PAC canvas commands and validate there
- Check for schema drift or bad source edits
- Verify only supported source files were edited

### Solution zip packs but import or checker fails

Actions:

- Verify the latest `.msapp` was copied into the solution source
- Confirm solution version was incremented
- Regenerate the deployment settings file if connection references or environment variables changed
- Check whether the flow or connector references unresolved dependencies

## Auth And Environment Failures

### Friendly environment name fails in PAC

Fix:

- Use the environment URL or environment ID

### Device code works but the profile is not reusable

Cause:

- Auth cache was stored in a throwaway container home

Fix:

- Persist PAC home on disk and mount it into Docker for later commands

### Graph consent fails while creating Teams or Planner assets

Fix:

- Use a different approved public client or a different auth path
- Ask the user to create the assets manually
- Keep the solution design independent from unverifiable Graph assumptions

## Import Failures

Common causes:

- Missing connection-reference mappings
- Missing environment-variable values
- Lower or same solution version present
- Unapproved overwrite of unmanaged customizations
- Flow connector references unresolved

Fixes:

- Review the settings file
- Increase the solution version
- Use explicit `--publish-changes` after successful import
- Verify with `pac solution list` and, if needed, re-export the live solution

## Toolchain Failures

### Host `.NET` runtime fails on macOS

Observed failure mode:

- `libhostpolicy.dylib` blocked by system policy or code-signing problems

Preferred fix:

- Run PAC and PASopa inside Docker instead of fighting the host runtime

### PASopa not found

Fix:

- Clone `microsoft/PowerApps-Tooling`
- Build it or point `POWERAPPS_TOOLING_DIR` at an existing built checkout
- Remember that PASopa is legacy; use it only when the project actually needs it
