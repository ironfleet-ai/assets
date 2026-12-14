# Cloudflare R2 setup for Ironfleet media

## Purpose

Cloudflare R2 is the public, non-expiring delivery layer for approved Ironfleet
media and Learn assets. Azure Blob remains the origin and source of truth.
R2 stores approved public copies on immutable, versioned paths.

This setup applies to:

- approved persona intros
- video
- captions
- thumbnails
- course media

Do not publish customer data, library documents, customer-only assets, source
working files, or internal production records to R2.

## 1. Decide the hostname and buckets

Recommended:

| Environment | Bucket | Public hostname |
|---|---|---|
| Dev | `ironfleet-media-dev` | `cdn.dev.ironfleet.ai` |
| Prod | `ironfleet-media-prod` | `cdn.ironfleet.ai` |

Add UAT or Train buckets when those environments start publishing. Do not use
`media.dev.ironfleet.ai`; it is the MEDIA application hostname, not the CDN.

Recommendation: one bucket per publishing environment. This gives clearer
isolation, least-privilege tokens, independent lifecycle controls, and simple
rollback.

## 2. Create the R2 buckets

In the Cloudflare account that owns `ironfleet.ai`:

1. Open **R2 Object Storage**.
2. Create `ironfleet-media-dev`.
3. Later, create `ironfleet-media-prod`.
4. Use the bucket defaults unless a retention/lifecycle rule is deliberately
   approved.

Bucket private state must not become the production source of truth. Azure Blob
is authoritative.

## 3. Connect custom domains

For Dev:

1. Open `ironfleet-media-dev`.
2. Open **Settings**.
3. Under public access or custom domains, connect:
   `cdn.dev.ironfleet.ai`.
4. Let Cloudflare create the DNS record.
5. Keep the DNS record **proxied**.
6. Do not use or share the Cloudflare `r2.dev` development domain for
   application references.

Repeat for Prod with `cdn.ironfleet.ai`.

Expected public URL:

```text
https://cdn.dev.ironfleet.ai/<object-path>
```

## 4. Create bucket-scoped API tokens

Create one R2 API token per bucket/environment.

Recommended Dev permissions:

- R2 object read
- R2 object write
- Scope limited to `ironfleet-media-dev`
- No account administration permission
- No access to the Prod bucket

Record:

- Cloudflare account ID
- R2 S3-compatible endpoint
- access key ID
- secret access key
- bucket name
- public hostname
- token creation and rotation date

Do not paste the secret access key into chat, source code, GitHub variables, or
the `assets` repository. Keep it in Azure Key Vault.

Recommended Key Vault names:

```text
cloudflare-r2-dev-account-id
cloudflare-r2-dev-access-key-id
cloudflare-r2-dev-secret-access-key
cloudflare-r2-dev-bucket
cloudflare-r2-dev-public-host
```

Rotate the token when access changes or on the approved secret-rotation
schedule.

## 5. Use immutable object paths

Recommended path convention:

```text
intros/<persona>/<asset_id>/<version>.<extension>
video/<episode_id>/<asset_id>/<version>.<extension>
captions/<episode_id>/<version>.<extension>
thumbnails/<asset_id>/<version>.<extension>
course/<course_id>/<asset_id>/<version>.<extension>
```

Examples:

```text
intros/cal/med_0123456789abcdef01234567/v1.mp3
video/epic-intro/med_abcdef0123456789abcdef01/v1.mp4
thumbnails/med_abcdef0123456789abcdef01/v1.webp
```

Rules:

1. Never overwrite an existing key.
2. A changed file gets a new version and path.
3. Verify SHA-256 after upload.
4. Record the Blob source path, R2 path, SHA-256, actor, and timestamp.
5. Withdrawal deletes the public R2 copy; Azure Blob remains authoritative.

## 6. Set response metadata

Use the actual media type:

```http
Content-Type: audio/mpeg
Cache-Control: public, max-age=31536000, immutable
```

Other typical values:

```text
audio/opus
video/mp4
text/vtt
image/webp
```

For range-requested media such as video and audio, verify the custom domain
serves `Accept-Ranges` and correctly handles range requests.

## 7. Validate the Dev domain

Upload a harmless public test object. Then verify:

```bash
curl -I https://cdn.dev.ironfleet.ai/test/hello.txt
```

Confirm:

- HTTPS succeeds with a valid certificate.
- The expected `Content-Type` is returned.
- `Cache-Control` includes `immutable`.
- An unauthenticated caller can retrieve the published test object.
- Bucket and object listing are not exposed.
- Re-uploading the same key cannot silently replace the object.
- Audio/video range requests return the expected partial content.

Delete the public test object after validation.

## 8. Values needed by the build

Provide these non-secret settings:

```text
Cloudflare account ID
R2 bucket name
R2 S3 endpoint
Public hostname
```

Provide the token secret values only through the approved Key Vault process:

```text
R2 access key ID
R2 secret access key
```

Media will use:

```text
Cloudflare R2 API credentials
    from Azure Key Vault
Bucket/environment allowlist
Public hostname
    in the publish record
```

## 9. RCM follow-up

After the host is live, add it to RCM's `PERSONA_INTRO_AUDIO_HOSTS` allowlist:

```text
https://cdn.dev.ironfleet.ai
```

RCM must then accept durable intro URLs without an expiring query string.

## 10. Deployment/build recommendation for `ironfleet-ai/assets`

Do not treat the `assets` Git repository as a second CDN or as an automatic
mirror of every published media file. That would create two authoritative
copies, duplicate large binaries, and make deletion/withdrawal harder to
guarantee.

Use the repository for:

- brandkit and sign-in artwork
- version manifests
- object-path conventions
- checksums and publication metadata
- deployment scripts or Cloudflare configuration documentation
- small immutable files that are explicitly part of the brand asset site

Use Cloudflare R2 for:

- the authoritative public delivery copies of approved audio/video/course media
- environment-specific delivery
- cache/HTTP behavior
- object deletion on withdrawal

If a Git mirror is later required, keep it explicit and bounded:

```text
assets/
  manifests/
    <asset_id>.json
  public/
    only explicitly approved, Git-sized brand files
```

The recommended initial build is therefore:

```text
Azure Blob
  authoritative origin and media library
      |
      v
Media publish step
  approval + immutability + SHA-256 check
      |
      v
Cloudflare R2 custom domain
  public delivery
      |
      v
assets repo
  optional manifests and configuration only
```

GitHub Actions can optionally deploy a small manifest or Cloudflare
configuration from the `assets` repo. The media bytes should be published by
the Media service, not committed to that repository.
