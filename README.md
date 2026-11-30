# Ironfleet public assets

Public files served at **https://assets.ironfleet.ai**, used by sign-in emails, the Keycloak sign-in theme and onboarding pages.

This is a **temporary host** on GitHub Pages. It moves to Azure (storage behind a CDN in `rg-shared-global`, Ironfleet Shared subscription) once that subscription exists. The URLs stay the same: only the `assets` DNS record changes.

## Layout

```
brand/<version>/                  Ironfleet logos and email banner, copied from the brandkit
artwork/<key>/<version>/          aircraft artwork by make/model, rendered in the brandkit
  hero-3840x2160.webp
  hero-1920x1080.webp
  signin-panel-1520x1800.webp
  signin-panel-760x900.webp
  license.json
manifest.json                     every artwork key, its current version and whether it may be shown
scripts/sync-from-brandkit.ps1    publish a brand version
scripts/publish-artwork.ps1       publish an artwork version
```

Examples:

- `https://assets.ironfleet.ai/brand/v1.2/ironfleet-email-banner-dark-938.png`
- `https://assets.ironfleet.ai/artwork/epic-e1000/v1/signin-panel-760x900.webp`

## Rules

- **Public files only.** Brand files, and artwork whose license allows public web use. Never customer data or anything internal.
- **Published versions never change.** A change is a new version folder (`brand/v1.3/`, `artwork/<key>/v2/`). Emails and pages already using the old version keep working.
- **Sources stay private.** Original photos and the rendering script live in the brandkit (`artwork/sources/`, `artwork/render_dark_studio.py`). Only rendered files are published here.
- **Artwork keys are make and model**, not customer names: `epic-e1000`, `pc12-ngx`, `king-air-350`. A customer's Keycloak organization points at a key (`artwork=epic-e1000`).
- **Same file names in every artwork folder**, so the theme builds the URL from key and version alone.
- **`manifest.json` decides what the theme may show.** An unknown key, a missing version, or a license that isn't cleared or has expired falls back to `default` (and to a plain gradient while `default` has no image).
- **Every artwork version has a `license.json`.** `default` must be an image Ironfleet owns.

## Publish

```powershell
git clone https://github.com/ironfleet-ai/assets $HOME\Projects\ironfleet\brand\assets
cd $HOME\Projects\ironfleet\brand\assets
.\scripts\sync-from-brandkit.ps1 -Version v1.2               # brand files
.\scripts\publish-artwork.ps1 -Key epic-e1000 -Version v1    # artwork, then update manifest.json and license.json
```

## One-time setup (done 2026-11-29)

1. Pages: Settings > Pages > Deploy from a branch > `main`, `/ (root)`.
2. DNS: `assets.ironfleet.ai` CNAME `ironfleet-ai.github.io` (explicit record; `*.ironfleet.ai` is a wildcard).
3. Domain verification: Organization settings > Pages > `ironfleet.ai`.
4. HTTPS enforced.

Related: `ironfleet-infra/plans/signin-and-customer-onboarding.md`.
