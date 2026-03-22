# Requirements And Research

## Contents

- Purpose
- Inputs
- Requirement matrix
- Research rules
- Architecture decisions to lock early
- Clarification rules
- Completion gate
- Official references

## Purpose

Use this file before implementation. The goal is to translate a brief into a requirement matrix that is explicit enough to drive app design, flow behavior, solution structure, validation, and import readiness.

## Inputs

Common inputs:

- PDF brief, take-home, RFP, or screenshot set
- Existing `.msapp`, exported solution zip, or unpacked source
- Existing environment constraints
- Required integrations such as Outlook, Teams, Planner, SharePoint, Dataverse, or SQL
- Delivery requirements such as "import-ready", "no checker errors", "responsive", or "professional UI"

Produce these outputs before building:

- `docs/requirements-map.md`
- Solution architecture notes
- Named assumptions
- Validation checklist

## Requirement Matrix

Create a matrix with at least these columns:

| ID | Source | Requirement | Interpretation | Implementation | Validation | Status | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R1 | PDF p.2 | Request form must capture employee details | Form needs required fields and validation | Canvas app Request screen | Submit with valid and invalid values | Planned | |

Minimum categories to map:

- Business goal
- User roles and actors
- Data captured and data source
- Screens and navigation
- Automations and side effects
- Connectors and external dependencies
- Import-time dependencies
- Nonfunctional requirements: responsiveness, polish, accessibility, naming, governance
- Validation requirements: checker, app formulas, import, publish

## Research Rules

- Browse current official Microsoft Learn documentation for any unstable or tool-specific detail.
- Prefer official repositories for tooling behavior, especially PAC CLI and Power Apps language tooling.
- Do not rely on blogs or forum posts when the question is about support status, CLI flags, or solution behavior.
- Capture the exact doc links used in project notes when the work is high-stakes or likely to be revisited.
- When guidance changed recently, prefer the newest official page and mention that choice in notes.

Research these topics for most projects:

- Canvas app responsive layout guidance
- Canvas app source format and CLI support status
- PAC CLI auth, canvas, and solution commands
- Creating canvas apps and cloud flows in solutions
- Connection references
- Environment variables
- Flow connectors and solution-aware behavior

## Architecture Decisions To Lock Early

Decide these before building:

### Delivery model

- App-only `.msapp`
- Full unmanaged solution
- Both app and solution

If the user says "I can just import and use it," default to a solution-first approach.

### Data model

Choose one of:

- Existing Dataverse standard table
- Custom Dataverse table included in the solution
- External data source with connection references and environment variables as needed

Do not silently choose a standard table as a shortcut if the brief clearly implies a dedicated schema.

### Flow scope

Decide:

- Trigger type
- Idempotency strategy
- Connectors
- Required dedicated external assets
- Error handling and retry expectations

### Environment dependencies

List:

- Connection references
- Environment variables
- Teams or Planner assets
- Mailboxes or distribution lists
- Security role assumptions

### UX scope

Define:

- Screen inventory
- Primary actions
- Empty states
- Validation states
- Responsive breakpoints
- Accessibility expectations

## Clarification Rules

Ask the user only when the answer materially affects importability, safety, or business correctness. Good clarification targets:

- Which environment to use
- Whether existing solutions or external assets may be touched
- Whether a custom table must be created
- Which mailbox, team, or planner plan should be used
- Whether the app must work as a standalone `.msapp` or only inside a solution

Make reasonable assumptions when the risk is low, but document them in the requirement matrix.

## Completion Gate

Do not begin implementation until:

- Every explicit requirement is captured
- Every requirement has an implementation owner
- Every major assumption is documented
- Every external dependency has a plan
- Every validation step is identified

## Official References

- [Responsive canvas layout](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/create-responsive-layout)
- [Canvas app source files](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/power-apps-yaml)
- [PAC canvas commands](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/canvas)
- [PAC solution commands](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/solution)
- [PAC auth commands](https://learn.microsoft.com/en-us/power-platform/developer/cli/reference/auth)
- [Create a cloud flow in a solution](https://learn.microsoft.com/en-us/power-automate/create-flow-solution)
- [Use a connection reference in a solution](https://learn.microsoft.com/en-us/power-apps/maker/data-platform/create-connection-reference)
- [Use environment variables in solutions](https://learn.microsoft.com/en-us/power-apps/maker/data-platform/environmentvariables)
