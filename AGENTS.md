# AGENTS.md — JaclynPortfolio

Instructions for any coding agent (Hermes dev-lead, Claude Code, Codex, a delegated
subagent) working in this repo. `CLAUDE.md` only imports this file; edit rules here.
Per-repo review rules live in `REVIEW.md`.

## What this is

- Jaclyn Lowery's design portfolio: a single-page app, **Vite 7 + React 19 +
  TypeScript 5.9 + Tailwind 4**, React Router 7 (`/`, `/project/:slug`, `*`).
  Not Next.js, no server code, no database.
- Content lives in `src/data/` (`projects.ts`, `clients.ts`, `personal.ts`,
  `mediaManifest.json`). Images and videos are served from the Cloud Storage
  bucket `https://storage.googleapis.com/jaclyn-portfolio-20d22-media/`, not
  from this repo.
- Hosting: Firebase Hosting, project/site `jaclyn-portfolio-20d22`
  (`https://jaclyn-portfolio-20d22.web.app`). `firebase.json` holds rewrites
  and headers.
- **`development` is the production branch.** `.github/workflows/deploy.yml`
  builds and deploys on every push to it. Merging a PR into `development` is a
  live deploy to Jaclyn's public site.

## Commands (run from the repo root)

| Task | Command | Notes |
|---|---|---|
| Install | `npm ci` | Always `ci`, never `npm install` (that rewrites the lockfile). |
| Build (what CI runs) | `npm run build` | `tsc --noEmit && vite build`; output in `dist/`. |
| Lint | `npm run lint` | ESLint 9. `development` has 6 known lint errors (2026-12-04: `Img.tsx`, `Header.tsx`, `FilterContext.tsx`, `useMediaQuery.ts`). CI reports lint without blocking until they are fixed. Never add new ones: `npx eslint <files you touched>` must be clean. |
| Local build preview | `npx vite preview --host 127.0.0.1 --port 4173` | Serves `dist/`; use a free port, never 5173. |
| Dev server | `npm run dev` | Only in a scratch worktree, on a port other than 5173. |

There are no unit tests yet. Verification is build + lint + looking at the
built site (see "Done checklist").

## Rules (each with its reason)

1. **Never push to `development` directly; every change goes through a PR.**
   Reason: a push to `development` deploys to the live site with no review.
2. **Open PRs as drafts from a fresh branch** (`fix/…`, `chore/…`, `ci/…`,
   `jaclyn/<name>` for Jaclyn's changes). Reason: drafts can't be merged by
   accident and show the work is still being checked.
3. **Don't change how the site looks unless Jaclyn asked for that exact
   change.** No wording, colour, font, spacing, layout, crop, order or size
   changes as a side effect of cleanup. Reason: it is her portfolio; she
   decides how it looks. If a cleanup *might* change something visible, say so
   in the PR under `Heads-up for Jaclyn:`.
4. **Never commit secrets** (`.env*`, service-account JSON, tokens, API keys).
   Reason: the repo is public; a pushed secret is leaked even if removed later.
   The PR checks run a secret scan (gitleaks).
5. **No new trackers, analytics, third-party scripts, embeds or forms** without
   Elliot's explicit OK. Reason: privacy, and every new host also has to be
   added to the Content-Security-Policy in `firebase.json`.
6. **Media budget:** no single file over 25 MB and no more than 100 MB of new
   media per PR; images as WebP renditions, videos 1080p H.264 with faststart.
   New media goes to the Cloud Storage bucket, not into `public/` or `src/`.
   Reason: page speed, and the repo stays small.
7. **Keep `package-lock.json` in sync and don't add dependencies casually.**
   Reason: every dependency ships to visitors or runs in CI with deploy rights.
8. **Merge method is a merge commit; never delete `jaclyn/*` branches.**
   Reason: her live preview may still have that branch checked out; branch
   cleanup is done by a scheduled job 14 days after merge.
9. **Never edit or run state-changing git in another agent's working copy**
   (for Hermes: the preview worktree that serves the Vite dev server on port
   5173). Work in your own worktree. Reason: a branch switch there has twice
   broken Jaclyn's live preview.
10. **Report only what you saw in real command output.** Reason: a past run
    marked a card done with zero code changed.

## Ask a human first (do not merge; flag it in the PR and on the card)

Elliot decides on:
- anything in `.github/`, `firebase.json`, `.firebaserc`, Vite/TS/ESLint/
  Tailwind/PostCSS config;
- dependency or lockfile changes;
- analytics, tracking, third-party scripts or embeds, forms or anything that
  collects visitor data;
- secrets, env vars, credentials, security headers / CSP;
- removing or hiding a project or page, or deleting a large chunk of content;
- site-wide routing, navigation or overall look;
- media over the budget in rule 6;
- merge conflicts that need judgment, a build failure without a
  straightforward fix, a failed deploy or a rollback;
- anything over 400 changed lines (excluding the lockfile).

Jaclyn decides on anything visible (via Elliot or her assistant bot).

## Done checklist (each item needs evidence in the PR body)

- [ ] `git status` clean and `git diff origin/development...HEAD --stat` shows
      exactly the intended files (paste the stat).
- [ ] `npm ci && npm run build` passes (paste the last lines of output,
      including the `dist/` sizes).
- [ ] `npx eslint <touched files>` clean; `npm run lint` error count not
      higher than on `development` (paste both).
- [ ] For anything that renders: checked the built site (`vite preview` or the
      PR's Firebase preview link) at desktop (1440px) and phone (390px) width,
      with no new console errors; say what you looked at. Video changes: every
      video actually plays (not just loads).
- [ ] No secrets, no new third-party hosts, media within budget.
- [ ] PR body has a TL;DR (what and why, 1–3 lines), the validation evidence
      above, the risk/escalation note, and `Heads-up for Jaclyn:` if anything
      visible could change.
- [ ] After a merge (humans/merge gate only): the Deploy workflow finished
      green and the post-deploy smoke check passed (paste the run URL).
