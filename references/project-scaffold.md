# Project Scaffold

## Contents

- Purpose
- What the scaffold creates
- How to generate a project
- Presets
- What to customize first
- Suggested first run

## Purpose

Use the scaffold when starting a new Power Platform delivery repo. It creates a clean workspace with:

- standard folders
- starter documentation
- local Docker/PAC/PASopa wrapper scripts
- deployment configuration
- output paths
- versioning helper
- import/export helper scripts

The scaffold is intended to be copied into a new repo and then evolved into the actual project, not treated as final application code.

## What The Scaffold Creates

Generated structure:

```text
new-project/
  .gitignore
  Makefile
  .power-platform/
    pac-home/
    project.env
    project.env.example
  docs/
    requirements-map.md
    validation-log.md
  config/
    powerapp-capture-plan.example.json
  output/
  powerapps_app_src/
  scripts/
    common.sh
    docker-power-platform.sh
    preflight.sh
    check_solution.sh
    relaunch_dia_live_qa.sh
    capture_live_powerapp.sh
    pack_canvas_app.sh
    validate_canvas_app.sh
    create_settings.sh
    pack_solution.sh
    import_solution.sh
    export_solution.sh
    bump_solution_version.py
  solution_src/
    src/
  tmp/
  work/
```

## How To Generate A Project

Example:

```bash
python3 scripts/scaffold_power_platform_project.py ~/Developer/Contoso-Onboarding \
  --project-name "Contoso Onboarding" \
  --preset enterprise \
  --solution-unique-name "ContosoOnboarding" \
  --publisher-prefix "cto"
```

Defaults:

- `solution-unique-name` defaults to a PascalCase variant of the project name
- `solution-friendly-name` defaults to the project name
- `publisher-name` defaults to `<project name> Publisher`
- `publisher-prefix` defaults to a short lowercase prefix, usually based on project initials
- `canvas-app-name` defaults to `<project name> App`, unless the project name already ends with `App` or `Application`

## Presets

### `assessment`

Use for:

- take-homes
- demos
- short-lived proofs of concept
- evaluator-friendly delivery

Adds:

- `docs/assessment-plan.md`
- `docs/submission-checklist.md`
- defaults that bias toward a focused unmanaged delivery

### `enterprise`

Use for:

- internal business apps
- longer-lived supported solutions
- projects that need ALM, governance, and release planning

Adds:

- `docs/alm-plan.md`
- `docs/governance-and-operations.md`
- defaults that expect stronger release and managed-package discipline

## What To Customize First

Immediately review:

- `.power-platform/project.env`
- `docs/requirements-map.md`
- `docs/validation-log.md`
- `config/powerapp-capture-plan.example.json` if live screenshot QA will matter
- preset-specific docs under `docs/`
- `scripts/import_solution.sh`
- `scripts/relaunch_dia_live_qa.sh` and `scripts/capture_live_powerapp.sh` if you will do live screenshot QA

Then place real source here:

- unpacked app source under `powerapps_app_src/`
- unpacked solution source under `solution_src/src/`

## Suggested First Run

```bash
cd /path/to/new-project
scripts/preflight.sh
cp .power-platform/project.env .power-platform/project.env.local 2>/dev/null || true
```

After that:

1. fill in the environment URL and any missing naming values
2. map requirements
3. create or unpack the app and solution source
4. tailor `config/powerapp-capture-plan.example.json` for the actual app if you will do live screenshot QA
5. set `NODE_PATH` to a `playwright-core` install if you will use the live capture runner
6. build and validate with `make validate-app` and `make pack-solution`
