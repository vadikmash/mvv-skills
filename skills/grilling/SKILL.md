---
name: grilling
description: Interview the user relentlessly about a plan, design or decision until every branch of it is settled. Use when the user says "grill me" or "grill this", or asks to have a plan or idea stress-tested, challenged or picked apart before building. Routine clarifying questions on a clear task are outside this skill.
metadata:
  attribution: "Adapted from Matt Pocock's skills (MIT). See NOTICE.md at the repository root."
---

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Before the first round, read what the user gave you, and the code or docs it touches. Whatever you can learn that way is a fact you already hold.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round, highest-impact questions first: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer. For a multiple choice, label the options A, B, C and recommend one by letter, so the user can answer "Q1 yes, Q3 B".

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one. When an answer contradicts an earlier one, point it out and ask again. When the user says "you decide", record your recommendation as the answer.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, docs), look it up: hand a lookup that takes real effort to a sub-agent where your tool has them, and do it yourself otherwise. Only the questions that depend on that fact wait for it; ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Then list every decision made and every assumption still open, and ask the user to confirm that this is the shared understanding. When the user calls a halt earlier, go straight to that list and mark what is unresolved. Act on the plan only after they confirm. To capture it as a spec, use the `write-spec` skill.
