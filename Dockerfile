# syntax=docker/dockerfile:1
# Binaries are produced locally and supplied as verified Release assets.
FROM --platform=$BUILDPLATFORM alpine:3.23 AS rootfs
RUN apk add --no-cache ca-certificates && mkdir -p /rootfs/data /rootfs/media

# No shell or package manager: the program, ffprobe and CA certificates only.
# /media starts empty so discovery sees only directories the deployment mounts.
# The image program carries only ffprobe's digest and runs this file in place.
FROM scratch
ARG TARGETARCH
COPY --from=rootfs /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=rootfs /rootfs/media /media
COPY --from=rootfs --chown=1000:1000 /rootfs/data /data
COPY --chmod=0755 fox-link-image-linux-${TARGETARCH} /usr/local/bin/fox-link
COPY --chmod=0755 fox-link-image-ffprobe-linux-${TARGETARCH} /usr/local/lib/fox-link/ffprobe
ENV FOX_LINK_DATA=/data \
    FOX_LINK_MEDIA_DIR=/media \
    FOX_LINK_ADDR=:8097
EXPOSE 8097
VOLUME ["/data"]
USER 1000:1000
HEALTHCHECK --interval=30s --timeout=3s --start-period=30s CMD ["/usr/local/bin/fox-link", "--probe"]
ENTRYPOINT ["/usr/local/bin/fox-link"]
