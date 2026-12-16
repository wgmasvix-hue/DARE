# DARE Shared Identity and App Architecture

## Decisions

1. One central DARE portal; specialist apps remain independently deployable.
2. One learner identity backed by one Supabase Auth project.
3. Each application owns its domain-specific features and data.
4. Shared services own profiles, app access, institutions, progress events and entitlements.
5. DSpace remains authoritative for repository records and repository-specific permissions. DARE identity must not silently replace DSpace permissions.

## Application registry

| Product | Purpose | Current entry |
|---|---|---|
| DARE Schools | Zimbabwe primary and secondary learning | https://dare-schools-31350vbo4-wgmasvix-hues-projects.vercel.app |
| DARE Library | Digital books and research | https://library.dare.co.zw |
| Bernice AI | AI learning companion | https://bernice.dare.co.zw |
| DARE Higher Learning | Tertiary learning | Planned |
| DARE Skills | Digital, vocational and enterprise skills | Planned |

## Shared identity contract

- Supabase Auth `auth.users.id` is the immutable cross-app learner identifier.
- `public.dare_profiles` stores display name, preferred language and learner profile metadata.
- `public.dare_app_access` stores product-level access and roles.
- `public.dare_learning_progress` stores progress summaries keyed by learner and app.
- `public.dare_learning_events` stores append-only learning activity.

Apps must use the same Supabase project URL and public anon/publishable key. Each app should use the official Supabase client and rely on RLS. Never expose a service-role key in a browser bundle.

## Rollout sequence

### Phase 1 — Portal foundation
- Publish this portal and make verified apps discoverable.
- Keep upcoming products clearly labelled.
- Preserve each app's own deployment and release cycle.

### Phase 2 — Shared identity
- Select/confirm the canonical DARE Supabase project.
- Apply the SQL migration.
- Configure each app's authentication callback URLs and environment variables.
- Implement sign-in, sign-out and session refresh consistently.
- Migrate existing accounts carefully; do not merge accounts by email without verification.

### Phase 3 — Shared learner experience
- Add profile, app access, learning progress and event APIs.
- Add consent-aware analytics and admin roles.
- Connect Bernice and each app using least-privilege access.

### Phase 4 — Governance and operations
- Add audit logs, backups, retention rules, incident response and monitoring.
- Add organisation and school administration with scoped access.
- Add premium entitlements separately from ordinary access to the catalogue and free resources.

## Environment variables (per app)

- `VITE_SUPABASE_URL` / `NEXT_PUBLIC_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY` / `NEXT_PUBLIC_SUPABASE_ANON_KEY`

Use the prefix appropriate to each framework. These are public client credentials protected by RLS; service-role credentials must remain server-only.

## Current limitations

The portal is a published app directory, not yet a functioning SSO broker. DARE Schools currently documents Supabase as planned; its production authentication must be connected. The existing library app has its own institution-selection flow. Bernice must also be audited and connected. The shared login milestone is complete only after all participating apps authenticate against the same Supabase Auth project and cross-app session behaviour is tested.
