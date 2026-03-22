# Flow And Connectors

## Contents

- Solution-aware flow rules
- Trigger and action design
- Connection references
- Environment variables
- Connector-specific guidance
- Import settings
- External asset rules
- Official references

## Solution-Aware Flow Rules

Default rule: create the cloud flow inside the solution or move it into the solution immediately.

Why:

- Solution-aware flows support ALM cleanly
- Connection references and environment variables participate in import/export
- The flow can be packaged and validated with the rest of the solution

If the environment supports creating apps and flows in solutions by default, use that path. Otherwise create the flow and add it into the solution without delay.

## Trigger And Action Design

Decide early:

- What event triggers the flow
- What record or payload is canonical
- What duplicate or replay behavior is acceptable
- What outputs are mandatory
- What should fail hard versus warn and continue

Good practices:

- Use scoped steps or clear action grouping
- Normalize and trim incoming values before comparisons
- Add duplicate suppression where a second run would create conflicting side effects
- Use descriptive action names
- Keep side-effecting actions late in the flow after validation and duplicate checks

## Connection References

Use connection references for solution-aware connectors.

Key rules:

- Flows use connection references for connectors in solution-aware flows.
- Canvas apps do not automatically retrofit connection references if they were added from outside a solution.
- For canvas apps, connection-reference behavior depends on the connection type and when the data source was added.

Practical guidance:

- Create the data sources while the app lives inside the solution whenever possible
- If importing an app from outside a solution, remove and re-add the data source if you need the app to bind correctly to the solution connection reference
- Generate a deployment settings file before final delivery

## Environment Variables

Use environment variables for values that vary by environment but are not themselves the authentication credential.

Typical examples:

- SharePoint site or list identifiers
- Server names
- Database names
- External endpoint URLs
- Feature flags

Do not misuse environment variables:

- Use connection references for credentials and connector bindings
- Use environment variables for location or target metadata that changes per environment

For Dataverse in the current environment:

- Native current-environment Dataverse tables usually do not require environment variables
- External-environment tables or other environment-specific data targets may require them

## Connector-Specific Guidance

### Outlook / Email

- Clarify sender identity and mailbox ownership
- Prefer explicit subject/body formatting
- Avoid hardcoding tenant-specific addresses unless the brief requires it

### Teams

- Clarify the exact Team and channel
- Prefer dedicated project channels for assessment or demo work
- If programmatic creation is needed, verify Graph consent before promising automation

### Planner

- Clarify plan ownership and bucket mapping
- Prefer a dedicated plan if task creation is part of the delivered solution

### SharePoint / SQL / external sources

- Pair environment variables with connection references appropriately
- Verify schema compatibility between source and target environments

## Import Settings

Before handoff, generate or maintain a deployment settings file that captures:

- Connection reference mappings
- Environment variable values

Common command:

```bash
scripts/power_platform_docker.sh pac solution create-settings --solution-zip output/MySolution.zip --settings-file output/MySolution.settings.json
```

Review the settings file manually before shipping. Do not assume the generated values are complete or correctly named for the user's target environment.

## External Asset Rules

If the flow touches Teams, Planner, or mailboxes:

- Keep those assets isolated from the user's unrelated production assets
- Ask before reusing an existing Team, Planner plan, or shared mailbox
- If tenant consent blocks automation, fall back to user-approved manual creation or a safer connector strategy

## Official References

- [Create a cloud flow in a solution](https://learn.microsoft.com/en-us/power-automate/create-flow-solution)
- [Use a connection reference in a solution](https://learn.microsoft.com/en-us/power-apps/maker/data-platform/create-connection-reference)
- [Use environment variables in solutions](https://learn.microsoft.com/en-us/power-apps/maker/data-platform/environmentvariables)
- [Add canvas apps and cloud flows to a solution by default](https://learn.microsoft.com/en-us/power-apps/maker/canvas-apps/add-app-solution-default)
