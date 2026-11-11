---
name: tdd
description: Test-driven development. Use when building a feature or fixing a bug test-first, when the user mentions "red-green-refactor", or wants integration tests written with the code. Running existing tests and debugging failures are outside this skill.
metadata:
  attribution: "Adapted from Matt Pocock's skills (MIT). See NOTICE.md at the repository root."
---

# Test-Driven Development

TDD is the red → green loop. This skill is the reference that makes that loop produce tests worth keeping: what a good test is, where tests go, the anti-patterns, and the rules of the loop. Every section applies on every cycle: consult them before and during the loop, not after.

When exploring the codebase, read the project's glossary or domain docs (a `GLOSSARY.md`, where there is one) so test names and interface vocabulary match the project's language, and respect any recorded design decisions for the area you're touching.

## What a good test is

Tests verify behavior through public interfaces, not implementation details. Code can change entirely; tests shouldn't. A good test reads like a specification: "user can checkout with valid cart" tells you exactly what capability exists, and it survives refactors because it doesn't care about internal structure.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for mocking guidelines.

## Seams: where tests go

A **seam** is the public boundary you test at: the interface where you observe behavior without reaching inside. Tests live at seams, never against internals.

**Test only at agreed seams.** Before writing any test, write down the seams under test, each with a one-line note on what it catches and what it misses. You can't test everything, so settling the seams up front is how testing effort lands on the critical paths and complex logic instead of every edge case.

- **With the user present**: ask "What's the public interface, and which seams should we test?" and confirm the list with them.
- **Autonomous** (a calling skill said so, or nobody is there to ask): choose the seams yourself and record them where the caller reports, such as the PR description.

Every test sits at a seam on that list.

When the shape of that interface is itself in question (where the seam belongs, what the interface should expose), settle that first: with the user, or in autonomous mode by picking the smallest public interface that exposes the behaviour. Prefer a **deep** module: a small interface in front of a lot of behaviour, so one seam covers the most ground.

## Anti-patterns

- **Implementation-coupled**: mocks internal collaborators, tests private methods, or verifies through a side channel (querying the database instead of using the interface). The tell: the test breaks when you refactor but behavior hasn't changed.
- **Tautological**: the assertion recomputes the expected value the way the code does (`expect(add(a, b)).toBe(a + b)`, a snapshot derived by hand the same way, a constant asserted equal to itself), so it passes by construction and can never disagree with the code. Expected values must come from an independent source of truth: a known-good literal, a worked example, the spec.
- **Horizontal slicing**: writing all tests first, then all implementation. Bulk tests verify _imagined_ behavior: you test the _shape_ of things rather than user-facing behavior, the tests go insensitive to real changes, and you commit to test structure before understanding the implementation. Work in **vertical slices** instead: one test → one implementation → repeat, each test a **tracer bullet** that responds to what the last cycle taught you.

## Rules of the loop

- **Red before green.** Write the failing test first, then only enough code to pass it. Don't anticipate future tests or add speculative features. A bug fix starts with a test that reproduces the bug.
- **One slice at a time.** One seam, one test, one minimal implementation per cycle.
- **Refactoring stays out of the loop.** Restructure only once the slice is green, as its own step, re-running the tests after it. A review pass (the `staff-review` skill) flags the refactors worth making.

## Done

Every behaviour in the request has a test at an agreed seam, each new test was seen failing for the right reason before it passed, and the full suite is green.
