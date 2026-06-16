# GitHub Push Agent

## Secure and Compliant Git Push for Autonomous Agents

The GitHub Push Agent is a Hermes skill designed to perform `git push` operations safely and compliantly within automated workflows. It's built for autonomous agents like Codex, Claude, or CI/CD pipelines, ensuring that pushes to GitHub repositories adhere to best practices, security protocols, and require explicit user confirmation for critical actions.

---

### Key Features

*   **Automated Pre-Push Checks:** Integrates linting, formatting, testing, and security scanning before any push.
*   **User Confirmation:** Crucial security protocol requiring explicit user confirmation, especially for pushes to `main` or protected branches.
*   **Branch Synchronization:** Ensures the local branch is up-to-date with the remote, preventing divergences.
*   **Commit History Review:** Optional step to review recent commit messages for clarity and compliance.
*   **Secure Authentication:** Relies on pre-configured GitHub authentication (e.g., `gh CLI` or `GITHUB_TOKEN`), never embedding credentials.
*   **Post-Push Verification:** Optionally checks the status of triggered CI/CD pipelines after a successful push.

### Why Use This Skill?

Traditional `git push` commands can be risky in autonomous environments. This skill mitigates those risks by:
*   Preventing accidental pushes of uncommitted changes or code that fails quality checks.
*   Enforcing security and code quality standards automatically.
*   Providing a critical human-in-the-loop confirmation step for sensitive operations.
*   Streamlining automated deployments and contributions with built-in safeguards.

---

### Related: Fabrica Autonomous Product Build

This repo also ships [`fabrica-autonomous/`](./fabrica-autonomous/README.md) — an
upgrade that turns Fabrica into a **parallel, autonomous product-building
workflow**. It pairs with `/goals` to take a goal and build a full product
end-to-end: grounded research (text **and** proactive visual/image research),
spec-driven atomized task graphs, parallel orchestration, and a verifiable
**evidence trail** for every action. When a Fabrica build is complete, it hands
off to *this* `github-push-agent` skill for the secure, confirmed push.

---

### Prerequisites

Before using the GitHub Push Agent, ensure the following are configured in your environment:

1.  **GitHub Authentication:**
    *   **Recommended:** `gh CLI` configured and authenticated.
    *   **Alternative:** `git` credential helper configured with a `GITHUB_TOKEN` environment variable.
2.  **Git Repository:** The autonomous agent must be operating within a valid Git repository.

---

### Workflow: How the Skill Operates

The GitHub Push Agent executes a meticulous series of steps to ensure a secure and compliant push:

1.  **Initial Status Check:** Verifies the current Git status. If uncommitted changes are present, the agent will prompt for clarification (e.g., commit, stash, ignore).
    ```bash
    git status --porcelain
    ```

2.  **Run Pre-Push Best Practices:** Executes automated checks to ensure code quality and security.
    *   **Linting & Formatting:** Adapts to project-specific tools (e.g., `flake8`, `black` for Python; `eslint`, `prettier` for JS/TS).
    *   **Testing:** Runs project's standard test suite (e.g., `pytest`, `npm test`).
    *   **Security Scan:** Performs basic security checks (e.g., `bandit` for Python, `npm audit` for Node.js, `semgrep` if configured).
    *   *Note: Automated check failures are reported, and the agent may attempt fixes or request intervention.*

3.  **Review Commit History (Optional):** If new or recent commits are involved, the skill can review commit messages for clarity and adherence to conventions.
    ```bash
    git log --oneline -5 # Reviews last 5 commits
    ```

4.  **Confirm Target Branch and Remote Sync:** Ensures the local branch is tracking and up-to-date with the correct remote branch.
    ```bash
    git fetch origin
    git status -uno # Checks if local branch is behind/ahead/diverged
    ```
    *   *Note: Significant divergences may require a rebase or merge, prompting agent guidance.*

5.  **User Confirmation Before Push (Crucial Security Protocol):** Explicitly asks the user for confirmation, especially when pushing to `main` or protected branches.

6.  **Execute Git Push:** Performs the `git push` using standard, credential-helper-driven authentication.
    ```bash
    git push origin <branch-name>
    ```
    *   **Security Protocol:** Never embeds raw credentials in the command.

7.  **Post-Push Verification (Optional):** After pushing, verifies the push on GitHub, such as checking the status of triggered CI/CD pipelines.
    ```bash
    gh run list --limit 1 # Example for GitHub Actions
    ```

---

### Usage by Autonomous Agents

Autonomous agents should invoke this skill, providing the necessary context such as the repository path and target branch. The skill's internal logic will handle interactive `clarify` steps with the user for confirmation and issue resolution.

```yaml
# Example agent invocation (pseudo-code for skill_use)
- skill_use:
    name: github-push-agent
    args:
      repository_path: "/path/to/my/repo"
      target_branch: "main"
```

---

### Platforms

This skill is compatible with `linux`, `macos`, and `windows` environments.

### License

This project is licensed under the MIT License.
