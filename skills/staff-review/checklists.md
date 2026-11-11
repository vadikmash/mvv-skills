# Area checklists

"Reuse and dead code" and "Staff-level questions" apply to every diff. Apply each other section when the diff touches that area. Match the repo's own convention wherever one exists.

## Reuse and dead code

- An existing helper, component or hook already does this.
- A name that contradicts what the code does (an "update" function that removes).
- Dead code: unused imports and exports, commented-out blocks, debug flags, stale comments, resolved TODOs.

## TypeScript

- Optional (`?`) on a field that is always provided, or required on one that can be absent.
- `unknown` or `any` where a specific type exists; a caught error assumed to be an `Error`.
- `async` on a function that never awaits.
- A union or key type written by hand next to the list it mirrors. Derive it from the list so a renamed key becomes a compile error.
- `string[]` where every member must be a known id.
- A force-cast (`x as Id`) in place of narrowing with a type guard at the boundary. Check every call site.
- A discriminated `switch` without a `never` default, so a new union member fails at runtime.
- A union type resolved by sniffing a generic field name; a later member with the same field resolves wrongly. Prefer an explicit discriminator.

## Queries and data

- A `LIKE` parameter wrapped in wildcards twice.
- Values interpolated into SQL, even in internal scripts.
- Inserts in a loop where a bulk insert fits.
- A new query pattern with no supporting index.
- `SELECT *` alongside explicit columns.

## Async

- `Promise.all` (or `allSettled`) whose failures are never inspected.
- A missing `return` after an early response in a route handler.
- Blocking work on a hot path.

## Conditional writes

- Mixed presence checks in one update block (`x !== undefined` beside `if (y)`). The truthy check silently drops a write of `false`, `0` or `null`.

## Authorization and secrets

- A sensitive operation with no role or ownership check, or a check made after the data access.
- A permission added to an allowlist without an ownership check at the resolver or handler. Trace the auth chain end to end, into the downstream service.
- A webhook endpoint without signature verification, or with a shared secret nobody can rotate.
- An auth flow that reveals whether an account exists.
- Permissions broader than the code needs.
- Credentials hardcoded in workflow files.
- Personal data or secret values written to logs with long retention.
- Wildcard permissions copied from a sibling resource that this one never uses.
- A secret committed and later removed. With merge commits it stays in history; either way it needs rotating.

## Input validation

- Required parameters or body fields used before they are validated.
- External ids passed to queries untyped.
- Dates that can be null, in the future, or in the wrong format.

## Logging

- Too little context to diagnose a failure (entity ids, counts, the payload fields that matter).
- Two log lines computing "now" separately when one captured timestamp would keep them in step.
- A logger writing to stdout in a script whose stdout is the data output.

## Third-party integrations

- No retry or timeout on an external call; no handling for a non-2xx response.
- An assumption about vendor behaviour nobody has confirmed.
- No test or sandbox endpoint used outside production.

## Infrastructure as code

- Job timeouts and schedules that don't fit the workload or the lookback window.
- Environment names or resource identifiers hardcoded where they should be derived.
- Resource sizing, replica counts and ongoing cost in non-production environments.
- Ownership tags.
- A Dockerfile step removed that produced a file the runtime needs; build stages nothing targets.

## Dependency and runtime upgrades

- "The API is unchanged" claims. Check the changelog for behaviour changes (sync to async, flipped defaults, renamed options) and grep every call site of the changed behaviour.
- A green image build standing in for a runtime check of native dependencies.
- Type packages for a different major than the runtime actually deployed, in either direction.
- An open-ended engine range (`>=`) that accepts future majors.
- New pins that don't match the file's existing pin style.
- Peer-dependency warnings in the install log.
- Unrelated tuning riding along in an upgrade PR; a half-finished upgrade (runtime bumped, CI still on the old one).
- A stated reason for the upgrade that the evidence doesn't support.

## CI workflows (GitHub Actions)

- `steps.<id>.outputs` read from a different job. It must be exposed through the job's `outputs` and read via `needs`.
- `${{ ... }}` with user-influenced values interpolated into a `run:` script. Pass it through `env:`.
- An `if:` expression that doesn't parse, in a workflow PR checks never load.
- Workflows triggered only by release, dispatch or deploy events are never exercised by PR CI. Check the trigger of the PR's actual runs; when the risky change lives entirely there, ask for a pre-merge run in a non-production environment.
- `success()` swapped for `job.status == 'success'`; they diverge with `continue-on-error`.
- `npm install` where `npm ci` belongs on a deploy path.
- Cache keys that differ between jobs sharing a cache; cache paths that don't cover every lockfile in the key.
- Private registry auth without the setup step that writes the registry config.
- Upload and download artifact actions on different majors.
- Actions pinned to a branch (`@main`) and not a tag or SHA.
- Deprecated action runtimes. Check each action's own `action.yml`; the version number doesn't tell you.
- Debug-only steps, hardcoded branches or a trimmed environment matrix left in a workflow.

## Cross-PR coordination

- In a PR series or a multi-repo rollout, sibling PRs that already landed and rename, move or retype something this PR uses. Give the exact change needed.
- Conventions that drift from the sibling PRs. Cite the sibling.
- A red check caused by an unmerged dependency or a change that landed underneath. State the merge order or the exact rewrite.

## Frontend

- Loading and error states unchecked before render.
- A new prop threaded through parents when the data already lives in a context the component reads.
- A caller-specific default baked into a shared component. Make the prop required.
- Accessibility: alt text, aria attributes, heading order, duplicate button labels.
- Analytics events fired from several placements with nothing distinguishing them.
- Raw storage access where the repo has a hook for it.
- Large illustrations inlined into the bundle.

## Documentation

- A new job, service or command with no instructions for running it locally.
- A copy-and-edit sample config file where environment variables would not drift.
- A non-obvious constraint, referenced from several places, with no comment explaining why.
- `AGENTS.md` / `CLAUDE.md` still describing the pattern this PR replaces.
- A documented "adding a new X" checklist the diff doesn't complete. Cite the missed step.

## Staff-level questions

- Does this belong in this layer or service?
- Is a workaround temporary, and what removes it?
- Would a hardcoded value be cheaper as a parameter now, given a second case is already visible?
- Is the logic complex enough to need tests it doesn't have?
- Will existing consumers survive this change?
