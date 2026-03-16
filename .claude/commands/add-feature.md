Plan and implement a new feature using the TDD workflow.

## Input

Describe the feature you want to add as the argument to this command.

## Steps

1. **Spec first** — Write a feature specification in SPEC.md following the Given/When/Then format. Include acceptance criteria.

2. **Plan** — Add implementation tasks to PLAN.md as a new phase with checkboxes.

3. **Present the plan** — Show the spec and plan to the user for review. Do NOT proceed to code until approved.

4. **Tests first** — After approval, write failing tests that cover:
   - Happy path
   - Edge cases (missing data, malformed input)
   - Integration with existing matchers/scorers if applicable

5. **Implement** — Write minimal code to make tests pass.

6. **Verify** — Run full test suite (`dart test` in both packages). Run `dart analyze`.

7. **Update docs** — Update PLAN.md checkboxes. Update CLAUDE.md if architecture changed.

IMPORTANT: Stop after step 3 and wait for user approval before writing any code.
