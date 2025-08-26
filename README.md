# Helpdeck

A modern, open-source customer feedback platform for product teams. Collect feedback, prioritize with your community, and share updates publicly — all in one place.

- **Tech stack**: Next.js 15 (App Router) + React 19, Tailwind CSS v4, Supabase (Postgres + Auth + RLS), TypeScript
- **Monorepo**: PNPM workspaces (`apps/*`, `packages/*`), currently focused on `apps/web`

---

## Vision
Turn user feedback into AI‑driven action. Helpdeck bridges the gap between your users and your product team with an embeddable intake widget, a secure triage dashboard, and an AI roadmap for summarization, grouping, and suggested next steps — designed to be self‑hostable and privacy‑first.

- **Open‑source • Self‑hostable • Secure**
- **Where it fits**: Unified intake, triage, and insights across your product surface — with integrations for Slack, Jira, Linear, and GitHub planned.
- **Philosophy**: Human‑in‑the‑loop by default; AI augments the workflow without taking it over.

---

## Feature pillars

- **Collect**
  - Embeddable widget: post, vote, and comment without leaving your app
  - Public portal: browse, search, and share updates
  - Micro‑surveys: lightweight NPS/CSAT prompts at the right moment

- **Understand**
  - Smart grouping: find similar feedback automatically
  - Quick summaries: turn long threads into short, clear briefs
  - Smart search: search by meaning (pgvector optional)
  - Helpful answers: suggest replies from your docs/KB

- **Act**
  - Triage help: suggested owner, status, and tags
  - Auto follow‑ups: check in with users and share updates
  - Trend alerts: spot spikes by version, region, or product area

Security and tenancy:
- JWT SSO for end users (for widget surfaces)
- RLS‑secure Postgres with clear separation of access patterns (widget vs. dashboard)

---

## Current status
The repository currently includes the authenticated dashboard and boards/posts CRUD with strict RLS. The public widget, portal, and AI features are on the roadmap.

---

## Features (implemented)

- **Authentication**: Email/password signup and login via Supabase Auth
- **Boards**: Feedback boards with create/rename/delete (soft delete)
- **Posts**: Create, update title/status, and soft delete posts on boards
- **Secure by default**: Row-Level Security (RLS) policies for multi-tenant isolation
- **Modern UI**: Accessible components (shadcn/ui), Tailwind v4, responsive layout
- **Server actions**: Fully typed server actions using Supabase SSR helpers
- **Production-ready**: SQL migrations, environment-driven configuration, CI-friendly scripts

Planned:
- Public roadmap, changelog publishing, embeddable widget, reactions/votes, search

---

## Quick start

### Prerequisites
- Node.js 20+
- PNPM 9+ (repo uses `packageManager: pnpm@10.x` and works with PNPM 9/10)
- Supabase account (for hosted) or Supabase CLI (for local dev)

### 1) Install dependencies
```bash
pnpm install
```

### 2) Configure environment
Create `apps/web/.env.local` with your Supabase project vars:
```bash
NEXT_PUBLIC_SUPABASE_URL=<your_supabase_project_url>
NEXT_PUBLIC_SUPABASE_ANON_KEY=<your_supabase_anon_key>
```

Optional local database with Supabase CLI:
```bash
# in repo root
npx supabase start
# Apply migrations
npx supabase db reset   # drops & re-applies
# or
npx supabase db push
```

### 3) Run the app
From the repo root:
```bash
pnpm dev
```
Then open http://localhost:3000

---

## Monorepo layout
```text
helpdeck/
  apps/
    web/                 # Next.js app
      src/
        app/             # App Router pages (auth, dashboard, boards)
        components/      # UI components (shadcn/ui)
        lib/             # Supabase clients, utilities
        middleware.ts    # Auth middleware
      package.json
  supabase/
    migrations/          # SQL migrations (RLS, entities, fixes)
  docs/
    HELPDECK_PLAN.md
    HELPDECK_TECHNICAL_IMPLEMENTATION_PLAN.md
    DB_STRATEGY.md
    GETTING_STARTED.md
    CHANGELOG.md
  pnpm-workspace.yaml
  package.json           # Workspace-level scripts
```

---

## Scripts
From the repo root (relays to `apps/web` via PNPM filter):
- `pnpm dev` — start Next.js dev server
- `pnpm build` — production build
- `pnpm start` — start production server
- `pnpm lint` — run ESLint

You can also run the same commands inside `apps/web` directly.

---

## Architecture
- **Next.js App Router** with server actions for data mutations
- **Supabase** for auth + Postgres, with strict RLS policies
- **Typed boundaries** with Zod validators in critical paths
- **Soft delete** strategy and views (`v_boards`, `v_posts`) to hide deleted rows
- **Clear separation of access patterns**:
  - Widget/public paths: JWT-claim-based policies
  - Dashboard/auth paths: `auth.uid()` + `SECURITY DEFINER` RPCs

Deep dives:
- `docs/DB_STRATEGY.md` — schema, RLS policy patterns, and lessons learned
- `docs/GETTING_STARTED.md` — workspace overview and common tasks
- `docs/HELPDECK_TECHNICAL_IMPLEMENTATION_PLAN.md` — implementation details

---

## Database & migrations
- Migrations live in `supabase/migrations/*.sql` with timestamped filenames
- Apply locally via Supabase CLI:
```bash
npx supabase db reset    # dev convenience
# or
npx supabase db push
```
- To push to a hosted project:
```bash
npx supabase link --project-ref <project_ref>
npx supabase db push
```

Best practices and policy conventions are documented in `docs/DB_STRATEGY.md`.

---

## Configuration
Key environment variables (set in `apps/web/.env.local`):
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`

For production, configure these in your hosting provider (e.g., Vercel project settings).

---

## Contributing
We welcome contributions! To get started:
1. Fork the repo and create a branch from `main`
2. Make your changes with clear, small commits (Conventional Commits encouraged)
3. Run `pnpm lint` and `pnpm build`
4. Open a Pull Request describing the motivation, approach, and testing done

Please read through the docs under `docs/` for project context and architecture before proposing larger changes.

---

## Roadmap (high-level)
- Public roadmap & changelog publishing
- Embeddable feedback widget
- Reactions/votes and sorting by impact
- Search and tags
- Multi-project organizations and RBAC

---

## Security
- RLS enforced on all CRUD paths
- Carefully separate widget vs. dashboard access patterns
- Avoid mixing JWT-claim checks with `auth.uid()` checks in single policies
- Secrets should never be committed; `.env*` is ignored by default

If you find a security issue, please open a private issue or contact the maintainers.

---

## License
MIT — see `LICENSE` for details.

---

## Acknowledgements
- Next.js by Vercel
- Supabase (Postgres + Auth)
- shadcn/ui
- The open-source community ❤️
