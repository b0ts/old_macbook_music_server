# Project workflow: overview

This lightweight workflow supports a project assembled mainly from existing hardware and software. A person may perform every role, work with an AI assistant, or combine both. The files are living project records, not requirements to produce a full software-development document set. For p04, resume from the latest documented checkpoint. The step numbers organize the records and do not imply a fresh installation.

## How to use it

1. Start with [the one-pager](docs/01_one_pager.md). Record goals, requirements, candidate components, sources, and unresolved decisions. Review the contents with the project owner.
2. Turn agreed needs into [the acceptance checklist](docs/02_acceptance_checklist.md). Record expected behavior and how it will be checked before building. The owner chooses acceptance thresholds.
3. Use the checklist and one-pager to [build and configure](docs/03_build_and_configuration.md), keeping detailed component records in `docs/components/`. Record observations, commands actually used, and open questions.
4. Execute the checklist and record evidence and outcomes in [test results](docs/04_test_results.md). Link every result to a test ID.
5. Use failed tests and changed needs to plan [adjustments and retests](docs/05_adjustments_and_retests.md). Update the one-pager or checklist when the expected behavior changes, then retest.
6. Once the owner accepts the result, use [operations and maintenance](docs/06_operations_and_maintenance.md) to document backups, recovery, updates, access and outstanding issues. Update it as the system changes.

Steps can overlap and repeat. Do not mark a task or test complete based only on a plan, an example, or an assistant's expectation. Preserve dates, evidence, and uncertainty.

## Handoffs and personas

| Step | Main input | Output / next input | Reusable prompt |
|---|---|---|---|
| 1. Define | Owner's needs and cited examples | One-pager → checklist | [Product guide](prompts/01_product_guide.md) |
| 2. Plan tests | One-pager and owner decisions | Acceptance checklist → build and testing | [Test planner](prompts/02_test_planner.md) |
| 3. Build | One-pager, checklist, component records | Build record → test results | [Hardware and setup guide](prompts/03_hardware_setup.md) |
| 4. Test | Checklist and build record | Test results → adjustments | [Test operator](prompts/04_test_operator.md) |
| 5. Improve | Results and owner priorities | Change record → updated build and retest | [Configuration guide](prompts/05_configuration_guide.md) |
| 6. Maintain | Accepted system, build and test records | Operations record → future maintenance | [Maintenance guide](prompts/06_maintenance_guide.md) |

To use a prompt, give its text to your chosen AI assistant along with the listed inputs and your current request. Ask it to identify missing information and propose or perform the next authorized step. A tool-capable assistant may work on the target computer only after an appropriate connection and access are in place. An ordinary chat cannot administer the machine by itself. Manual and AI-assisted approaches must produce the same evidence in the records.

## Working rules

- Separate confirmed facts, plans, assumptions, and unverified claims. Link sources directly and record the date checked. An example is inspiration, not proof of compatibility or project completion.
- The owner makes scope and risk decisions. Review consequential changes and protect access and data. Never put passwords, private keys, or tokens in repository files.
- Protect existing rips and metadata. Use a separate destination for trial output and check for duplicates before importing.
- Use [project status](docs/PROJECT_STATUS.md) as a short activity log, [component records](docs/components/) for the verified reader-facing path and basic checks, and the [exploration log](docs/EXPLORATION_LOG.md) for experiments and dead ends. Avoid duplicating full procedures in the step documents.
