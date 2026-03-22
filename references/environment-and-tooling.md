# Environment And Tooling

## Contents

- Recommended workspace layout
- Required tools
- Preferred toolchain
- Preflight
- Authentication
- Environment selection
- External asset isolation
- Official references

## Recommended Workspace Layout

Use a predictable project structure:

```text
project/
  docs/
    requirements-map.md
  powerapps_app_src/
  solution_src/
  output/
  scripts/
  tmp/
    PowerApps-Tooling/
  .power-platform/
    pac-home/
```

Suggested usage:

- `powerapps_app_src/`: unpacked canvas app source
- `solution_src/`: unpacked solution source
- `output/`: final `.msapp`, solution zips, checker artifacts, deployment settings
- `docs/`: requirement mapping and validation notes
- `.power-platform/pac-home/`: persistent PAC auth cache when running in Docker

## Required Tools

Baseline tools:

- `docker`
- `python3`
- `git`
- `rg`
- `unzip`

Useful but optional:

- Playwright/browser automation for screenshots and UI verification
- Local PAC install if it actually works
- Official maker portals for last-mile flow/app authoring

## Preferred Toolchain

Prefer this order:

1. Official maker portals and official PAC CLI
2. PAC CLI inside Docker when the host runtime is unreliable
3. PASopa only for legacy `.msapp` workflows that still depend on unpacked msapp source

Important notes:

- Microsoft documents `.pa.yaml` as the active canvas source format. Legacy `*.fx.yaml` workflows still exist in older repos, but they are not the future path.
- Only treat files under the app `Src` folder as stable source. Do not use generated `.json` files inside `.msapp` as the long-term source of truth.
- The Microsoft `PowerApps-Tooling` repository marks PASopa as legacy. Use it only when the project already depends on it or when no better supported source path is available.

## Preflight

Run:

```bash
scripts/power_platform_preflight.sh /path/to/project
```

This should confirm:

- Docker exists and the daemon is running
- Core utilities are installed
- `PowerApps-Tooling` is present if PASopa is needed
- PAC auth profiles exist on the host if you expect to reuse them

## Authentication

Use device code authentication when:

- Running inside Docker
- Running in a headless shell
- The local browser integration is unreliable

Preferred pattern:

```bash
scripts/power_platform_docker.sh pac auth create --name MyProject --deviceCode --environment <env-id-or-url>
```

Rules:

- Prefer environment URL or environment ID instead of friendly names when scripting. Friendly names can be parsed inconsistently.
- Keep PAC auth in a project-local cache when using Docker so auth survives between commands.
- If you need Microsoft Graph for Teams or Planner asset creation, authenticate separately and expect tenant consent rules to differ from PAC auth.

## Environment Selection

Before building or importing:

- Confirm the exact target environment
- Confirm whether existing solutions may be edited
- Prefer a new solution unique name for the project
- Avoid default environments unless the user explicitly wants that

If multiple environments exist:

- Recommend the most isolated environment
- If the user chooses a shared environment, keep all work scoped to a dedicated solution and dedicated external assets

## External Asset Isolation

If the flow needs Teams, Planner, or shared mailboxes:

- Prefer dedicated Team, channel, planner plan, and mail targets for the project
- Do not reuse production operational assets by default
- If consent or Graph auth is blocked, ask the user to create the assets or approve another safe path

## Official References

- [PAC auth command group](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/auth)
- [PAC solution command group](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/solution)
- [PAC canvas command group](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/canvas)
- [Add canvas apps and cloud flows to a solution by default](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/add-app-solution-default)
- [PowerApps-Tooling repository](https://github.com/microsoft/PowerApps-Tooling)
