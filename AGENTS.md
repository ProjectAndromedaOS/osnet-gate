# AGENTS.md

## Engineering principles

- Follow KISS (Keep It Simple, Stupid).
- Implement only explicitly approved requirements. Do not extend the scope, introduce requirements or make architectural decisions without owner approval.
- Do not introduce new mechanisms, abstractions, interfaces, configuration options, files or directories without a demonstrated need within the approved scope.
- If an activity requires an unauthorized change or decision, stop the affected work and report it as `BLOCKED`.
- Do not modify this file without explicit owner authorization.

## Development

- Follow the gate's established conventions and local `style(7)`.
- Use existing interfaces, source organization, build infrastructure and metadata conventions. Do not duplicate existing mechanisms or information.
- Preserve unrelated work and supported interfaces unless a change is explicitly approved.
- Do not modify upstream sources, remove upstream functionality or substitute implementations without explicit approval.
- Keep source code, build rules, installation rules, manifests and documentation consistent.
- Write concise, idiomatic English. Keep comments, configuration files, documentation and metadata appropriate to their purpose and intended audience.
- Document non-obvious behavior, design rationale, technical constraints and invariants. Do not restate information readily apparent from the code.
- Write comments and documentation as if the implementation had always existed in its current form. They must be self-contained and understandable without knowledge of the development conversation or previous iterations.
- Do not embed development discussions, user instructions, review feedback, implementation history, change summaries or redundant explanations in maintained files.
- Keep change history in version control and task-specific explanations in implementation reports.
- Review comments and documentation within the affected scope. Remove or rewrite obsolete, redundant or conversational content. When a comment adds no lasting technical value, omit it.

## Verification

- Write and maintain automated regression tests for all new and modified code, including shell scripts. Cover expected behavior, edge cases and failure conditions, and integrate the tests into the existing test infrastructure.
- Verify affected code with appropriate builds, tests and checks.
- Review all changes for correctness, consistency, simplicity and compliance with the approved requirements before delivery.
- Preserve existing build artifacts, caches and validation logs until the owner authorizes their removal.
- Report actual results, failures and outstanding verification. Never claim unperformed checks passed.

## Delivery and review

- Provide a complete unified patch of all changes introduced by the task, including new files, deletions, relocations, file modes and symbolic links. Distinguish task changes from pre-existing changes.
- Provide a concise implementation report and supporting verification evidence.
- Keep implementation reports and review artifacts outside the gate.
- Submit the implementation for independent quality assurance and owner acceptance. Successful verification does not constitute acceptance.

## Repository

- Do not stage, commit, push, rewrite history or perform destructive operations without explicit owner authorization.
- Do not run automatic Git garbage collection or maintenance.
- Do not modify persistent Git configuration.

## Copyright and licensing

- Every new or modified source file, including headers, scripts, Makefiles and tests, must carry a copyright notice: `Copyright (c) YEAR NAME <EMAIL>`.
- Use the current calendar year and the repository-local Git configuration values `user.name` and `user.email`. If either is missing, ask the owner. Do not invent attribution.
- Original Andromeda source code uses CDDL-1.0. Preserve existing copyright notices, attribution and applicable licenses.
- Leave unmodified third-party sources byte-identical to their verified upstream sources. Record authorized downstream modifications in reproducible patches.
- Apply copyright requirements to maintained generators and templates, not untracked generated outputs.
