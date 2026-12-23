#!/usr/bin/env bash
# ZSI Growth — Vercel build step.
# Injects environment values into index.html at deploy time.
# No secret is stored in the repo: values come only from Vercel env vars.
# If a variable is not set, its placeholder stays and the site keeps
# working with the WhatsApp/email fallback.
#
# Works from either location — project root (bash build.sh) or
# assets/deploy/ (bash assets/deploy/build.sh): it finds index.html.
set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$SCRIPT_DIR/index.html" ]; then
  cd "$SCRIPT_DIR"
elif [ -f "$SCRIPT_DIR/../../index.html" ]; then
  cd "$SCRIPT_DIR/../.."
else
  echo "build.sh: index.html not found next to the script or two levels up." >&2
  exit 1
fi
# Vercel reads vercel.json at the project root; keep the root copy in sync
# with the master copy in assets/deploy/.
if [ -f assets/deploy/vercel.json ]; then
  cp -f assets/deploy/vercel.json ./vercel.json
fi

if [ -n "$SUPABASE_URL" ]; then
  sed -i "s|__SUPABASE_URL__|$SUPABASE_URL|g" index.html
fi
if [ -n "$SUPABASE_ANON_KEY" ]; then
  sed -i "s|__SUPABASE_ANON_KEY__|$SUPABASE_ANON_KEY|g" index.html
fi
if [ -n "$SITE_URL" ]; then
  SITE_URL="${SITE_URL%/}"
  sed -i "s|<!--__CANONICAL_LINK__-->|<link rel=\"canonical\" href=\"$SITE_URL/\" />\n<meta property=\"og:url\" content=\"$SITE_URL/\" />|" index.html
  printf 'User-agent: *\nAllow: /\n\nSitemap: %s/sitemap.xml\n' "$SITE_URL" > robots.txt
  printf '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n  <url><loc>%s/</loc></url>\n</urlset>\n' "$SITE_URL" > sitemap.xml
fi
echo "ZSI Growth build step done."
