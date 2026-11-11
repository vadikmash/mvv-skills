# Visuals for a PR body

Pick the smallest view that makes the key point. Keep only the calls, files, props and states the reader needs. Usually one visual is enough.

Adapted from Matt Pocock's `pr` skill, whose menu comes from Dex Horthy's `show-me` (both MIT).

**Logic or an algorithm** as pseudocode:

```text
on(save)
  if content is unchanged
    return cached result
  write new content
  return fresh result
```

**Runtime control flow** as a call tree:

```text
submitForm
  createSession
    persistPrompt
    launchAgent
  navigateToSession
```

**UI structure** as a component tree, with the state and module boundaries that matter:

```text
<SessionPage> (apps/example/src/routes/session.tsx)
  useSessionEvents()
  <SessionToolbar>
    <RunSkillButton> (packages/ui)
```

**File responsibility or a broad refactor** as a shallow file tree:

```text
src/
├── commands/       # parses user actions
├── sessions/       # owns session state
└── transport/      # sends API requests
```

**Interaction or data flow between parts** with Mermaid, which GitHub renders:

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant Daemon
    User->>UI: choose command
    UI->>Daemon: send expanded prompt
    Daemon-->>UI: stream result
```

**What changed, when the surrounding shape already exists**, as a `diff` of any of the views above:

```diff
 submitForm
   createSession
     persistPrompt
+    expandSkillMention
     launchAgent
-  navigateToSession
+  navigateToSession
+    subscribeToEvents
```

**The whole block**, when most of it is new or the reader needs the target shape to copy:

```ts
function expandSkill(command: string): string {
  const skillName = command.slice(1);
  return `use the ${skillName} skill`;
}
```
