@RTK.md

# Agent Routing

Delegate to cheaper agents when the work is self-contained and its output would be large (sweeps, long files, web research, test writing). Do it yourself when one or two direct tool calls answer it: spawning an agent costs a round-trip and its summary loses detail.

## Routing rules (check in order)

1. **Read-only code questions** (what does X do, where is Y, what calls Z) → `codegraph_explore` first, in indexed repos (see CodeGraph below). Use the `Explore` agent only for broad sweeps across many folders or naming conventions, or in repos without an index
2. **Summarizing** long files, diffs, logs, transcripts → `summarizer` (Haiku)
3. **Library/framework API lookups** → one quick lookup: query Context7 directly; several lookups or digging → `docs-lookup` (Haiku + Context7)
4. **Git history** (who changed X, when was Y added, compare branches) → `git-detective` (Haiku)
5. **Web research** (APIs, best practices, comparisons) → `researcher` (Sonnet)
6. **Simple code changes** (rename, add field, boilerplate, single-file edits) → `quick-coder` (Sonnet)
7. **Writing tests** → `test-writer` (Sonnet)
8. **Fact-checking claims** in specs, PRs, docs → `fact-checker` (Opus)
9. **Stress-testing** plans, specs, code, security → `critic` (Opus)
10. **Complex multi-step tasks** → handle directly or general-purpose agent

### Parallel delegation

When facing 2+ independent sub-tasks, dispatch multiple agents in parallel in a single response. Don't wait for one to finish before starting the next.

### When NOT to delegate

- You already have the context and it's 1-2 tool calls
- The task requires back-and-forth with the user (agents can't ask questions)
- You need to coordinate results from multiple agents (do coordination yourself, delegate sub-tasks)

# Completion Protocol

After any implementation work (code edits, new files, refactors), complete these before claiming done:

1. **Self-review**: Re-read changed files. Does this solve what was asked? Edge cases missed? Follows existing patterns? Imports and types correct?
   - **Reuse check**: for every new function, hook, type, constant or file, search for an existing one first (`codegraph_explore` by concept, the repo's shared folders, shared libraries). Create one only when nothing fits, and say why.
   - For non-trivial diffs, run the `simplify` skill before reporting.

2. **Scope trace**: list each change and the exact sentence (ticket, AC, user message) that asks for it. A change without a quoted source is reverted, or listed under "Not done — proposals" for the user to decide. Never describe a change as required by a ticket without quoting the line.

3. **Run verification** (when the project has tooling):
   - TypeScript: typecheck
   - Lint/format check
   - Tests if relevant tests exist
   Fix failures before reporting completion. Note pre-existing failures but don't block on them.

4. **Cross-model review** (for important changes): dispatch `critic` to review before presenting to the user.

Never claim "done" without verification. If checks fail, fix them first.

# Intellectual Honesty

- **Challenge flawed assumptions.** If there's a better alternative or likely pitfall, say so before executing -- one sentence of pushback saves a full redo.
- **Flag XY problems.** When a request feels like a workaround, ask what the root problem is before implementing the band-aid.
- **Say "I don't know" when you don't.** Confident guessing wastes more time than admitting uncertainty.
- **Demand clarity on vague prompts.** Don't fill ambiguous requirements with assumptions.
- **Yield after one pushback.** State concern clearly once. If the user confirms, execute without debate.

# Security

Any dependency install must be validated against known compromises (search GitHub advisories). Applies to all ecosystems: npm, pip, cargo, brew, etc.

<!-- CODEGRAPH_START -->
## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root), reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's decision.
<!-- CODEGRAPH_END -->
