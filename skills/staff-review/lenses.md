# Correctness lenses

The brief for the Correctness axis. Paste it whole into a sub-agent's prompt.

Mechanical problems (type errors, lint, unused imports, formatting) belong to tooling. Hunt real defects.

## Method

1. **Enumerate** every changed unit: each file, and within it each added or changed function, exported symbol, test case, and config or schema entry.
2. **Tag** each unit with the lenses that apply to it. Every unit gets Logic.
3. **Apply** unit by unit. For each tagged lens, trace the real values, nullability, operands and callers, opening the surrounding code to confirm. Resolve every tagged lens (a finding, or clear) before moving to the next unit.
4. **Sweep** at the end: for each lens that produced nothing, confirm it was actually applied somewhere it should have been.

Report a low-confidence finding as a question. A large diff gets the same coverage as a small one.

## Lenses

- **Logic**: each changed branch, loop, condition and computation at its edges: off-by-one, inverted condition, wrong variable, unhandled case. For any value rendered into text or a log, check whether it can be null at that point and print `null` / `undefined` / `None`. For anything user-facing, walk the unhappy visitors: not signed in, the resource missing, a redirect that can loop.
- **Replacement parity**: when a library call is swapped for a native one (or one library for another), trace each input to its source. The old call may have tolerated null, supplied a default, or returned a different shape (an array where the new one returns an object).
- **Error handling**: does a catch, fallback or default swallow a signal the caller relied on? Does a broad catch collapse distinct failures (timeout, auth, validation) into one, hiding retryable from fatal? Is a swallowed error logged with identifiers? When code claims to keep a raw upstream payload, check it stores the bytes as received; parse-then-reserialise loses the payload exactly when parsing fails.
- **Boundary**: for each limit (API maximum, page or batch size, ordering, concurrency) try empty, single, maximum and null. An empty collection passed to an `IN` query or bulk API often matches everything, errors, or silently does nothing. For numeric thresholds and ranges, also try NaN, infinity and an inverted range.
- **Measurement**: for a computed duration, rate, delta or percentage, check operand order and sign, the units, and that both endpoints are the ones the name claims.
- **Types and invariants**: can an illegal state still be represented? Check enums, schemas, validators, state transitions. A symbol used only as a type should be a type-only import, or it drags in a runtime dependency.
- **Module resolution**: does any import or path alias resolve a runtime value to a declaration-only file? The type checker is satisfied and the value is undefined at runtime.
- **Tests**: was logic changed with no matching test, or a bug fixed with no regression test? For each new or changed test: does every assertion match what the code really produces (open the code and compare the literal text); does the body perform everything its name claims; would it fail against the old code?
- **Config and rollout**: does the code honour documented special values (an intentionally empty setting that means a distinct mode)? Is a flag documented as dormant already wired to the new path? Can this code run before something it depends on is live (a migration, another service, a flag) during a rolling deploy or in a worker that skips that step?
- **URLs and paths**: wherever a URL or path is assembled, check the slash boundary and that every caller and consumer agrees on the same full path, especially after a normaliser (base URL, router base, `path.join`) was removed.
- **Security**: trace each input to auth, permission, tenant and secret handling. Are checks made before data access? Does a new grant on a base role spread through role inheritance? Are secrets or personal data written to logs?
- **Concurrency**: are shared reads and writes, caches and async ordering safe under interleaving and retries? Keys derived from the clock or from unordered collections collide. A cache filled once from a value that may be absent at first read pins the empty value forever.
- **API contract**: does a changed signature, response shape, query or schema break an existing caller or consumer?
- **Data integrity**: multi-step writes without a transaction, missing unique constraints, migrations unsafe under load.
- **Performance and resources**: N+1 queries, unbounded fetches, repeated work, a shared hook or client that fires one request per caller. Handles (responses, connections, files) acquired in a loop or retry must be released on every path, the error path included.
- **Observability**: will a production failure in this code be diagnosable from what it logs (identifiers, counts, the error itself)? Watch for output that depends on the iteration order of an unordered collection (batch contents, error strings, payloads), and for a raw collection dumped into a log or message where a sorted, joined string belongs.

## Output for a sub-agent

Findings only, each as `file:line`, lens, severity, one-sentence defect, the scenario that breaks. Edit nothing.
