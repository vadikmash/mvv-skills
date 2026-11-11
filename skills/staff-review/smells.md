# Smell baseline

Part of the brief for the Standards axis. These are Fowler's code smells (_Refactoring_, ch. 3) and they apply even when a repo documents nothing.

Two rules bind the baseline:

- **The repo overrides.** Where a documented standard endorses something a smell would flag, suppress the smell.
- **Always a judgement call.** Report each as a labelled heuristic ("possible Feature Envy"), and skip anything tooling already enforces.

Each reads _what it is_ → _how to fix_:

- **Mysterious Name**: a function, variable or type whose name doesn't reveal what it does or holds. → Rename it; if no honest name comes, the design is murky.
- **Duplicated Code**: the same logic shape in more than one hunk or file of the change. → Extract the shared shape and call it from both.
- **Feature Envy**: a method that reaches into another object's data more than its own. → Move the method onto the data it envies.
- **Data Clumps**: the same few fields or parameters keep travelling together. → Bundle them into one type.
- **Primitive Obsession**: a primitive or string standing in for a domain concept. → Give the concept its own small type.
- **Repeated Switches**: the same `switch` or `if` cascade on the same type recurs. → Replace with polymorphism, or one map both sites share.
- **Shotgun Surgery**: one logical change forces scattered edits across many files. → Gather what changes together into one module.
- **Divergent Change**: one file is edited for several unrelated reasons. → Split so each module changes for one reason.
- **Speculative Generality**: abstraction, parameters or hooks for needs the spec doesn't have. → Delete it until a real need shows.
- **Message Chains**: long `a.b().c().d()` navigation the caller shouldn't depend on. → Hide the walk behind one method on the first object.
- **Middle Man**: a class or function that mostly delegates onward. → Cut it and call the real target.
- **Refused Bequest**: a subclass that ignores or overrides most of what it inherits. → Use composition.

## Output for a sub-agent

Per file or hunk: (a) each documented-standard violation, citing the standards file and the rule; (b) each baseline smell, named, with the hunk quoted. Mark which are hard violations and which are judgement calls.
