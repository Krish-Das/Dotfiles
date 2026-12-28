# Commit Message Guideline

Every commit in this repo must follow the rules below. Do not deviate,
even for small or "obvious" changes.

## Format

```
<type>(<scope>): <subject>

- <body bullet>
- <body bullet>
```

- **type**: `feat`, `fix`, `refactor`, `style`, `chore`, `perf`, `docs`,
  `build`, `ci`. Pick the one that matches the actual change. Never invent
  a type (for example, use `chore`, not `config`).
- **scope**: lowercase name of the tool/app/dir the change touches
  (`hypr`, `zsh`, `tmux`, `git`, `ghostty`, `yazi`, `mango`, `fastfetch`,
  `foot`, `kitty`, `ripgrep`, ...). Omit the scope only when the change
  is genuinely repo-wide and no single scope fits.
- **subject**: imperative mood ("add", "fix", "simplify" — not "added" or
  "adds"), no trailing period. The whole header line, including
  `type(scope): `, must be **50 characters or fewer**.
- **body**: a bullet list, each line starting with `- `, imperative mood,
  no trailing period, **80 characters or fewer per line**, no line
  wrapping. Never write body text as a prose paragraph.

## When to add a body

Only add a body when the commit does **more than one distinct thing** that
the subject alone can't convey. Skip the body when:

- The change is a single, trivial edit (one setting, one file add,
  formatting-only, a typo fix).
- A bullet would just repeat the subject in different words.

Keep bodies short: 2-5 bullets, one per distinct change. If a commit needs
more than ~5 bullets to explain, it should probably be split into smaller
commits instead.

## Writing style: ASD-STE100 (Simplified Technical English)

- One idea per sentence/bullet. Short, plain sentences.
- Active voice, imperative mood ("Add a shortcut...", not "A shortcut
  is added...").
- Plain, common words. Avoid jargon, marketing language, and filler
  ("just", "simply", "various", "stuff").
- No emoji, no Markdown emphasis/backticks, no issue-tracker style
  footers (`Signed-off-by`, `Co-authored-by`, etc.) unless explicitly
  asked for.

## Examples

Good, trivial, no body needed:

```
style(hypr): format config with StyLua
```

Good, one feature, no body needed because the subject says it all:

```
feat(hypr): add Alt+Tab window switching
```

Good, multiple distinct changes, body required:

```
refactor(git): modernize settings, sign commits

- Update the name and email used for commits
- Sign commits and tags with an SSH key
- Make change history and branch lists easier to read
- Refresh shortcuts and remove old sign-in settings
```

Bad — vague type, header too long, prose body, no scope:

```
config: update various settings for the git config file and clean some stuff up

Made a bunch of changes to the git config including updating the user
info, turning on commit signing, and cleaning up some old aliases that
were no longer needed since they did not work well with the new setup.
```

## One logical change per commit

Keep commits scoped to one logical change. Do not bundle unrelated edits
across different tools/configs into a single commit just to save time —
split them so each commit's subject (and, when needed, its short body)
fully describes it.

## Hyprland keybindings

Put layout-specific keybinds in `home/.config/hypr/layouts.lua`. Put all
other keybinds in `home/.config/hypr/hyprland.lua`.

In `layouts.lua`, set the dispatcher for each layout that uses the key:

```lua
{ " + SHIFT + J", master = hl.dsp.layout("togglesplit") },
```

In `hyprland.lua`, bind a key that works in all layouts:

```lua
hl.bind(mainMod .. " + G", hl.dsp.group.toggle())
```

<!-- gitbutler-agent-setup:start -->

## Version control

- Use GitButler (`but`) for version-control inspection and write operations, including status, diffs, branching, committing, pushing, and history edits.
- Assume multiple agents may be working in this repository. Do not move, amend, squash, discard, commit, push, or otherwise modify another agent's work unless the user asks.
- For commit just/only/specific changes on a new branch (selected-change requests), use the two-command fast path from the GitButler skill: `but diff`, then `but commit -b <branch> -m "message" <id> <id>`.
- For that fast path, after the commit succeeds, stop and summarize; do not run separate branch, staging, status, or diff commands unless the commit output is missing information you need.
- Use the installed GitButler skill for command recipes and syntax before guessing flags, using `--help`, or translating Git habits directly.
- Mutation commands report their result without appending workspace status. Add `--status-after` only when the next step needs resulting workspace IDs or details; otherwise do not rerun status or diff to verify success.
- Use a dedicated GitButler branch for each agent session, unless the user asks for a different branch structure. Commit only changes that belong to that session.
- Do not push or open pull requests unless the user asks.
- Keep commit messages and pull request descriptions succinct: explain what changed, why it changed, and any important decision.

### Amend local fixes into the right commits

- For small cleanup or follow-up fixes, amend an unpublished local commit when the change clearly belongs with that commit's intent.
- Do not create tiny fixup commits unless the user asks.
- Use GitButler to move the relevant changes into the commit where they belong.
- Ask before rewriting pushed, reviewed, shared, or ambiguous history.

### Split unrelated changes into separate commits

- If one file contains unrelated changes, split them by hunk instead of committing the whole file.
- Keep tests with the behavior they verify.
- Split generated output, docs-only edits, or mechanical cleanup into separate commits when each commit remains coherent on its own.
- If the split is ambiguous, summarize the options before committing.

### Commit checkpoints after each turn

- Commit after a working checkpoint, when the requested change is complete and relevant checks have passed or been reported.
- Treat checkpoint commits as local savepoints, not final review history.
- When the user asks you to tidy the history, use GitButler to squash commits, reword commits, and move changes between commits where appropriate.
- Only tidy unpublished local history unless the user explicitly authorizes changing pushed or shared history.

<!-- gitbutler-agent-setup:end -->
