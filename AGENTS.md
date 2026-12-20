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
