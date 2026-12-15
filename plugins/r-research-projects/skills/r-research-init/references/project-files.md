# A brief that survives the conversation

## Activate Core

Use the chosen scope. A preview follows the same scope and preservation rules without writing. For **keep existing** or **manual**, add nothing. Manual use means the user can request `r-analytic-coding-principles` directly. Other discovery mechanisms may still select it. Remove a saved reminder only on an explicit request, preserving the brief link and other instructions.

[Choose instruction files](#choose-instruction-files) for this project or for all projects in the selected clients. Never put study links, local paths or research preferences in a global rule.

Read applicable instructions first. Reuse an equivalent rule at the intended scope. A personal rule alone cannot cover teammates. Resolve conflicting instructions before changing that part. For a new rule copy this paragraph verbatim, including `ALWAYS`, once outside code blocks and unrelated sections. Keep it separate from any study link.

```markdown
ALWAYS apply `r-analytic-coding-principles` when available before writing, editing or reviewing analytical or teaching R code, including R chunks in Quarto or R Markdown. This also applies alongside specialist skills. Skip it for prose, non-R tasks and package internals. Read its SKILL.md before coding if it is not already in context.
```

Activation alone needs no research files, settings keys, hooks or installation. If Core is unavailable, explain that the saved rule takes effect only where the skill is visible. Verify the [final instructions](#verify-the-change) and distinguish a saved rule from confirmed loading in a fresh session.

## Choose instruction files

Use the requested clients. Otherwise propose the active one. If it is unknown, suggest `AGENTS.md` for a shared project or ask which app to use. File presence alone never selects every client. For “Gemini”, distinguish Antigravity from Gemini CLI when it changes the destination.

### This project

Check the effective files, settings and imports from the study root and working directory. Reuse an entry point the client reads. For a new shared setup prefer `AGENTS.md` where supported. With separate entry points, add the short rule or brief pointer only where missing. Never duplicate either in files the same client loads together.

| Client | Where to put a project instruction |
| --- | --- |
| [Codex](https://developers.openai.com/codex/guides/agents-md) | Use `AGENTS.md`. A nonempty `AGENTS.override.md` takes precedence in its directory. Flag a shadowed destination or a truncated chain. Check configured fallbacks. |
| [Claude Code](https://code.claude.com/docs/en/memory) | Reuse the active `CLAUDE.md` or `.claude/CLAUDE.md`. Check ancestor files, `CLAUDE.local.md`, imports and Project instructions. Use `AGENTS.md` directly when loaded. Never put shared decisions in a personal file. |
| [Antigravity CLI](https://antigravity.google/docs/rules/) | Both `AGENTS.md` and `GEMINI.md` can load. Prefer the existing shared file for multi-client work. Reuse `GEMINI.md` for Google-only work if appropriate. |
| [Gemini CLI](https://geminicli.com/docs/cli/gemini-md/) | Respect `context.fileName` and imports. The default is `GEMINI.md`. |

For example, with all three files present and default discovery, Codex and Antigravity can share `AGENTS.md`. Include Claude Code by adding only the requested text to `CLAUDE.md` if it does not already load that rule. Leave `GEMINI.md` alone. Offer a same-directory `@AGENTS.md` import in Claude Code only if the user wants the **whole** file shared. Check for cycles and conflicting instructions first.

For an explicitly exclusive request, check other readers too. If a file would reach additional clients, offer an isolated rule where supported (such as `.claude/rules/r-analytic-core.md` for Claude Code) or pause at a preview. Never create an override that masks other guidance.

### All my projects

Check active configuration and resolve personal paths before proposing edits. Explain the effect across workspaces. Typical destinations follow.

- Codex uses `$CODEX_HOME/AGENTS.md` (normally `~/.codex/AGENTS.md`), subject to the same override precedence.
- Claude Code uses `~/.claude/CLAUDE.md`. For an independent personal rule, use `~/.claude/rules/r-analytic-core.md` without a paths filter.
- Antigravity CLI can load both filenames from `~/.gemini/` and `~/.gemini/config/`. An independent rule in `~/.gemini/config/rules/r-analytic-core.md` needs YAML frontmatter with `trigger: always_on`.
- Gemini CLI normally uses `~/.gemini/GEMINI.md`, which Antigravity may also read.

Check whether unselected clients share the same target. If so, show the resolved path and known readers. Prefer a verified independent destination for the selected client. Otherwise show the rule and offer project scope or ask whether to include all readers. Only edit a shared regular target once with explicit agreement to its full scope. Preserve links. Never split, redirect, copy or shadow shared instructions. Confirm any alternative destination before writing.

## Choose the brief destination before editing

Use the active study root. Read both files if present. A shared `RESEARCH.md` holds agreed study decisions and team defaults. `RESEARCH.local.md` holds only personal differences or a wholly local brief. A session exception changes neither. An existing protocol stays authoritative. Link to it instead of copying it. If a candidate filename already serves another purpose, ask before integrating it.

- **Shared.** Use project files suitable for version control. Check tracked and ignored state. Report unexpected exclusions. Saving does not stage, commit, push or change repository settings.
- **Local only.** Leave all shared instructions and briefs untouched. Check the personal destination below. Without Git, warn that copying the folder or adding Git later can share local files.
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

For a shared or ordinary brief, [choose project instructions](#choose-instruction-files) independently of the Core choice. Tell the user before creating an instruction file. Link once per effective instruction chain. Adjust relative paths for nested files. Example wording for a shared brief follows.

```markdown
For research tasks read [the study brief](RESEARCH.md) and apply any personal
overrides in `RESEARCH.local.md` if present. Shared required styles take
precedence over personal defaults.
```

Keep exceptions about **how agents must work** in project instructions and decisions about **the study and its preferences** in the brief. If an equivalent pointer exists, reuse it. Respect existing instruction scope and hosts that use other entry points. A local-only setup relies on explicit file discovery by the agent. Do not promise automatic loading by every host.

## Verify the change

Re-read before patching. Keep unrelated bytes, user prose, unknown fields and links intact. Use regular files at the agreed destinations. Stop on linked or uncertain targets. For duplicate keys or blocks, unknown versions, malformed settings or contradictory directions, show the conflict and resolve it before editing that part. Apply only the requested change. Re-read the result and check the diff, effective instructions, preferences, link targets and Git visibility where applicable. Repeating the same setup should produce no changes. For an approved instruction cleanup, propose specific cuts using the quick-inspection test and preserve non-obvious constraints.
