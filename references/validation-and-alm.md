# Validation And ALM

## Contents

- Source strategy
- Canvas app validation loop
- Solution packaging loop
- Import and export loop
- Final delivery checklist
- Official references

## Source Strategy

Prefer supported source paths:

- Current source control path: active `.pa.yaml` source model
- Legacy path: PASopa-based unpacked msapp sources used by older projects

Rules:

- Edit stable source under the app `Src` folder, not generated `.json` files inside the packaged `.msapp`
- If the repo already uses a legacy extracted format, preserve that format for the current project and validate it with official PAC tooling before shipping
- If starting fresh and the environment supports Git integration cleanly, prefer the current source model

## Canvas App Validation Loop

Use this loop for every substantial change:

1. Pack the app
2. Round-trip test the app if using PASopa
3. Officially unpack the app with `pac canvas unpack`
4. Validate with `pac canvas validate`
5. Inspect packaged formulas for known bad runtime patterns

Typical commands:

```bash
POWERAPPS_TOOLING_DIR=/path/to/PowerApps-Tooling \
scripts/power_platform_docker.sh pasopa -pack output/MyApp.msapp powerapps_app_src

POWERAPPS_TOOLING_DIR=/path/to/PowerApps-Tooling \
scripts/power_platform_docker.sh pasopa -test output/MyApp.msapp

scripts/power_platform_docker.sh pac canvas unpack --msapp output/MyApp.msapp --sources tmp/official_unpacked
scripts/power_platform_docker.sh pac canvas validate --directory tmp/official_unpacked
```

Common checks:

- `ParserErrorCount = 0`
- `BindingErrorCount = 0`
- No stale `Self.Fill`, `Self.Color`, or similar invalid modern-control formulas in packaged JSON
- No stale sample `AppCheckerResult.sarif` or unrelated source files packaged into the app

## Solution Packaging Loop

Use the unpacked solution source as the source of truth for the final zip.

Typical commands:

```bash
scripts/power_platform_docker.sh pac solution pack --zipfile output/MySolution_unmanaged.zip --folder solution_src/src --packagetype Unmanaged --allowDelete --allowWrite --clobber
scripts/power_platform_docker.sh pac solution check --path output/MySolution_unmanaged.zip --outputDirectory output/solution-check --geo UnitedStates
```

Before packing:

- Sync the latest `.msapp` into the solution's `CanvasApps/...DocumentUri.msapp`
- Increment the solution version
- Confirm deployment settings file is current

## Import And Export Loop

Import into the approved environment only after local validation succeeds.

Typical commands:

```bash
scripts/power_platform_docker.sh pac auth create --deviceCode --environment <env-id-or-url>
scripts/power_platform_docker.sh pac solution import --environment <env-url> --path output/MySolution_unmanaged.zip --settings-file output/MySolution.settings.json --publish-changes --force-overwrite --activate-plugins
scripts/power_platform_docker.sh pac solution list --environment <env-url>
scripts/power_platform_docker.sh pac solution export --environment <env-url> --name MySolution --path output/MySolution.exported.zip --managed false --overwrite
```

Import remarks:

- Use absolute environment URL or environment ID when scripting
- Publish changes on successful import
- Verify the solution version after import
- Export again if you need a final sanity check on what is now live in the environment

## Final Delivery Checklist

- Requirement matrix complete
- Canvas app clean: parser and binding errors at zero
- Solution checker reviewed and critical/high issues fixed
- Responsive layout manually reviewed
- Output artifacts present:
  - `.msapp`
  - unmanaged solution zip
  - managed zip if requested
  - deployment settings file
  - checker artifact if useful
- Import into approved environment completed or explicitly marked unverified

## Official References

- [Canvas command group](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/canvas)
- [Solution command group](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/solution)
- [Auth command group](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/auth)
- [Canvas app source files](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/power-apps-yaml)
- [PowerApps-Tooling repository](https://github.com/microsoft/PowerApps-Tooling)
