#!/usr/bin/env sh
# Wrapper that adapts the official TREK image to the Home Assistant add-on
# environment, then hands off to the upstream entrypoint.
#
# Why delegate: upstream's entrypoint does careful top-level-only ownership
# correction of the data dirs (a blanket chown -R on every boot rewrites the
# whole volume) and drops to the node user via setpriv. Keeping it intact means
# upstream fixes to startup behaviour arrive with every image bump.
set -e

OPTIONS=/data/options.json

# ---------------------------------------------------------------------------
# Persistent storage
# HA mounts the add-on's /data read-write and includes it in backups. TREK
# expects /app/data and /app/uploads, so we symlink those into /data. The
# upstream entrypoint then chowns them to the node user as usual.
# ---------------------------------------------------------------------------
mkdir -p /data/trek-data /data/trek-uploads
rm -rf /app/data /app/uploads
ln -sfn /data/trek-data /app/data
ln -sfn /data/trek-uploads /app/uploads

# ---------------------------------------------------------------------------
# Configuration: translate add-on options (options.schema above) into the
# environment variables TREK understands (documented in upstream's
# docker-compose.yml).
# ---------------------------------------------------------------------------
jq_get() { jq --raw-output "$1" "$OPTIONS"; }

export NODE_ENV=production
export PORT=3000

ENCRYPTION_KEY=$(jq_get '.encryption_key // ""')
[ -n "$ENCRYPTION_KEY" ] && export ENCRYPTION_KEY

ADMIN_EMAIL=$(jq_get '.admin_email // ""')
[ -n "$ADMIN_EMAIL" ] && export ADMIN_EMAIL

ADMIN_PASSWORD=$(jq_get '.admin_password // ""')
[ -n "$ADMIN_PASSWORD" ] && export ADMIN_PASSWORD

export LOG_LEVEL
LOG_LEVEL=$(jq_get '.log_level // "info"')

export TZ
TZ=$(jq_get '.tz // "UTC"')

APP_URL=$(jq_get '.app_url // ""')
[ -n "$APP_URL" ] && export APP_URL

FORCE_HTTPS=$(jq_get '.force_https // false')
[ "$FORCE_HTTPS" = "true" ] && export FORCE_HTTPS=true

# TREK only understands true/false; "auto" derives from FORCE_HTTPS.
COOKIE_SECURE=$(jq_get '.cookie_secure // "auto"')
case "$COOKIE_SECURE" in
  true)  export COOKIE_SECURE=true  ;;
  false) export COOKIE_SECURE=false ;;
  *)
    if [ "$FORCE_HTTPS" = "true" ]; then
      export COOKIE_SECURE=true
    else
      export COOKIE_SECURE=false
    fi
    ;;
esac

TRUST_PROXY=$(jq_get '.trust_proxy // 0')
[ -n "$TRUST_PROXY" ] && [ "$TRUST_PROXY" != "0" ] && export TRUST_PROXY

ALLOWED_ORIGINS=$(jq_get '.allowed_origins // ""')
[ -n "$ALLOWED_ORIGINS" ] && export ALLOWED_ORIGINS

# Hand off. dumb-init (PID 1) still forwards signals; the upstream entrypoint
# fixes data-dir ownership while root and execs Node as the node user.
exec /usr/local/bin/trek-entrypoint
