# ADR-003 — Phase 0 Dev Environment: Complete

**Status:** Accepted
**Date:** 2026-04-22
**Phase:** 0 (Dev Environment Setup) — CLOSING
**Decider:** agborcharles

---

## Context

Phase 0 of the SaaS ERP Master Plan covers dev environment setup. Plan allocated ~12 hours; actual time invested was approximately 15–20 hours spread across multiple sessions. The overrun came from environment cleanup (existing Node 25, existing Python, PATH bloat, missing OneDrive-adjacent PowerShell profile) rather than from the tool installs themselves.

This ADR closes out Phase 0 and records what is in place.

## Decision

Phase 0 is complete. The development environment is ready for Phase 1 work.

## What's in place — inventory

### Language runtimes + package managers

- `pyenv-win` managing **Python 3.12.10**, pinned via `.python-version`
- `nvm-windows` managing **Node 22.11.0 LTS** (pinned via `.nvmrc`), with Node 25.4.0 coexisting for an unrelated Expo project
- `pip-tools` compiling `requirements.in` → `requirements.txt` with `--generate-hashes --allow-unsafe`
- `npm` 10.9 (ships with Node 22 LTS) managing frontend deps with `package-lock.json`

### Frameworks installed and verified

- **Django 5.1.15** + **DRF 3.17.1** + **Celery 5.6.3** + **Channels 4.1**
- **Next.js 16.2.4** + **React 19.2.4** + **TypeScript 5** + **Tailwind 3**
- `drf-spectacular`, `django-allauth`, `djangorestframework-simplejwt` (ready to wire up in Phase 1)

### Data stores

- **PostgreSQL 16.9** with scoped `saas_erp_user` (Create DB only, not Superuser)
- `saas_erp_dev` + `saas_erp_test` databases, both owned by `saas_erp_user`
- **Memurai** (Redis for Windows) as Celery broker + cache, verified with Python `redis` client

### DevSecOps Layer 1 (secrets) — verified operational

- `git-secrets` with AWS patterns registered globally
- `detect-secrets` with audited `.secrets.baseline`
- `pre-commit` framework with 14 hooks wired into `.git/hooks/pre-commit`
- `gitleaks` as second independent scanner
- `.env` / `.env.*` gitignored, `!.env.example` explicitly un-ignored
- **Deliberate failure test passed**: a fake AWS key in the documented AWS example format was rejected by `detect-secrets` at commit time

### DevSecOps Layer 2 (SAST) — installed, ready

- `bandit` for Python SAST
- `ruff` for Python lint + format (auto-fix on save in VS Code)
- `eslint` for JS/TS lint via project-local install
- `mypy` with `django-stubs` and `djangorestframework-stubs`

### Developer experience

- VS Code workspace `.vscode/settings.json` and `.vscode/extensions.json` committed
- PowerShell profile `$PROFILE` with `use-node` wrapper (handles Windows filesystem cache delay after `nvm use`) and `cdp` auto-activate function
- Helper scripts in `scripts/`: `compile-deps.ps1`, `install-deps.ps1`, `setup-db.sql`
- Git configured with `init.defaultBranch=main`, `pull.rebase=false`, `core.autocrlf=input`, GitHub no-reply commit email

### Repository on GitHub

- https://github.com/agborcharles/saas-erp (private)
- Single initial commit: "Initial commit: Phase 0 dev environment setup"
- 39 files, 4,723 insertions
- All pre-commit hooks passed before commit was accepted

### Governance artifacts

- ADR-001: Next.js 16 deviation from Master Plan's Next.js 14
- ADR-002: Android Studio installation deferred to whenever Phase 1+ mobile work first needs it
- ADR-003: this document

## Rationale

Building the development environment with DevSecOps controls in place before writing a single line of application code means:

1. It is structurally impossible to leak a credential into Git history without deliberately bypassing every scanner.
2. Every line of Python and TypeScript written from this point forward is linted, formatted, and security-scanned on every commit.
3. Dependencies are reproducible via hashed lockfiles — `pip-sync` on a new machine produces the identical venv.
4. Architectural decisions are documented in ADRs that live alongside the code, versioned with the project.

## Deviations from Master Plan

| Plan said                                | Actual                                  | Rationale                                                    |
| ---------------------------------------- | --------------------------------------- | ------------------------------------------------------------ |
| Next.js 14                               | Next.js 16.2.4                          | ADR-001 — avoids mid-project migration                       |
| pnpm                                     | npm                                     | Developer familiarity; ecosystem stability on three runtimes |
| Android Studio + Expo in Phase 0         | Deferred                                | ADR-002 — install when first native module requires it       |
| Elasticsearch in Phase 0                 | Not installed                           | Not needed until Phase 3+; confirmed by user                 |
| `CLAUDE.md` / `AGENTS.md` in `frontend/` | Created by default by `create-next-app` | Leave in place; customize in Phase 1                         |

## Lessons captured during Phase 0

1. **Verify what you think happened actually happened.** `pip-sync` without arguments silently uninstalled all dev dependencies until verification commands caught it.
2. **Read error messages for their actual content, not their tone.** `git secrets --help` returning "documentation file not found" looks alarming but actually proves the command is installed.
3. **Configuration lives in layers.** When a config change doesn't take effect, ask which layer you changed vs which layer you're reading from (registry vs process memory for PATH, filesystem vs shell cache for `nvm use`).
4. **Dangerous defaults deserve wrapper scripts.** `pip-sync` (default: uninstall unlisted packages) is wrapped by `install-deps.ps1`. Same pattern will apply to future destructive commands.
5. **Placeholder values in `.env.example` should look obviously fake.** A real-password-shaped placeholder creates ambiguity that undermines the point of templates.
6. **Never paste secrets — real or fake — into chat.** The discipline is what matters, not the specific value.
7. **Deviations from plans are fine if documented.** ADRs turn "I don't remember why" into "read ADR-007" in eight months.

## What's NOT in place yet (Phase 1 work)

- Django project structure (`django-admin startproject config .` and app creation)
- Multi-tenancy middleware
- Google OAuth credentials and wiring
- JWT token endpoints
- Any application model, serializer, or view
- Next.js app shell (the current scaffold is the `create-next-app` default)
- React Native mobile project (Phase 1 creates this)
- GitHub Actions CI pipeline
- Branch protection rules on `main`

## Next action

Begin Phase 1, Week 3–7, Module 1: Django project skeleton with modular app structure and settings split (dev / test / production).

---
