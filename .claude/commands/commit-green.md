Commit only if tests are green. This enforces the TDD discipline.

## Steps

1. Run `cd packages/drosophila_core && dart test` — if any fail, STOP and report failures
2. Run `cd packages/drosophila_flutter && flutter test` — if any fail, STOP and report failures
3. Run `dart analyze packages/drosophila_core` — if errors, STOP and report
4. If all green: stage changed files, draft a commit message, and present for approval
5. After approval: commit and update PLAN.md if applicable
