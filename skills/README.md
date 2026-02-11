# Skills Library

Small, composable skills for Angular, .NET, and Flutter upgrade/dependency workflows.

## Index

| Skill | Description | Invoke |
|---|---|---|
| angular-upgrade | End-to-end Angular major upgrade planning, execution, and verification gates. | `skills/angular-upgrade/scripts/run.sh --dry-run` |
| angular-deps-audit | Dependency drift/security audit and CI-impact notes for Angular repos. | `skills/angular-deps-audit/scripts/run.sh --dry-run` |
| dotnet-sdk-align | Align .NET SDK version in `global.json` and verify restore/build/test impact. | `skills/dotnet-sdk-align/scripts/run.sh --dry-run` |
| dotnet-packages-upgrade | Safe NuGet upgrade workflow with restore/build/test gates. | `skills/dotnet-packages-upgrade/scripts/run.sh --dry-run` |
| flutter-upgrade | Flutter SDK upgrade workflow with migration-aware verification. | `skills/flutter-upgrade/scripts/run.sh --dry-run` |
| flutter-deps-upgrade | `pub outdated/upgrade` workflow with analysis/test gates. | `skills/flutter-deps-upgrade/scripts/run.sh --dry-run` |

## Common flags

All run scripts support:
- `--dry-run`
- `--execute`
- `--verify-only`
- `--ci`
- `--verbose`

Use `--dry-run` first, then run `--execute` only on a clean git branch.
