# Custom-skills

Single source of truth for this machine's custom agent skills, under git.

## Layout

```
Custom-skills/
├── .git/                      # version control (source of truth)
├── .gitignore                 # excludes .diverge/, workspaces, images
├── .gitattributes             # LF normalization
├── README.md                  # this file
├── scripts/
│   ├── deploy-skills.ps1      # master -> ~/.agents/skills (junctions, copy fallback)
│   └── check-drift.ps1        # report drift between master and deployed
├── dpf-diverge/               # a skill (master copy lives here)
├── kling-prompting/           # a skill
└── .diverge/                  # (gitignored) dpf-diverge run artifacts + deploy manifest
```

A **skill** = any immediate subdir of this repo containing a `SKILL.md`.

## The model

- **Master** = this repo. Edit skills here. This is the only place you should edit.
- **Deployed** = `~/.agents/skills/`. A *projection* of the master, produced by `deploy-skills.ps1`.
  By default each deployed skill is a **directory junction** pointing back into the master — so
  there's only one copy on disk and drift is structurally impossible. Edit master, it's instantly
  live wherever the agent follows the junction.

## Day-to-day

```powershell
# After editing a skill in the master:
git add -A; git commit -m "tweak dpf-diverge"; git push    # version + sync (once a remote is set)

# If you changed which skills exist or want to refresh projections:
powershell scripts/deploy-skills.ps1          # idempotent; skips unchanged junctions
powershell scripts/deploy-skills.ps1 -Force   # replace copies/old junctions with fresh junctions

# Check for drift (only relevant for copy-mode skills; junctions can't drift):
powershell scripts/check-drift.ps1
```

## On a new machine

```powershell
git clone <repo> Custom-skills
cd Custom-skills
powershell scripts/deploy-skills.ps1
# restart the agent so it reloads its skill list
```

## ⚠️ One thing to verify once: does the agent follow junctions?

The deploy uses junctions so there's a single copy. **Junctions resolve correctly at the
filesystem level** (verified: `LinkType=Junction`, `SKILL.md` readable through the link, idempotent
re-runs). But the agent's skill loader caches its list at session start and may or may not enumerate
junctions when scanning `~/.agents/skills/`.

**How to check (one time):**
1. After running `deploy-skills.ps1`, restart the agent / CLI.
2. Confirm both skills still appear in the `/` invocation list.

**If a skill disappears** (loader skips junctions), the fix is one command — fall back to copies:
```powershell
powershell scripts/deploy-skills.ps1 -Force   # no — that re-makes junctions
```
Instead, temporarily deploy as copies:
```powershell
# In deploy-skills.ps1, the fallback already exists; to force copy mode, delete the junctions
# and re-run (a real dir at target without -Force triggers copy mode):
Get-ChildItem $HOME\.agents\skills\dpf-diverge,$HOME\.agents\skills\kling-prompting -Force | Remove-Item -Recurse -Force
powershell scripts/deploy-skills.ps1
```
Copy-mode skills are tracked in `.diverge/deployed.manifest.json` with source hashes, so
`check-drift.ps1` will catch any later divergence — the SRE safety net from the synthesis.

## Origin

This setup is the output of a `dpf-diverge` run on its own deployment problem
(`.diverge/skills-lifecycle-20260624-1456/synthesis.md`). The design trades a tiny bit of Windows
junction friction for structural drift-elimination, with a copy+manifest fallback when junctions
aren't followed.
