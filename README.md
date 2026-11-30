# Ironfleet public assets

Public brand files served at **https://assets.ironfleet.ai**, used by sign-in emails and the Keycloak sign-in theme.

This is a **temporary host** on GitHub Pages. It moves to Azure (storage behind a CDN in `rg-shared-global`, Ironfleet Shared subscription) once that subscription exists. The URLs stay the same: only the `assets` DNS record changes.

## Rules

- **Public files only.** Brand logos, and sign-in artwork whose license allows public hosting. Never customer logos, customer data, or anything internal.
- **Published versions don't change.** Each brand release gets its own folder (`brand/v1.2/`). To change a file, publish a new version folder. Emails already sent keep showing the version they were sent with.
- **Source of truth is the brandkit repo.** Copy files from it with `scripts/sync-from-brandkit.ps1`; don't edit them here.

## Layout

```
brand/v1.2/      logos (PNG for email, SVG for web)
artwork/         sign-in artwork by make/model (later)
```

Example: `https://assets.ironfleet.ai/brand/v1.2/ironfleet-lockup-color-on-light-400.png`

## Publish a brand version

```powershell
git clone https://github.com/ironfleet-ai/assets $HOME\Projects\ironfleet\brand\assets
cd $HOME\Projects\ironfleet\brand\assets
.\scripts\sync-from-brandkit.ps1 -Version v1.2
```

## One-time setup

1. **Pages:** Settings > Pages > Deploy from a branch > `main`, `/ (root)`.
2. **DNS:** `assets.ironfleet.ai` CNAME `ironfleet-ai.github.io`.
3. **Domain verification:** Organization settings > Pages > Add a domain > `ironfleet.ai` (TXT record). This stops anyone else claiming the subdomain.
4. **HTTPS:** Settings > Pages > Enforce HTTPS, once the certificate is issued.

Related: `ironfleet-infra/plans/signin-and-customer-onboarding.md`.
