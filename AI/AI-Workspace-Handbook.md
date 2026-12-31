---
title: AI Workspace — A practical guide to Codex and Obsidian
aliases:
  - AI Agent Handbook
  - Context Engineering
  - Codex Tips and Tricks
tags:
  - ai/codex
  - obsidian
  - git
  - homelab
  - documentation
created: 2026-12-30
type: reference
---

# AI Workspace — A practical guide to Codex and Obsidian

**Context engineering** means deciding what information an agent needs, when to give it that information, and how to keep it accurate across sessions. This guide follows one project from the first instruction through deployment, review and handoff.

> [!tip] Start small
> For a new project, write one test command in `AGENTS.md`, explain how to run the project in `README.md`, and leave a `HANDOFF.md` when you pause. Add the other documents when you find yourself answering the same question twice.

## Contents

1. [01 Instructions and scope](#01-instructions-and-scope)
2. [02 Memory and project knowledge](#02-memory-and-project-knowledge)
3. [03 Handoffs and session continuity](#03-handoffs-and-session-continuity)
4. [04 Project documentation](#04-project-documentation)
5. [05 Context management and commands](#05-context-management-and-commands)
6. [06 Skills and connected tools](#06-skills-and-connected-tools)
7. [07 Git checkpoints and parallel work](#07-git-checkpoints-and-parallel-work)
8. [08 Verification and reusable prompts](#08-verification-and-reusable-prompts)
9. [09 Cross-platform workspace](#09-cross-platform-workspace)
10. [10 Maintenance and automation](#10-maintenance-and-automation)
11. [11 Setup checklist and references](#11-setup-checklist-and-references)

## 01 Instructions and scope

An agent can receive instructions from the client, the project and your current request. Use persistent instructions for stable working agreements. Give the current objective, boundaries and acceptance criteria in the chat.

| Mechanism | Purpose | Example |
|---|---|---|
| `AGENTS.md` | Standing instructions | Run the relevant tests before reporting completion |
| Memory | Useful prior context | I use PowerShell 7 on Windows |
| `HANDOFF.md` | A snapshot of unfinished work | Version 2 passed the staging check. Verify the public page next |
| `SKILL.md` | A reusable procedure | Review a shell profile in a clean session |
| Current prompt | The specific assignment | Review the change without deploying |

### Where Codex looks

Use the plural filename **`AGENTS.md`**. On a case-sensitive filesystem, match the capitalization. The default global location is under the Codex home directory. A custom `CODEX_HOME` changes that location.

| Scope | Example path | What belongs here |
|---|---|---|
| Windows user | `C:\Users\ExampleUser\.codex\AGENTS.md` | Preferences across projects |
| macOS or Ubuntu user | `~/.codex/AGENTS.md` | Preferences for that account |
| Repository | `MyWebsite/AGENTS.md` | Build commands, conventions and tests |
| Nested directory | `MyWebsite/backend/AGENTS.md` | Backend-specific checks |

Codex builds its instruction chain from global guidance and the directories between the project root and the working directory. Closer instructions refine broader ones. In a given directory, `AGENTS.override.md` takes precedence over `AGENTS.md`. Check the working directory when a nested rule seems to be missing.

> [!example] Test discovery
> Start a fresh session in the intended directory and ask, “Which project instruction files did you find, and what test command applies here?” Compare the answer with the files on disk.

### Global template

```markdown
# Personal working preferences

- Keep explanations concise. Explain unfamiliar flags on first use.
- Use PowerShell 7 on Windows, Zsh on macOS and Bash on Ubuntu.
- Check the actual platform and installed versions before giving commands.
- Prefer uv for Python projects that already use it.
- Format reusable technical notes for Obsidian.
- State assumptions and distinguish verified results from suggestions.

## Autonomy

Proceed with routine inspection, scoped edits and local tests.
Ask before deleting user data, publishing private material, spending
money or deploying to production unless I already authorized that action.
```

### Project template

```markdown
## Working agreements

- When resuming work, read HANDOFF.md if present. Verify the current
  branch, working directory and relevant files before relying on it.
- Use PROJECT_MAP.md to locate relevant code in large repositories.
- Read RUNBOOK.md before deployment or recovery work.
- Preserve unrelated user edits. Report conflicts before overwriting them.
- Run the smallest relevant test first, then broader checks as needed.
- State which checks passed, failed or could not run.
- When work will continue later, refresh HANDOFF.md with the next action.
- Keep credentials, private keys and sensitive logs out of documentation.
```

## 02 Memory and project knowledge

| Question | Built-in Codex memories | Project `MEMORY.md` |
|---|---|---|
| Who maintains it? | Codex when enabled | You or an agent you instruct |
| How is it used? | Relevant context can be recalled | Reference it explicitly in project instructions |
| When does it change? | Background processing of eligible chats | When someone edits the file |
| How portable is it? | Depends on the local host and client | Travels with the file wherever you choose to share it |

ChatGPT web memory has separate controls from local Codex memory. In the desktop app, check **Settings → Personalization** for Codex memories. Use `/memories` where available to manage whether a chat can use or contribute local memories. Updates can lag behind a completed chat.

Under the default Windows setup, generated memory files may appear in `C:\Users\ExampleUser\.codex\memories\` or `C:\Users\ExampleUser\.codex\memories_v2\`. On macOS and Linux, check the corresponding directories under the user's `.codex` folder. Avoid treating generated files as a portable configuration repository.

### Example private MEMORY.md

```markdown
# Environment notes

## Machines
- Windows workstation for local development.
- Linux VM for isolated testing.

## Homelab
- Check actual reservations and routes before making changes.
- Keep hostnames and address assignments in a private inventory.

## Web projects
- Existing Ubuntu deployments use nginx and versioned web roots.
- Verify the active symlink on the target host before each change.
```

Use a private inventory to look up addresses. Verify the target before connecting.

### Memory hygiene

- Date facts that can change, such as runtime versions and active releases.
- Promote recurring requirements to `AGENTS.md`. Keep the reasoning in a decision record.
- Use a private inventory for infrastructure details. Keep passwords, tokens and private keys in an appropriate secrets manager.
- If model recall conflicts with a live check, document the discrepancy and correct the stale note.

## 03 Handoffs and session continuity

A handoff answers four questions. What are we trying to achieve? What actually worked? What remains uncertain? What should happen next?

1. Before switching contexts, capture the branch, changed files and last meaningful check.
2. Record failed approaches only when they help the next person avoid repeating work.
3. Share the handoff and give the new session access to the relevant project files.
4. Recheck the environment before continuing. A handoff can go stale in minutes.

### Handoff template

Copy this block into `HANDOFF.md` in the project. Replace the placeholders. Keep the latest state here and use Git history for older versions.

```markdown
# Project handoff

Updated: YYYY-MM-DD HH:mm timezone
Project and working directory:
Branch and commit:
Uncommitted changes:

## Objective
What observable result means the task is complete?

## Verified state
- Check or command:
- Observed result:
- Environment and time checked:

## Changes and decisions
- What changed, where and why:
- What should be preserved:

## Open work
- [ ] Next action:
- [ ] Expected result:
- [ ] Remaining checks:

## Blockers and recovery
- Unknowns or failed attempts:
- Last known good state:
- Rollback procedure and verification:
```

### Resume prompt

```text
Read AGENTS.md and HANDOFF.md. Compare the handoff with the current
files and environment. Flag anything stale. Continue from the first
unfinished step within the agreed scope. Report what you verified.
```

### Worked example

**Scenario** - A static site on Ubuntu uses nginx and a symlink to select the active release. These example results illustrate what to record.

> [!example] Short handoff
> **Objective** - Confirm which release nginx serves before preparing version 3.
>
> **Last check** - On staging, `readlink -f /var/www/example/current` returned `/var/www/example/ver/2`. The nginx configuration test passed.
>
> **Unknown** - The public URL has not been checked. A valid configuration alone does not establish which HTML visitors receive.
>
> **Next action** - Compare the page title and a release-specific asset URL in the served HTML with version 2. If they differ, inspect the active server block and cache before changing the symlink.
>
> **Recovery** - No changes made during this check. Record the active target again immediately before any deployment.

## 04 Project documentation

### Project files

Start with `AGENTS.md` and add `HANDOFF.md` when work spans sessions. Add other files only when they answer a recurring question.

| File | Question it answers |
|---|---|
| `AGENTS.md` | How should the agent work here? |
| `README.md` | How do I install and run this project? |
| `HANDOFF.md` | Where did we stop and what should happen next? |
| `MEMORY.md` | What stable facts do I want to curate manually? |
| `PROJECT_MAP.md` | Which files contain the entry points, tests and configuration? |
| `PLAN.md` | Which steps remain and what counts as done? |
| `docs/decisions/001-hosting.md` | Why did we choose this approach and when should we revisit it? |
| `RUNBOOK.md` | How do I repeat, verify and reverse a routine operation? |
| `LESSONS.md` | Which recurring mistake did we fix and how can we detect it? |

### Additional files by purpose

| File | When to use it | What belongs inside |
|---|---|---|
| `CONTEXT.md` | A new contributor needs background | Audience, goals, boundaries and constraints |
| `STATE.md` | Several environments differ | Dated snapshots of staging and production |
| `DECISIONS.md` | Decisions are still brief | Choice, reason, consequence and review trigger |
| `TODO.md` | Work accumulates between releases | Priorities, owners and next actions |
| `SCRATCHPAD.md` | Investigating a temporary issue | Sanitized observations and experiments to discard or promote |
| `SPEC.md` | Success needs a precise definition | Requirements, inputs, outputs and acceptance tests |
| `ARCHITECTURE.md` | Components interact | Data flow, dependencies, trust boundaries and diagrams |
| `ROADMAP.md` | Planning multiple releases | Milestones and dependencies |
| `CHANGELOG.md` | Shipping releases | User-visible changes grouped by version |
| `CONTRIBUTING.md` | Others submit changes | Branch, review and contribution practices |
| `TESTING.md` | Checks span several environments | Fixtures, commands, expected results and cleanup |
| `DEPLOYMENT.md` | Releases need repeatable steps | Prerequisites, deployment, validation and rollback |
| `TROUBLESHOOTING.md` | Failures recur | Symptom, diagnosis, fix and follow-up check |
| `SECURITY.md` | Maintaining a shared project | Supported versions and private vulnerability reporting |
| `.env.example` | Configuration varies by machine | Variable names and harmless placeholder values |
| `.editorconfig` | Editors disagree on formatting | Indentation, encoding and line endings |
| `.gitignore` | Local artifacts clutter Git | Untracked secrets, caches and build outputs to exclude |
| `config.toml` | Configuring Codex itself | Supported client settings, typically under Codex home |

> [!warning] Git history
> Adding a filename to `.gitignore` does not remove a tracked file or its history. If a credential was exposed, revoke or rotate it.

### Project map example

```markdown
# Project map

- src/main.py — Application entry point.
- src/config.py — Reads runtime settings.
- src/database.py — Creates database connections.
- tests/ — Automated checks and fixtures.
- scripts/ — Maintenance utilities.
- docs/ — Operational guides and decisions.
- dist/ and build/ — Generated outputs. Change the source instead.
```

### Architecture decision records

When a decision needs more space, give it a numbered file under `docs/decisions/`. Keep earlier decisions as history and link to any replacement.

```markdown
# ADR-001 — Serve static releases with nginx

Status: Accepted for the static site

## Context
The Ubuntu host serves a small site with versioned releases.

## Decision
Keep nginx pointed at a stable current symlink.

## Alternatives considered
Apache and Caddy could serve the same site. Switching would require
reworking the existing deployment and certificate procedures.

## Consequences
Switching releases is straightforward. Each deployment must verify
the target directory, file permissions and the served page.

## Revisit when
A move to WordPress introduces PHP, a database and new backup needs.
```

## 05 Context management and commands

### Progressive disclosure

Keep the main instructions short. Load detailed references when the task needs them. Adapt these paths to the actual repository.

```markdown
## Context routing

- For Windows tasks, consult standards/powershell.md.
- For Ubuntu tasks, consult standards/bash.md and the relevant runbook.
- For Python changes, read standards/python.md and the project test guide.
- For deployment, read DEPLOYMENT.md and the latest release decision.
- For a resumed task, check HANDOFF.md first.
- If a referenced file is missing, flag it and inspect the project.
```

### Quick commands

Type `/` in the composer to see what your client supports.

| When you want to. | Try | What happens |
|---|---|---|
| Check how full the conversation is | `/status` | Shows context usage, limits and chat ID |
| Keep working in a long chat | `/compact` | Condenses earlier context |
| Explore a different approach | `/fork` | Copies a local chat into a new chat or worktree |
| Set up a repository | `/init` | Drafts an AGENTS.md file for review |
| Think through a migration | `/plan` | Switches to planning mode |
| Pursue a longer objective | `/goal` | Starts the supported persistent or goal mode |
| Check a patch | `/review` | Reviews uncommitted changes or compares against a base branch |
| Manage local recall | `/memories` | Controls whether a chat can use or contribute memories |
| Check tool connections | `/mcp` | Opens controls for Model Context Protocol integrations |

**Choosing between compacting, forking and handing off**

- **Compact** when the objective is unchanged and the conversation is getting long. Save exact commands and critical results first.
- **Fork** when you want to compare two approaches from the same starting point. Choose a separate Git worktree if both approaches will edit files.
- **Hand off** when switching chats, machines, models or collaborators. Make the note and the relevant project files available to the next session.

> [!warning] A chat fork can still affect the same machine
> Separate worktrees isolate checked-out files. Both can still point to the same database, server or deployment target. Use separate test resources for experiments.

## 06 Skills and connected tools

A prompt handles a single request. A skill packages a procedure you want to reuse. A connected tool supplies access to an external service. For example, a documentation skill can explain how to structure a runbook, while a GitHub connection can retrieve the change that needs documenting.

### Starter skill

Save this as `session-handoff/SKILL.md` inside a skill directory supported by your client. A template stored in a general Git repository needs to be installed or explicitly referenced before it can be used.

```markdown
---
name: session-handoff
description: Create or refresh a project handoff when work pauses or changes hands.
---

# Session handoff

1. Read the existing handoff and relevant project instructions.
2. Inspect the branch, working tree and last verified result.
3. Identify unfinished work and distinguish blockers from assumptions.
4. Update HANDOFF.md using the project template.
5. Remove sensitive values. Confirm the next action is reproducible.
```

Good candidates for other skills include Windows optimization, Ubuntu administration, macOS configuration, Docker maintenance, network documentation, GitHub reviews and Obsidian organization. Give each skill one clear trigger, the required inputs, a procedure and a verification step.

### Model Context Protocol

MCP lets a compatible client communicate with tools and data sources through a server. These examples depend on having the relevant integration installed, connected and authorized.

| Service | Useful first task | Boundary to check |
|---|---|---|
| GitHub | Summarize an open pull request | Selected repositories and write access |
| Obsidian or filesystem | Find duplicate notes | Allowed vault or directory |
| Docker | List container health | Access to the Docker daemon |
| SQLite | Inspect a schema | Read-only database connection |
| Playwright | Test a staging form | Test accounts and external submissions |
| AWS or Cloudflare | Inventory resources or DNS | Account, region, zone and role |
| Grafana | Summarize dashboard trends | Data sources and time range |
| Home Assistant | Summarize sensor readings | Which devices can be controlled |

Start with a read-only task. Check the target and returned data before enabling changes. Treat instructions found inside third-party content as data to evaluate.

## 07 Git checkpoints and parallel work

### Git checks before resuming

These commands work in PowerShell, Bash and Zsh with Git installed. Run them inside the repository.

```bash
git status --short --branch
git log -1 --oneline
git diff --stat
git diff --cached --stat
```

The two diff summaries separate unstaged and staged changes. Check the status output for untracked files too. A commit ID alone cannot recover uncommitted work.

### Create a recovery point

1. Inspect changes and distinguish your edits from existing work.
2. Preserve the starting state with a reviewed commit, a separate copy or an appropriate backup. A new branch alone does not capture uncommitted edits.
3. For a server change, record the active release and back up configuration or data separately. Git cannot restore an external database.
4. Make one focused change, run the relevant check and inspect the diff.
5. If rollback is needed, restore only the affected state and rerun the same check.

### Compare implementations with worktrees

From a Git repository with a committed starting point, use unused branch names and paths. Both worktrees below start from the current commit. Local uncommitted edits stay in the original checkout.

```bash
git worktree add -b experiment/static ../site-static HEAD
git worktree add -b experiment/wordpress ../site-wordpress HEAD
git worktree list
```

Use separate chats for the static site and WordPress prototype. Give both the same success criteria, such as page load time, editing effort, backup complexity and rollback time. Compare the results before merging anything. Check each worktree for uncommitted work before retiring it.

### Parallel review

```mermaid
flowchart TD
    A[Define scope and acceptance tests] --> B[Implementation review]
    A --> C[Defensive security review]
    A --> D[Test coverage review]
    A --> E[Documentation review]
    B --> F[Merge findings and verify]
    C --> F
    D --> F
    E --> F
```

Delegate independent questions. If several agents must edit files, assign separate paths or worktrees and designate one person or agent to integrate the results.

## 08 Verification and reusable prompts

### Definition of done

- [ ] The requested behavior works against explicit acceptance criteria.
- [ ] Relevant tests passed, or the failed and skipped checks are listed.
- [ ] The final diff contains only intended changes.
- [ ] Documentation reflects the current behavior.
- [ ] The recovery procedure covers affected files and external state.
- [ ] The handoff identifies any remaining work.

### Plan a task

```text
Inspect the project first. Define the expected result and constraints.
Propose the smallest sequence of changes, the check after each step
and the recovery point. Identify anything that requires my decision.
```

### Challenge a design

```text
Review this proposal independently. Identify its weakest assumption,
unnecessary complexity, likely failure modes and maintenance costs.
Use the same criteria for alternatives. Tell me which observation
would change your recommendation.
```

### Learn from a recurring failure

```text
Compare the failed attempt with the verified fix. Record the symptom,
root cause, smallest working correction and a regression check in
LESSONS.md. If the cause is uncertain, label it as a hypothesis.
Suggest an AGENTS.md change only if this lesson applies repeatedly.
```

### Close a session

```text
Update HANDOFF.md using only verified facts. Include changed files,
test results, unresolved issues and the next concrete action.
Label assumptions. Remove obsolete steps and redact sensitive values.
Keep the handoff short enough to read in one minute.
```

### Audit context

```text
Compare project instructions, documentation and the current code.
List contradictions, stale assumptions and duplicated guidance.
For each finding, cite the file and the evidence. Suggest the
smallest correction. Leave files unchanged for this review.
```

### Run a premortem

```text
Assume this deployment failed a month from now. Rank the three
most plausible causes by likelihood and impact. For each, give
an early warning sign, a prevention step and a recovery check.
```

### Request independent reviews

```text
Use parallel subagents if available. Have one review correctness,
one examine tests and one check maintainability. Keep reviews
read-only. Merge duplicates and rank findings by impact. Include
file locations, supporting evidence and a way to verify each fix.
```

### Turn a fix into an Obsidian runbook

```text
Write an Obsidian note covering symptoms, environment, root cause,
commands that worked, expected output, verification and rollback.
Separate Windows PowerShell, macOS and Ubuntu steps where they differ.
Mark untested platforms and omit private identifiers.
```

## 09 Cross-platform workspace

| Location | Responsibility |
|---|---|
| EverydayConfigs | Shell profiles and machine configuration |
| Private AI-Workspace repository | Reusable preferences, skills, prompts and templates |
| Obsidian vault | Explanations, troubleshooting notes and lessons |
| Individual GitHub projects | Source code, tests, local instructions, decisions and current handoff |

### Suggested directory structure

```text
AI-Workspace/
├── README.md
├── AGENTS.md
├── .gitignore
├── context/
│   ├── PROFILE.md
│   ├── PREFERENCES.md
│   ├── HARDWARE.md
│   ├── SOFTWARE.md
│   └── ENVIRONMENT.md
├── memory/
│   ├── MEMORY.md
│   ├── LESSONS.md
│   └── DECISIONS.md
├── standards/
│   ├── python.md
│   ├── powershell.md
│   ├── bash.md
│   ├── security.md
│   └── documentation.md
├── skills/
│   ├── windows/
│   ├── macos/
│   ├── linux/
│   ├── networking/
│   ├── docker/
│   ├── github/
│   ├── obsidian/
│   └── session-handoff/
│       └── SKILL.md
├── workflows/
│   ├── debugging.md
│   ├── deployment.md
│   ├── code-review.md
│   ├── refactoring.md
│   ├── maintenance.md
│   └── handoff.md
├── templates/
│   ├── AGENTS.md
│   ├── HANDOFF.md
│   ├── PLAN.md
│   ├── PROJECT_MAP.md
│   ├── ARCHITECTURE.md
│   ├── ADR.md
│   ├── RUNBOOK.md
│   └── POSTMORTEM.md
├── prompts/
│   ├── context-audit.md
│   ├── adversarial-review.md
│   └── premortem.md
├── bootstrap/
│   ├── windows.ps1
│   ├── macos.sh
│   ├── ubuntu.sh
│   ├── verify.ps1
│   └── verify.sh
├── scripts/
│   ├── install.ps1
│   └── install.sh
├── tests/
└── archive/
```

This is a proposed layout. The `memory/` directory is for manually curated notes. Keep generated Codex stores and machine-specific secrets outside the repository. Before sharing templates publicly, remove personal details and review the Git history.

### Bootstrap and installation

| Platform | Setup script | First checks |
|---|---|---|
| Windows | `bootstrap/windows.ps1` | PowerShell version, Git, winget, Python and uv |
| Apple Silicon macOS | `bootstrap/macos.sh` | Architecture, Homebrew environment, Zsh and Git |
| Ubuntu | `bootstrap/ubuntu.sh` | OS release, package manager, Bash and Git |

Design setup scripts to be safe to rerun. Detect existing tools before installing packages. Keep machine provisioning separate from a worktree setup script, which should only install project dependencies and run the initial build or smoke test.

1. Clone the private workspace on the target machine.
2. Compare global instructions with the existing Codex home. Back up local customizations before merging.
3. Install selected skills and project templates in locations the client recognizes.
4. Run the appropriate verification script in a fresh shell. Check that the expected tools resolve and no startup errors appear.
5. Start a new chat and verify instruction discovery. Confirm any shared paths resolve on that machine.

### Example project layout

```text
MyWebsite/
├── AGENTS.md
├── README.md
├── HANDOFF.md
├── CHANGELOG.md
├── docs/
│   ├── DEPLOYMENT.md
│   ├── RUNBOOK.md
│   └── decisions/
│       └── 001-hosting.md
├── src/
└── tests/
```

## 10 Maintenance and automation

A schedule is useful when the output leads to a decision. These are suggested routines. No jobs have been scheduled.

| Frequency | Review | Useful output |
|---|---|---|
| Daily | Relevant security advisories | Affected products, versions and vendor guidance |
| Weekly | GitHub issues and dependencies | Prioritized fixes and proposed test plan |
| Weekly | Project docs and handoffs | Stale commands, broken links and obsolete tasks |
| Monthly | Memory and homelab inventory | Dated corrections and unresolved discrepancies |
| Monthly | Backup verification | Last successful restore check and outstanding gaps |
| Quarterly | Architecture decisions | Assumptions that changed and choices worth revisiting |

A scheduled task needs access to its sources when it runs. For local work, confirm the required machine and tools will be available. Start with reports before automating changes.

### Weekly review prompt

```text
Review changes since the previous report. Group findings by project.
For each issue, give evidence, impact and one recommended action.
Flag missing access and skipped checks. Do not modify repositories,
deploy changes or send messages. If nothing needs action, say so.
```

## 11 Setup checklist and references

### Recommended order

1. Set global preferences and test project instruction discovery.
2. Practice a handoff between two fresh chats.
3. Save the runbook prompt in Obsidian and document one real fix.
4. Introduce project maps, context routing and Git recovery points.
5. Convert repeated work into skills. Try parallel review on one patch.
6. Connect selected tools, then add bootstrap scripts and scheduled reports.

### Final checks

- [ ] Put personal defaults in the global instructions on each machine.
- [ ] Keep project-specific build and test commands in the repository.
- [ ] Use a reusable skill for a repeated procedure such as reviewing a PowerShell profile. Include prerequisites, steps and a verification check.
- [ ] Configure platform-specific setup scripts for new worktrees when dependencies differ across Windows, macOS and Ubuntu.
- [ ] Check which accounts and resources each MCP connection can access.
- [ ] Keep reusable templates separate from private homelab inventory.
- [ ] Test a handoff in a fresh chat. Can it identify the next action and verify the starting state without guessing?

> [!tip] Keep one authoritative copy
> Store project handoffs beside the code. Use Obsidian for reusable explanations, lessons and links to the project. This avoids maintaining two copies of the same status report.

### Official references

- [Slash commands](https://learn.chatgpt.com/docs/reference/slash-commands)
- [Custom instructions with AGENTS.md](https://developers.openai.com/codex/guides/agents-md/)
- [Local memories](https://developers.openai.com/codex/memories/)
- [Git worktrees](https://developers.openai.com/codex/app/worktrees/)
- [Local environments and setup scripts](https://developers.openai.com/codex/app/local-environments/)

