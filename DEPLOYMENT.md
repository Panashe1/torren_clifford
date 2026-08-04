# Deployment

The site runs on PostgreSQL with uploads in S3-compatible object storage and
transactional email over SMTP. Nothing is stored on the app server's disk, so
it deploys safely to hosts with ephemeral filesystems (Railway, Render, Fly.io).

---

## Environment variables

Set these on your host. Locally they go in `.env`, which is git-ignored.

### Core

| Variable | Example | Notes |
|---|---|---|
| `SECRET_KEY_BASE` | `<64-char hex>` | Generate with `bin/rails secret` |
| `DATABASE_URL` | `postgres://…` | Managed hosts set this automatically |
| `APP_HOST` | `torrenclifford.com` | Used for URLs in outgoing mail |

### Email (contact form)

| Variable | Example | Notes |
|---|---|---|
| `MAIL_FROM` | `contact@torrenclifford.com` | **Must** be on a domain verified with your provider |
| `MAIL_TO` | `torren@…` | Where enquiry notifications land |
| `SMTP_ADDRESS` | `smtp.resend.com` | Provider's SMTP host |
| `SMTP_PORT` | `587` | |
| `SMTP_USERNAME` | `resend` | Resend uses the literal string `resend` |
| `SMTP_PASSWORD` | `<api key>` | Your provider API key — never commit |

Switching provider (Resend → Postmark → SES) is only a change of these vars;
no code changes required.

### File storage (project photos)

| Variable | Example | Notes |
|---|---|---|
| `ACTIVE_STORAGE_SERVICE` | `cloud` | Leave as `cloud` in production |
| `S3_BUCKET` | `torren-clifford-media` | |
| `S3_ACCESS_KEY_ID` | | |
| `S3_SECRET_ACCESS_KEY` | | |
| `S3_REGION` | `auto` | `auto` for Cloudflare R2; a real region for AWS |
| `S3_ENDPOINT` | `https://<id>.r2.cloudflarestorage.com` | **R2 only** — omit entirely for AWS S3 |

### Admin

| Variable | Notes |
|---|---|
| `ADMIN_USERNAME` | Protects `/admin/enquiries` |
| `ADMIN_PASSWORD` | Access is refused outright if either is unset |

---

## DNS records (required for email deliverability)

Add these at your registrar; your provider gives you the exact values.

- **SPF** — `TXT` record authorising the provider to send as your domain
- **DKIM** — `CNAME`/`TXT` records signing your mail
- **DMARC** — `TXT` at `_dmarc`, start with `v=DMARC1; p=none;`

Without SPF and DKIM, enquiry notifications will land in spam. Mail is sent
*from* your own domain with the visitor's address in `Reply-To`, so replying
from your inbox reaches them directly.

---

## First deploy

```bash
bin/rails db:migrate
```

Then upload the project photos. Image files are **not** in git — the source of
truth is your local `storage_import/` folders:

```bash
bin/rails projects:import
```

Run that against production (via your host's console/SSH) with the cloud
storage variables set, so images upload straight to the bucket.

---

## Adding or updating projects

1. Add or edit a folder under `storage_import/` — the folder name becomes the
   project title, and files import in filename order (`01.jpg`, `02.jpg`, …).
2. Run `bin/rails projects:import`.

Re-running replaces a project's photos rather than duplicating them. Note that
**renaming a folder creates a new project** — delete the old one afterwards.

---

## Reading enquiries

Every submission is written to the database *before* the email is sent, so a
mail outage can never lose an enquiry. Read them at `/admin/enquiries`, or:

```bash
bin/rails runner "Enquiry.newest_first.each { |e| puts \"#{e.created_at}: #{e.name} <#{e.email}>\" }"
```

---

## Before going live

- [ ] Provision Postgres and confirm `DATABASE_URL` is set
- [ ] Create the storage bucket and set the `S3_*` variables
- [ ] Verify your sending domain and add SPF/DKIM/DMARC
- [ ] Set `ADMIN_USERNAME` / `ADMIN_PASSWORD`
- [ ] Run `bin/rails db:migrate` then `bin/rails projects:import`
- [ ] Send a real test enquiry and confirm it arrives (check spam)
- [ ] Confirm HTTPS is active — `config.force_ssl` is enabled in production
