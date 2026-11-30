# Default artwork

Shown before the user's organization is known, and whenever a customer has no artwork key or theirs can't be shown.

- **v1 (interim):** the Epic E1000 render, the same files as `epic-e1000/v1`, for initial use.
- **Next:** an Ironfleet-owned image as `v2`. Render it in the brandkit, publish with `scripts/publish-artwork.ps1 -Key default -Version v2`, add `license.json`, and set `current` in `manifest.json`.

The sign-in theme also carries its own built-in copy of the default panel image, so the page still shows it if `assets.ironfleet.ai` can't be reached.
