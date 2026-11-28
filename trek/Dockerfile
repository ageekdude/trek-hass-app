ARG BUILD_FROM
FROM ${BUILD_FROM}

# Supervisor builds FROM the pinned upstream TREK image (per build.yaml) and only
# needs a shell wrapper on top. dumb-init stays as PID 1 (config.yaml: init: false).
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends jq \
    && rm -rf /var/lib/apt/lists/*

COPY run.sh /run.sh
RUN chmod a+x /run.sh

# Upstream image ENTRYPOINT is ["dumb-init", "--"]; we replace only its CMD
# (which upstream sets to /usr/local/bin/trek-entrypoint) with our wrapper.
CMD ["/run.sh"]
