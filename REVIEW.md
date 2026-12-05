# REVIEW.md — JaclynPortfolio review rules

Used by the code-reviewer bot and any human reviewer, on top of `AGENTS.md`.

## How to report

- Every finding: severity, `file:line`, what is wrong, why it matters, and a
  concrete fix. A finding without a file and line is dropped.
- Only **P0** and **P1** block a merge. P2/P3 are advice.
- Empty, unreadable or binary-only diff: say "nothing to review", don't invent
  findings.
- On a re-review, list which earlier findings are fixed, still open, or
  disputed.

## Severities

| Level | Meaning |
|---|---|
| **P0** | Broken or unsafe if merged: build fails, site or a page would not load, a secret is committed, a security header/CSP change that would block the site's own scripts, fonts or media. |
| **P1** | Must fix before merge: a rule below is broken, visible change nobody asked for, missing validation evidence, new lint errors in touched files. |
| **P2** | Should fix: maintainability, accessibility gaps, unclear names, missing `Heads-up for Jaclyn:` note for a possible visible side effect. |
| **P3** | Nit: style or wording that doesn't change behaviour. |

## Repo-specific rules

**P0**
- Secrets or credentials anywhere in the diff (`.env*`, service-account JSON,
  `ghp_`/`AIza`/private keys), including in workflow files or PR text.
- A change to `.github/workflows/*` that exposes a secret to code from the PR
  (e.g. running `npm ci`/`npm run …` of PR code in a job that has the Firebase
  service-account secret), or a third-party action not pinned to a full commit
  SHA.
- `npm run build` fails on the PR head.
- `firebase.json` CSP that doesn't allow a host the built site actually uses
  (scripts, Typekit fonts/CSS, the Cloud Storage media bucket, Google
  Analytics).

**P1**
- **Visual change without Jaclyn's ask**: wording, colours, fonts, spacing,
  layout, image/video choice, crop, order or size changed when the PR/card
  doesn't say she asked for it.
- **New tracker, analytics call, third-party script, embed, font host or form**
  without Elliot's OK noted on the PR.
- **Media over budget**: any single file > 25 MB, or > 100 MB of new media in
  the PR; large media committed into `public/` or `src/` instead of the bucket.
- Removing or hiding a project, page or large block of content without an
  explicit ask.
- Dependency added/upgraded or `package-lock.json` changed without a reason in
  the PR body; lockfile out of sync with `package.json`.
- New ESLint errors in touched files; TypeScript `any`/`@ts-ignore` added to
  silence an error.
- PR body missing the TL;DR or validation evidence (build output, lint
  output, what was checked in the browser).
- Hard-coded `localhost`/LAN/Tailscale URLs, or links to preview/dev servers
  shipped to production.

**P2**
- Images without `width`/`height` or `alt`; new `loading="lazy"` on
  top-of-page media (the site deliberately loads media eagerly).
- Video without `muted`/`playsInline` where it autoplays.
- Duplicate media URLs instead of using `mediaManifest.json`.
- Possible visible side effect not called out under `Heads-up for Jaclyn:`.

**P3**
- Naming, comment wording, import order, formatting.

## Always ask Elliot (regardless of findings)

Changes to `.github/`, `firebase.json` (including headers/CSP), `.firebaserc`,
build/lint config, dependencies, analytics/forms, secrets, or more than 400
changed lines excluding the lockfile.
