---
name: git
description: This skill should be used when the user asks to "create a git branch", "merge branches", "resolve merge conflicts", "rebase", "conventional commits", "git workflow", "cherry-pick", or works with git commands. Covers Git workflows, branching strategies, conventional commits, rebase vs merge, and conflict resolution.
version: 1.0.0
user-invocable: true
category: practices
tags: [git, version-control, branching, conventional-commits, rebase]
related-skills: code-review, documentation, testing
references: references/overview.md, references/workflows.md, references/conventional-commits.md
license: MIT
---

# Git Skill

Guidance for Git workflows, branching strategies, and best practices.

## Quick Start

```bash
# Create feature branch from main
git checkout main && git pull
git checkout -b feature/user-authentication

# Make commits with conventional commits
git commit -m "feat: add user authentication"

# Push and create PR
git push -u origin feature/user-authentication
```

## When to Use

Activate this skill when:
- Creating or switching branches
- Merging or rebasing branches
- Resolving merge conflicts
- Writing commit messages
- Setting up git workflows
- User mentions "git", "branch", "merge", "rebase", "commit"

## Critical Rules

1. **Conventional commits** - Always use conventional commit format (feat/fix/docs/etc)
2. **Feature branches** - Never commit directly to main/master
3. **Pull requests** - All changes go through PRs, no direct pushes
4. **Rebase feature branches** - Rebase onto main before merging
5. **Descriptive messages** - Commit messages must explain WHY, not WHAT

## Reference Guide

### Core Concepts

| Concept | Reference | When to consult |
|---------|-----------|-----------------|
| **Overview** | [overview.md](references/overview.md) | Git fundamentals |
| **Workflows** | [workflows.md](references/workflows.md) | Branching strategies |
| **Conventional Commits** | [conventional-commits.md](references/conventional-commits.md) | Commit message format |

## Quick Reference

### Branch Management

```bash
# Create new branch
git checkout -b feature/feature-name

# Switch branch
git checkout branch-name
git switch branch-name

# List branches
git branch -a

# Delete branch (local)
git branch -d feature-name

# Delete branch (remote)
git push origin --delete feature-name

# Rename branch
git branch -m old-name new-name
git push origin -u new-name
git push origin --delete old-name
```

### Conventional Commits Format

```bash
# Format: <type>(<scope>): <description>

# Types
feat:     # New feature
fix:      # Bug fix
docs:     # Documentation only
style:    # Code style (formatting, etc)
refactor: # Code refactoring
perf:     # Performance improvement
test:     # Adding or updating tests
chore:    # Maintenance, dependencies, etc

# Examples
git commit -m "feat(auth): add JWT authentication"
git commit -m "fix(api): resolve race condition in user creation"
git commit -m "docs(readme): update installation instructions"
git commit -m "refactor(components): extract button variants"

# Breaking changes
git commit -m "feat(api)!: remove deprecated user endpoint"
git commit -m "feat!: change user ID format from int to UUID"

# Body for complex commits
git commit -m "feat(database): add user preferences table

- Add preferences table with JSON column
- Create migration for existing users
- Add factory for testing

Closes #123"
```

### Rebase vs Merge

```bash
# Rebase feature onto main (clean history)
git checkout feature-branch
git rebase main
# Resolve conflicts if any
git rebase --continue
# Force push (careful on shared branches)
git push --force-with-lease

# Merge main into feature (preserves history)
git checkout feature-branch
git merge main

# Squash commits on merge
git merge main --squash
git commit -m "feat: combine feature work"

# Interactive rebase (clean up commits)
git rebase -i HEAD~5
# Commands: pick, reword, edit, squash, drop, fixup
```

### Merge Conflict Resolution

```bash
# See conflict status
git status

# Open merge tool
git mergetool

# Manual resolution
<<<<<<< HEAD
# Current branch changes
=======
# Incoming changes
>>>>>>> feature-branch

# After resolving
git add resolved-file.txt
git commit

# Abort merge/rebase
git merge --abort
git rebase --abort
```

### Common Workflows

```bash
# Feature Branch Workflow
1. git checkout main && git pull
2. git checkout -b feature/feature-name
3. # Make changes
4. git add .
5. git commit -m "feat: description"
6. git push -u origin feature/feature-name
7. # Create PR, review, merge

# Git Flow Workflow
git checkout develop && git pull
git checkout -b feature/feature-name
# ... work ...
git checkout develop
git merge feature/feature-name
git branch -d feature/feature-name

# Release
git checkout -b release/1.0.0
# ... prepare release ...
git checkout main
git merge release/1.0.0
git tag -a v1.0.0 -m "Release 1.0.0"
git checkout develop
git merge release/1.0.0
```

### Useful Commands

```bash
# View commit history
git log --oneline --graph --all
git log --oneline -10

# View file history
git log --follow -- file.txt

# Cherry-pick commits
git cherry-pick commit-hash

# Stash changes
git stash
git stash list
git stash pop
git stash apply stash@{1}
git stash drop stash@{1}

# Undo changes
git restore file.txt           # Undo file changes
git restore --staged file.txt  # Unstage file
git reset --soft HEAD~1        # Undo commit, keep changes
git reset --hard HEAD~1        # Undo commit, discard changes

# Ignore tracked file
git rm --cached file.txt
# Add to .gitignore

# View diffs
git diff                       # Unstaged changes
git diff --staged              # Staged changes
git diff main                  # Diff with main
git diff HEAD~1                # Diff with previous commit
```

## Related Skills

- **code-review**: Reviewing code in PRs
- **documentation**: documenting changes
- **testing**: Testing before commits
