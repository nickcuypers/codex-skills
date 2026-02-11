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
| flutter-fix-and-verify | Daily one-command fix/format/analyze/test workflow for quick green-branch checks. | `skills/flutter-fix-and-verify/scripts/run.sh --verify-only` |
| flutter-feature-bootstrap | Scaffold a new feature module with starter folders/files/tests. | `skills/flutter-feature-bootstrap/scripts/run.sh --dry-run --feature=checkout` |
| flutter-test-focus | Prioritize changed tests first, then optional full-suite run for faster feedback. | `skills/flutter-test-focus/scripts/run.sh --dry-run` |
| flutter-release-readiness | Pre-release checks for changelog/version hygiene + analyze/test/build smoke gates. | `skills/flutter-release-readiness/scripts/run.sh --verify-only --ci` |

## Common flags

All run scripts support:
- `--dry-run`
- `--execute`
- `--verify-only`
- `--ci`
- `--verbose`

Use `--dry-run` first, then run `--execute` only on a clean git branch.
