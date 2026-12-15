# A brief that survives the conversation

## Activate Core

Use the chosen scope. A preview follows the same scope and preservation rules without writing. For **keep existing** or **manual**, add nothing. Manual use means the user can request `r-analytic-coding-principles` directly. Other discovery mechanisms may still select it. Remove a saved reminder only on an explicit request, preserving the brief link and other instructions.

For **this project**, propose one rule in the study root's `AGENTS.md`. For **all my projects**, establish which clients the user wants and identify their active personal instruction files. Explain that these affect other workspaces. Edit only the authorized destinations. Never put study links, local paths or research preferences in a global rule.

| Client | Personal instructions | Project discovery |
| --- | --- | --- |
| [Codex](https://developers.openai.com/codex/guides/agents-md) | `$CODEX_HOME/AGENTS.md`, normally `~/.codex/AGENTS.md` | Check for a nonempty `AGENTS.override.md` at each scope. It takes precedence there. Flag a shadowed destination or a truncated instruction chain. |
| [Claude Code](https://code.claude.com/docs/en/memory) | `~/.claude/CLAUDE.md` | A project or ancestor `CLAUDE.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md` can displace `AGENTS.md`. Check active settings and imports. If needed, offer a relative `@AGENTS.md` import from a same-directory `CLAUDE.md`. Explain that this loads the whole file. |
| [Antigravity](https://antigravity.google/docs/rules/) | Reuse an active global rules file or propose `~/.gemini/AGENTS.md` | Check both `GEMINI.md` and `AGENTS.md` for equivalent rules. |

Check the client's active configuration. For personal files, check whether other clients point to the same target, including clients outside the request. Show the resolved file and known scope. Never propose or perform link changes, copies or shadowing overrides as part of Core setup. Avoid repeated or circular imports.

**If the target is broader than requested, stop at the rule text.** Offer a project rule or ask whether to include all clients sharing the file. Only with explicit agreement to the full scope may you edit that regular file once, preserving the links. Obtain agreement before editing any alternative destination.

Read applicable instructions first. Reuse an equivalent rule at the intended scope. A personal rule alone cannot cover teammates. Resolve conflicting instructions before changing that part. For a new rule copy this paragraph verbatim, including `ALWAYS`, once outside code blocks and unrelated sections. Keep it separate from any study link.

```markdown
ALWAYS apply `r-analytic-coding-principles` when available before writing, editing or reviewing analytical or teaching R code, including R chunks in Quarto or R Markdown. This also applies alongside specialist skills. Skip it for prose, non-R tasks and package internals. Read its SKILL.md before coding if it is not already in context.
```

Activation alone needs no research files, settings keys, hooks or installation. If Core is unavailable, explain that the saved rule takes effect only where the skill is visible. Verify the [final instructions](#verify-the-change) and distinguish a saved rule from confirmed loading in a fresh session.

## Choose the brief destination before editing

Use the active study root. Read both files if present. A shared `RESEARCH.md` holds agreed study decisions and team defaults. `RESEARCH.local.md` holds only personal differences or a wholly local brief. A session exception changes neither. An existing protocol stays authoritative. Link to it instead of copying it. If a candidate filename already serves another purpose, ask before integrating it.

- **Shared.** Use project files suitable for version control. Check tracked and ignored state. Report unexpected exclusions. Saving does not stage, commit, push or change repository settings.
- **Local only.** Leave shared files including `AGENTS.md` untouched. Check the personal destination below. Without Git, warn that copying the folder or adding Git later can share local files.
- **No save.** Give the decisions in chat. Do not initialize tools, create files or edit ignore rules.

### Before saving personal preferences

1. Use a new file or a regular file owned by the study. Stop on a symlink, including a broken link or one inside the study, a hard-linked file or an uncertain destination.
2. In Git, run `git ls-files -- RESEARCH.local.md` from the study root. Require success and empty output. A tracked or staged file stays shared even if an ignore rule matches.
3. Require exit **0** from `git check-ignore -q -- RESEARCH.local.md`. Use `-v` only to diagnose rules. It can report success for a negated pattern that leaves the file visible.
4. If unprotected, offer an anchored rule relative to the repository root in the exclude file resolved by `git rev-parse --git-path info/exclude`. Get approval before changing that file. Repeat both checks before writing. If protection cannot be verified, keep a preview and explain why. [Git exclusions](https://git-scm.com/docs/gitignore) do not protect other ways of sharing the folder.

## Write for a person and for the next agent

Write the prose in the project's language. Include only decisions that would be hard to recover in a quick inspection (roughly 30 seconds). A compact example follows.

````markdown
# Workshop follow-up

## Objective
Estimate the week-six score difference between attendees and nonattendees.

## Proposed analysis
Compare responders at the same baseline score. Attendance was self-selected.
The committee needs the adjusted difference in points and its interval.

## Open decision
Confirm whether the repeat survey replaces the first response.

```research-settings-v1
table-style: tidyverse
style-policy: prefer
guidance: guided
code: show
```
````

Include hypotheses only if supplied, distinguish exploratory from prespecified choices, and omit empty sections. If the target is still open, leave it pending instead of drafting a generic analysis. Record non-obvious constraints, audience or an agreed engine rationale when consequential. Omit file inventories, standard commands, inferred intentions, credentials, personal paths, participant records and sensitive examples.

Use at most one top-level settings block per file. Use the exact opening and closing lines above and one literal `key: value` per line. Omit unspecified keys and the whole block if empty. Keep each preference in one place. Prose can explain a non-obvious reason but should not restate settings or give generic research steps. Do not execute settings or use prose matches as configuration.

| Key | Values | Effect |
| --- | --- | --- |
| `table-style` | `tidyverse`, `base`, `data.table`, `neutral` | Tabular code dialect. Neutral leaves it open |
| `style-policy` | `prefer`, `require` | Prefer by default. Write require only with a specific agreed table style |
| `guidance` | `guided`, `concise` | Explain and consult at decision points or focus on outcomes |
| `code` | `show`, `hide` | Include code in the response or keep it in the reproducible work |
| `engine` | `auto`, `memory`, `arrow`, `duckdb` | Preferred execution route, subject to feasibility |

Read personal settings over shared ones by key. A shared required style locks both style fields against personal defaults. An explicit user exception applies to its stated scope. Flag conflicts with team requirements and never rewrite the rule for a one-off request. Otherwise preserve the idiom of edited files and use preferred settings for new work. Core's optional script reviewer consumes the two style keys. Other choices guide the agent.

When resetting a table override, remove both `table-style` and `style-policy` in that file. For an explicit neutral choice keep `table-style: neutral` and drop the dependent policy. Otherwise a leftover `require` could make an inherited preference mandatory. Leave other keys and the other file alone. Check the effective style and policy after the change.

## Link the brief once

For a shared or ordinary project brief, tell the user before creating `AGENTS.md` if missing. Add a missing pointer at the correct scope independently of the Core choice. Example wording for a shared brief follows.

```markdown
For research tasks read [the study brief](RESEARCH.md) and apply any personal
overrides in `RESEARCH.local.md` if present. Shared required styles take
precedence over personal defaults.
```

Keep exceptions about **how agents must work** in `AGENTS.md` and decisions about **the study and its preferences** in the brief. If an equivalent pointer exists, reuse it. Respect existing instruction scope and hosts that use other entry points. A local-only setup relies on explicit file discovery by the agent. Do not promise automatic loading by every host.

## Verify the change

Re-read before patching. Keep unrelated bytes, user prose, unknown fields and links intact. Use regular files at the agreed destinations. Stop on linked or uncertain targets. For duplicate keys or blocks, unknown versions, malformed settings or contradictory directions, show the conflict and resolve it before editing that part. Apply only the requested change. Re-read the result and check the diff, effective instructions, preferences, link targets and Git visibility where applicable. Repeating the same setup should produce no changes. For an approved instruction cleanup, propose specific cuts using the quick-inspection test and preserve non-obvious constraints.
