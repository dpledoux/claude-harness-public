---
description: Copy the current ephemeral plan from ~/.claude/plans/ to the workspace plans/ folder as a dated HTML file. Optionally convert markdown→HTML. Updates plans/CLAUDE.md and feature-index.yaml if linked to a feature.
argument-hint: "<optional: slug for the saved plan, e.g., 'document-vault-mvp'>"
---

# /save-plan

You are saving the most recent plan file from the ephemeral `~/.claude/plans/` folder into the workspace's first-class `plans/` folder so it persists beyond the 24–72h TTL.

## Argument

`$ARGUMENTS` — optional slug for the saved plan. If absent, derive from the plan file's content (the H1 title) and confirm with the user.

## Steps

### 1. Find the source plan

```bash
ls -lt ~/.claude/plans/*.md 2>/dev/null | head -5
```

If multiple recent files, ask the user which one (show the H1 titles).

### 2. Determine the target path

Format: `plans/YYYY-MM-DD-{slug}.html`

- Date: today (use the actual current date from the environment).
- Slug: from `$ARGUMENTS` or derived from H1.
- If file already exists with same date+slug, suffix with `-v2` and warn.

### 3. Convert format if needed

- If source is HTML inside .md (common for plan-html skill output): copy with .html extension. Done.
- If source is pure markdown: convert to HTML using the `plan-html` skill's structural rules. Pass the markdown content through the plan-html template.
- If source is HTML already: just copy.

### 4. Save to workspace

```bash
cp "$source" "plans/$(date +%Y-%m-%d)-$slug.html"
```

### 5. Update plans/CLAUDE.md

Add the new file to the "Currently saved" list in `plans/CLAUDE.md`:

```markdown
- `YYYY-MM-DD-{slug}.html` — {one-line description from H1}
```

### 6. Update feature-index.yaml if applicable

If the plan corresponds to a specific feature being tracked:
- Ask the user: "Is this plan tied to a feature in feature-index.yaml? If yes, which one?"
- Add a `plan:` entry to that feature.

### 7. Confirm

Output:
```
Saved: plans/YYYY-MM-DD-{slug}.html
Original (ephemeral): ~/.claude/plans/{name}.md (will expire in 24–72h)
plans/CLAUDE.md updated: yes
feature-index.yaml updated: yes/no
```

Optionally: offer to open the saved file in the user's default browser via `start plans/...` on Windows.

## Why this matters

Per the team-os transcript, plan files should be first-class repo artifacts. The ephemeral `~/.claude/plans/` folder is unreliable for anything you'd want to reference in a month.
