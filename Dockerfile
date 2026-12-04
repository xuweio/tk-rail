FROM alpine:3.22

ARG XRAY_VERSION=26.10.31
ARG TARGETARCH

RUN apk add --no-cache ca-certificates wget unzip \
    && case "${TARGETARCH:-amd64}" in \
         amd64) XRAY_ARCH="64" ;; \
         arm64) XRAY_ARCH="arm64-v8a" ;; \
         *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
       esac \
    && wget -q -O /tmp/xray.zip "https://github.com/XTLS/Xray-core/releases/download/v${XRAY_VERSION}/Xray-linux-${XRAY_ARCH}.zip" \
    && mkdir -p /usr/local/share/xray \
    && unzip -q /tmp/xray.zip -d /tmp/xray \
    && install -m 0755 /tmp/xray/xray /usr/local/bin/xray \
    && install -m 0644 /tmp/xray/geoip.dat /usr/local/share/xray/geoip.dat \
    && install -m 0644 /tmp/xray/geosite.dat /usr/local/share/xray/geosite.dat \
    && rm -rf /tmp/xray /tmp/xray.zip \
    && apk del wget unzip \
    && addgroup -S xray && adduser -S -G xray -H -s /sbin/nologin xray

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

USER xray
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
