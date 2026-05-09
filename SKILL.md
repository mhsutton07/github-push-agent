---
name: github-push-agent
description: "Perform a secure and compliant GitHub push, suitable for autonomous agents."
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [GitHub, Git, Push, CI/CD, Security, Automation, Code Review]
    related_skills: [github-auth, github-pr-workflow, requesting-code-review]
---

# GitHub Push Agent

Performs a secure and compliant `git push` operation to GitHub, suitable for invocation by autonomous agents like Codex, Claude, or after a Fabrica pipeline. This skill incorporates best practices and security protocols to prevent accidental pushes or breaches.

## Prerequisites

-   **GitHub Authentication:** The environment must be authenticated with GitHub. This can be via:
    -   `gh CLI` (recommended for ease of use)
    -   `git` credential helper configured with a `GITHUB_TOKEN` environment variable.
-   **Working Directory:** The agent must be operating within a Git repository.

## Workflow

This skill executes a series of checks and confirmations before performing the `git push`.

### Step 1: Initial Status Check

Verify the current Git status. This ensures no uncommitted changes are present before proceeding with automated checks.

```bash
git status --porcelain
```

**If there are uncommitted changes, the agent will prompt for clarification (e.g., 'commit them', 'stash them', 'ignore and proceed').**

### Step 2: Run Pre-Push Best Practices

Execute automated checks to ensure code quality and security.

1.  **Linting & Formatting:**
    -   **Python:** `flake8 . && black . --check` (or `ruff check . --fix-only && ruff format . --check`)
    -   **JavaScript/TypeScript:** `npm run lint && npm run format` (assuming `eslint` and `prettier` scripts are defined)
    -   **General:** Adapt to project-specific linters/formatters.

2.  **Testing:**
    -   `pytest` (for Python projects)
    -   `npm test` (for Node.js projects)
    -   **General:** Use project's standard test command.

3.  **Security Scan:**
    -   **Python:** `bandit -r . -ll -f json` (basic check, parse JSON output for severity)
    -   **JavaScript/TypeScript:** `npm audit`
    -   **General:** If `semgrep` is configured, run `semgrep --config auto .`

**Pitfall:** Automated checks might fail. The agent needs to report failures and potentially attempt automated fixes or ask for human intervention.

### Step 3: Review Commit History (Optional but Recommended)

If this is a new commit or a series of recent commits, review the commit messages to ensure they are clear, concise, and follow any project-specific conventions (e.g., Conventional Commits).

```bash
git log --oneline -5 # Review last 5 commits
```

### Step 4: Confirm Target Branch and Remote Sync

Ensure the local branch is tracking the correct remote branch and is up-to-date.

```bash
git fetch origin
git status -uno # Check if local branch is behind/ahead/diverged from remote
```

**Pitfall:** If the branch is significantly diverged, a rebase or merge might be necessary. The agent should ask for guidance.

### Step 5: User Confirmation Before Push

**Crucial Security Protocol:** Explicitly ask the user for confirmation before executing the `git push`, especially to a `main` or protected branch.

```python
# Pseudo-code for agent's decision logic:
# if target_branch is 'main' or protected:
#     clarify("Are you sure you want to push to the main/protected branch after all checks?")
# else:
#     clarify("All checks passed. Proceed with git push?")
```

### Step 6: Execute Git Push

Perform the push.

```bash
git push origin <branch-name>
```

**Security Protocol:** Always use standard `git push` which relies on pre-configured credentials (e.g., `gh auth` or `GITHUB_TOKEN`). **Never embed raw credentials in the command.**

### Step 7: Post-Push Verification (Optional)

After pushing, verify the push on GitHub, such as checking the status of any triggered CI/CD pipelines.

```bash
gh run list --limit 1 # If using GitHub Actions
```

## Usage by Autonomous Agents (Codex/Claude/Fabrica)

Autonomous agents should invoke this skill, providing the necessary context (e.g., current working directory, target branch). The skill's internal logic handles the interactive `clarify` steps with the user for confirmation and issue resolution.

```yaml
# Example agent invocation (pseudo-code)
- skill_use:
    name: github-push-agent
    args:
      repository_path: "/path/to/my/repo"
      target_branch: "main"
```
