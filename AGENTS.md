# AGENTS.md

## Engineering principles

- Follow KISS (Keep It Simple, Stupid).
- Implement only approved requirements. Ask the owner before changing scope or making architectural decisions.
- If an activity requires an unauthorized change, stop and report it as `BLOCKED`.
- Do not modify this file without explicit owner authorization.

## Development

- Follow the gate's established conventions and local `style(7)`.
- Use the existing interfaces, source organization and build infrastructure.
- Preserve unrelated work and supported interfaces unless a change is explicitly approved.
- Do not modify upstream sources, remove upstream functionality or substitute implementations without explicit approval.
- Keep source code, build rules, installation rules, manifests and documentation consistent.

## Verification

- Verify the affected code with appropriate builds, tests and checks.
- Preserve existing build artifacts and caches until the owner authorizes their removal.
- Report actual results and outstanding verification. Never claim unperformed checks passed.

## Repository

- Do not stage, commit, push, rewrite history or perform destructive operations without explicit owner authorization.
- Do not run automatic Git garbage collection or maintenance.

## Copyright and licensing

- Every new or modified source file, including headers, scripts, Makefiles and tests, must carry a copyright notice: `Copyright (c) YEAR NAME <EMAIL>`.
- Use the current calendar year and the repository-local Git configuration values `user.name` and `user.email`. If either is missing, ask the owner. Do not modify Git configuration or invent attribution.
- Original Andromeda source code uses CDDL-1.0. Preserve existing copyright notices, attribution and applicable licenses.
- Leave unmodified third-party sources byte-identical to their verified upstream sources. Record authorized downstream modifications in reproducible patches.
- Apply copyright requirements to maintained generators and templates, not untracked generated outputs.
