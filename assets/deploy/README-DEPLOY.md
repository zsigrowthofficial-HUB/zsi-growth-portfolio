# ZSI Growth Portfolio — Vercel + Supabase deploy guide

The site is a static page (`index.html` + `assets/`). It already works
without Vercel or Supabase: the enquiry form opens WhatsApp / email.
Vercel hosts it on your own subdomain or domain; Supabase additionally
saves every enquiry as a lead row. No key is hardcoded anywhere — values
are injected at deploy time from Vercel environment variables
(`assets/deploy/build.sh`). Never paste passwords or keys into chat.

## Export layout (what gets deployed)

```
index.html
vercel.json          <- copy of assets/deploy/vercel.json, at project root
build.sh             <- copy of assets/deploy/build.sh, at project root
assets/              <- images, fonts, and assets/deploy/ (this guide)
```

The deploy zip (`zsi-growth-portfolio-deploy.zip`) already has this exact
layout: unzip it and upload the contents as-is — `vercel.json` and
`build.sh` are already at the root, nothing to move.

## 1) Vercel account + deploy (you do this)

1. Go to vercel.com/signup and sign up (Continue with GitHub or email).
   Verify your email if asked. The Hobby plan is free.
2. Put the export files in a GitHub repository (recommended, so every
   push redeploys), or use Vercel's drag-and-drop deploy.
3. In Vercel: **Add New -> Project**, import the repository.
4. Name the project e.g. `zsi-growth` — that gives the free subdomain
   `zsi-growth.vercel.app` (if taken, try `zsigrowth` / `zsi-growth-official`).
5. Framework Preset: **Other**. Root Directory: `./`.
   Build Command: `bash build.sh` (the root copy; `bash assets/deploy/build.sh` works too)
   Output Directory: leave empty / `.` (the root itself is served).
6. Before deploying, add the environment variables from step 2 below
   (Settings -> Environment Variables), or deploy first and add them
   after — then redeploy (Deployments -> ... -> Redeploy).
7. Click **Deploy**. Open the `*.vercel.app` URL and check the site.
8. Custom domain later: Project -> Settings -> Domains -> Add, then set
   the DNS records Vercel shows at your domain registrar. After that,
   update `SITE_URL` to the domain and redeploy — canonical, og:url,
   robots.txt and sitemap.xml are generated automatically.

## 2) Supabase account + leads table (you do this)

1. Go to supabase.com, sign up (GitHub or email), verify if asked.
2. **New project**: name `zsi-growth`, choose a strong database password
   (save it in your own password manager — never share it in chat),
   region: pick the closest (e.g. Singapore / Mumbai if offered).
   Wait for the project to finish provisioning.
3. Left sidebar -> **SQL Editor -> New query**: paste the whole contents
   of `assets/deploy/supabase-leads.sql` and click **Run**.
   This creates the `leads` table with Row Level Security: the public
   website can only insert leads, never read them.
4. Left sidebar -> **Settings -> API**: copy two values —
   **Project URL** and the **anon / public** key.
   (Do NOT use the `service_role` key anywhere on a website.)
5. In Vercel -> Project -> Settings -> Environment Variables, add:
   - `SITE_URL` = `https://zsi-growth.vercel.app` (your real URL, no trailing slash)
   - `SUPABASE_URL` = the Project URL from step 4
   - `SUPABASE_ANON_KEY` = the anon public key from step 4
   Apply to Production (and Preview if you like).
6. Redeploy in Vercel so the build injects the values.
7. Test: open the site, fill the enquiry form, tap **Send on WhatsApp**.
   Then in Supabase -> **Table Editor -> leads**, the row should appear.
   The visitor still lands in WhatsApp with the message ready — Supabase
   saving happens silently alongside, and if Supabase is ever down the
   WhatsApp flow is unaffected.

## Notes

- `vercel.json` sets security headers (CSP allowing only this site +
  `*.supabase.co` connections), 1-year immutable caching for `assets/`,
  and no-cache for the HTML so updates show immediately.
- Until `SITE_URL` is set, no canonical tag is emitted — deliberately,
  because a fake placeholder canonical hurts SEO more than none.
- Leads contain only what the visitor typed (name, service, message)
  plus the channel they chose. Read/delete them in the Supabase
  dashboard while signed in.

