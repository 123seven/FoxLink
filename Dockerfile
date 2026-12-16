# syntax=docker/dockerfile:1
# Binaries are produced locally and supplied as verified Release assets.
FROM alpine:3.23
ARG TARGETARCH
# Alpine includes placeholder directories under /media; discovery should only
# see directories supplied by the deployment.
RUN apk add --no-cache ca-certificates \
    && rm -rf /media \
    && mkdir -p /data /media \
    && chown 1000:1000 /data
COPY fox-link-linux-${TARGETARCH} /usr/local/bin/fox-link
COPY entrypoint.sh /usr/local/bin/fox-link-supervisor
RUN chmod 0755 /usr/local/bin/fox-link /usr/local/bin/fox-link-supervisor
WORKDIR /
ENV FOX_LINK_DATA=/data \
    FOX_LINK_MEDIA_DIR=/media \
    FOX_LINK_ADDR=:8097 \
    FOX_LINK_PROBE_DIR=/tmp/fox-link-tools
EXPOSE 8097
VOLUME ["/data"]
USER 1000:1000
HEALTHCHECK --interval=30s --timeout=3s --start-period=30s CMD ["/usr/local/bin/fox-link", "--probe"]
ENTRYPOINT ["/usr/local/bin/fox-link-supervisor"]
