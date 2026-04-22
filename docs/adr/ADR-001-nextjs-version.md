# ADR-001 — Next.js 16 instead of Next.js 14

**Status:** Accepted
**Date:** 2026-04-22
**Phase:** 0 (Dev Environment Setup)
**Decider:** agborcharles

---

## Context

The SaaS ERP Master Plan specifies Next.js 14 for the web frontend. When running `npx create-next-app@latest` during Phase 0 Step 6, the installer provisioned **Next.js 16.2.4** — the then-current stable release.

The choice to stay on 16 vs downgrade to 14 was made explicitly after weighing the tradeoffs.

## Decision

Keep Next.js 16.2.4 as the web framework. Update all Master Plan references that say "Next.js 14" to "Next.js 16+" to reflect this reality.

## Rationale

1. **Long project timeline.** This ERP is an 18–24 month build. Downgrading to 14 now to match the plan literally would mean an inevitable upgrade to 15 or 16 mid-project, consuming a full week of migration work. Starting on 16 absorbs that cost at zero-code time.
2. **Modern defaults are beneficial.**
   - Turbopack as default dev bundler — significantly faster refresh cycles.
   - React 19 as default — aligns with the broader ecosystem trajectory.
   - Async Request APIs (`cookies()`, `headers()`, `params`) — forces correct async patterns from the first line of code instead of retrofitting them later.
3. **Core stack compatibility is preserved.** Tailwind CSS, shadcn/ui, TypeScript, ESLint, and the App Router are all fully supported on Next.js 16.
4. **Tutorial lag is acceptable for a solo developer with Claude as guide.** Most public tutorials target Next.js 13/14. This project pairs with AI assistance that can bridge syntax differences. Tutorial-ecosystem lag is not a blocker.

## Consequences

### Positive

- No mid-project Next.js migration.
- Modern React 19 patterns baked in from Phase 1.
- Turbopack dev server means faster iteration.
- Aligned with current industry direction.

### Negative / Risks

- Some Next.js-integrating packages may still carry "untested on 16" warnings. Each must be verified before adoption.
- When hitting a problem not covered by current docs, resolution may require reading GitHub issues or Next.js source rather than a Stack Overflow answer.
- `shadcn/ui` components: install commands and some component APIs differ from 14-era tutorials. Claude will bridge these when we install shadcn/ui in Phase 1.
- Middleware and async patterns from Next.js 14 tutorials do not port directly. Every tutorial must be evaluated for "is this Next.js 14 or 15+?" before copying.

## Implementation Notes

- `package.json` will track Next.js major version. No implicit upgrades across major versions without a follow-up ADR.
- When adopting `shadcn/ui` in Phase 1, use its latest-compatible install path (https://ui.shadcn.com/docs/installation/next).
- OAuth library choice in Phase 1 must account for Next.js 16 async API changes in middleware.

## Related decisions

- (future) ADR-002 — Package manager: npm vs pnpm
- (future) ADR-003 — Node.js version pinning strategy

---

*Architecture Decision Records are short docs capturing why a non-obvious technical choice was made. They are versioned in `docs/adr/` and never rewritten — if a decision is reversed, a new ADR supersedes the old one.*
