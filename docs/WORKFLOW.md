# Execution Workflow — BancoImo

> Adapted from the BaseSales-style orchestration prompt. Keep it proportional: small tasks stay direct.

## Default execution flow

1. Read `docs/ARCHITECTURE.md`, `docs/DECISIONS.md`, `docs/DOMAIN.md` and check `git status` first.
2. Investigate only gaps; do not re-derive known facts.
3. Classify complexity:
   - **Small / localized** → execute directly, then build + test.
   - **Multi-file or risky** → write a short task contract, implement, then run an independent review pass.
4. Preserve uncommitted user work; never overwrite files outside the agreed scope.
5. Validate with `xcodebuild ... build` and `xcodebuild ... test` (commands in `docs/ARCHITECTURE.md`).
6. Update docs only when behavior/architecture changed; record new decisions in `docs/DECISIONS.md`.

## Agent registry (on demand only)

| ID | Specialty | Scope | Limitations |
|---|---|---|---|
| `coder` | SwiftUI / domain implementation | Explicitly listed files in the task contract | No touching WIP Dashboard files unless named; no new dependencies without approval |
| `reviewer` | Independent verification | Read-only | Does not trust the executor's self-assessment; reports concrete defects |

One `coder` per exclusive file scope; no two agents modifying the same file. No agents for trivial changes.

## Task contract (non-trivial tasks)

```
task_id:            e.g. DOM-01-rent-tests
objective:          one measurable outcome
context:            docs/ and files to read
scope:              files allowed to create/modify
constraints:        preserve existing behavior, no new deps, no rewrites
dependencies:       wait for X
deliverables:       code + tests
acceptance_criteria: build passes, tests pass, specific behavior verified
priority:           high | medium | low
```

**Agent report**: status, summary, files consulted, files modified, decisions, discoveries, problems, reusable info, next recommendations. Vague "done" is not accepted without build/test evidence.

## Task lifecycle & retries

`Pending → Assigned → Running → Completed | Failed | Blocked | Needs Review`

On failure: diagnose root cause → retry only the affected step → preserve prior discoveries → cap attempts (max 2 retries before escalating to the user). No infinite loops.

## Context & memory rules

- Global knowledge: `docs/ARCHITECTURE.md`, `docs/DECISIONS.md`.
- Domain knowledge: `docs/DOMAIN.md`.
- Task context: inline in the conversation / contract; do not scatter planning files inside `BancoImo/`.
- Important facts note origin + validation date; invalidate when related code changes.

## Quality signals (lightweight)

Track only what matters for this project: build success, test pass rate, rework count, and whether decisions stayed documented. Avoid heavy metric ceremonies.
