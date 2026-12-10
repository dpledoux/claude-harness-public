---
name: vendor-skill
description: How to vendor an external upstream skill into this repo without it rotting — keep a verbatim, SHA-pinned copy, put local changes in a sibling overlay, and refresh via a drift-check script. Use when adopting a third-party skill (e.g. Mintlify's doc-author), or on the phrases "vendor this skill", "pull in an upstream skill", "keep the vendored skill current", "why has our copy of <upstream skill> drifted". NOT for authoring a first-party skill (write it directly) or grading skill quality (use skill-auditor).
---

# vendor-skill

Adopting someone else's skill by copy-paste guarantees drift: the copy silently diverges from upstream, and our local tweaks get tangled into it so we can never cleanly re-pull. Vendor it instead — a verbatim pinned copy you never touch, a separate overlay for our deltas, and an automated drift-check that keeps it current with no standing human chore.

# Critical rules (read first)

- **Never hand-edit the vendored file.** It is a byte-for-byte copy of upstream. Every local change goes in the sibling overlay (`<name>.overlay.md`). Hand-editing the vendored file is the one thing that breaks this whole pattern (you can no longer diff or re-pull cleanly).
- **Pin + record provenance.** Each vendored file has a sidecar `<file>.provenance.json` carrying `{source, license, sha256, vendoredAt}`. The `sha256` is the pin the drift-check compares against.
- **Overlay states precedence and carries only deltas.** It opens with: *"Upstream prose is authoritative; the items below override only where they conflict."* Never re-copy upstream prose into the overlay.
- **Refresh is automated, never a chore.** `update-vendored-skill.ps1` IS the drift-check: run with no `-Apply` it reports `IN-SYNC` / `DRIFTED` (exit 3 on drift). Wire that into an existing scheduled pass (e.g. the factory heartbeat) so a `DRIFTED` result auto-opens a refresh PR. A human never has to remember to refresh.
- **License-check on adopt.** Confirm the upstream license permits vendoring; record it in provenance. Re-confirm if upstream relicenses.
- **Land refreshes via PR + CI** — never deploy a silent auto-applied refresh straight to `~/.claude`.

# Layout

```
skills/<name>/
  <name>.vendored.md                   <- verbatim upstream, SHA-pinned, NEVER hand-edited
  <name>.vendored.md.provenance.json   <- {source, license, sha256, vendoredAt}
  <name>.overlay.md                    <- our local deltas only (precedence line first)
  SKILL.md                             <- thin: "read the vendored file, then apply the overlay"
```

# Read first

| Source | Path | What to extract |
|---|---|---|
| The drift-check script | `skills/vendor-skill/update-vendored-skill.ps1` | how to check (no `-Apply`) or refresh (`-Apply`) a vendored file |
| An existing instance | the wiki `doc-author` skill (vendored Mintlify) | the layout in practice |
| Upstream license | the upstream repo's `LICENSE` | that vendoring is permitted; the SPDX id to record |

# Vendor a new skill

1. Pick the upstream **raw** URL and confirm its license.
2. `powershell -NoProfile -File skills/vendor-skill/update-vendored-skill.ps1 -UpstreamUrl <raw> -TargetPath skills/<name>/<name>.vendored.md -LicenseUrl <license-url> -Apply` — writes the verbatim copy + provenance sidecar.
3. Write `<name>.overlay.md` with only our deltas (precedence line first).
4. Write a thin `SKILL.md` that says: read the vendored file, then apply the overlay.
5. Commit all four. Never edit the vendored file by hand again.

# Refresh / drift-check (the autonomous part)

- **Check (no write):** run the script without `-Apply` → `IN-SYNC` or `DRIFTED` (exit 3 on drift).
- **Apply:** add `-Apply` → refreshes the vendored file + provenance to upstream HEAD. Land via PR + CI.
- **Wire-up (activation):** add the check to an existing scheduled pass; on `DRIFTED`, open a refresh PR automatically. That keeps every vendored skill current with **zero standing human touches**. (Wiring into the heartbeat is a separate, deliberate one-line change — do it as its own PR, not bundled with a content change.)

# Output

- **New vendor:** the four files above, committed.
- **Drift-check:** a one-line `IN-SYNC` / `DRIFTED` report (and, when wired, an auto-opened refresh PR).

# Worked example (abridged)

> **Input:** "vendor Mintlify's doc-author skill into the wiki."
> **Output:** `doc-author.vendored.md` (verbatim, sha-pinned) + `.provenance.json` (source, `Apache-2.0`, sha) + `doc-author.overlay.md` ("Upstream is authoritative; below overrides only on conflict" + our no-AI-tells house rules) + a thin `SKILL.md`. The weekly pass runs the drift-check; when Mintlify ships a new version it reports `DRIFTED` and opens a refresh PR — no manual upkeep.

# Related

- `skill-auditor` — grades skill QUALITY (the 7 Laws); this skill governs how an external skill is brought IN and kept current. Use the auditor on the resulting `SKILL.md` + overlay.
- The pattern is adapted from InsForge's `scripts/update-mintlify-skill.sh` + `doc-author/INSFORGE.md` overlay.
