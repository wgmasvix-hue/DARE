# DARE Unified Ecosystem

The central DARE portal brings specialist learning products together under one African-centred digital learning ecosystem.

## Product architecture

- **DARE Portal** — central discovery and navigation home.
- **DARE Schools** — primary and secondary learning.
- **DARE Library** — books, open educational resources and research.
- **DARE Higher Learning** — planned tertiary and academic learning.
- **DARE Skills** — planned digital, vocational and enterprise skills.
- **Bernice AI** — learning companion available at https://bernice.dare.co.zw.

Each product remains independently deployable. Shared identity and learner data are provided by a common Supabase project once the shared authentication foundation is configured.

## Current portal

The portal is a lightweight, mobile-first static site. It does not store learner credentials or pretend to provide single sign-on. The application links are live where a verified URL exists; future products are labelled as in development.

## Deploy on Vercel

This repository is connected to the Vercel project **dare-ecosystem**. Pushes to `main` should trigger production deployments.

## Shared identity rollout

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) and the initial database foundation at [supabase/migrations/0001_dare_shared_identity.sql](supabase/migrations/0001_dare_shared_identity.sql).

### Important

A single sign-in is only genuinely shared after each app uses the same Supabase Auth project, matching redirect URLs, and the shared profile/session contract. Do not copy service-role keys into browser code. Configure secrets in Vercel environment settings and use server-side functions for privileged operations.
