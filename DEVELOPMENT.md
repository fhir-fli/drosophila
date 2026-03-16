# Drosophila — Development Methodology

## The Process

### 1. TDD + Spec-Driven Development

The spec and test suite are the product. The code is a byproduct that can be regenerated.

**Workflow:**
1. Pick next feature from PLAN.md
2. Read the feature spec in SPEC.md
3. Write failing tests (red) — tests are specs, be descriptive
4. Implement minimal code to pass tests (green)
5. Review diff, refactor if needed (keep tests green)
6. Commit on green
7. Update PLAN.md

### 2. Context Management

Claude's context window degrades as it fills. This is the primary failure mode to manage.

- `/clear` between unrelated tasks
- `/compact` before 50% context usage
- Start fresh sessions for code review (writer/reviewer pattern)
- Keep CLAUDE.md concise — if Claude ignores a rule, it's probably lost in noise

### 3. Phase-Gated Implementation

Don't build everything at once. Each phase must pass its tests before the next begins.

- Write tests for Phase N
- Implement Phase N
- All tests green → commit
- Move to Phase N+1

### 4. Writer/Reviewer Pattern

For non-trivial changes, use a separate Claude session to review:

1. Session A: Write the code
2. Session B (fresh context): Review with `/review`
3. Fix issues from review
4. Commit

### 5. Parallel Agent Strategy

For large changes spanning multiple files:
- Use `Task(...)` to spawn sub-agents for independent work
- Each agent gets a focused, well-defined task
- Merge results and run full test suite

## Test Principles

- **One behavior per test** — descriptive names that serve as documentation
- **No network calls** — mock HTTP clients for API tests
- **Fast execution** — entire suite should run in under 10 seconds
- **Test the matching logic exhaustively** — false verdicts are the worst failure mode

## Code Quality Checklist

Before committing any feature:
- [ ] All existing tests pass
- [ ] New tests written for new behavior
- [ ] `dart analyze` clean (no errors/warnings)
- [ ] Match verdicts include human-readable reasons
- [ ] No patient data hardcoded outside test fixtures
