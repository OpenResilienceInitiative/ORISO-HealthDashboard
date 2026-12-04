FROM node:22.23.5-alpine3.24 AS dependencies

WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev

FROM alpine:3.24
# libssl3/libcrypto3 3.5.10-r0 fix CVE-2026-107494 (OpenSSL QUIC DoS, HIGH) and
# CVE-2026-124709. The base image carries an older OpenSSL; the minimum
# versions take the fix from the Alpine repo and fail the build if it lacks it.
# busybox, busybox-binsh and ssl_client 1.37.0-r32 fix CVE-2026-140044 (HIGH),
# which failed the v2.0.19 release image scan on 1.37.0-r31.
RUN apk upgrade --no-cache libssl3 libcrypto3 busybox busybox-binsh ssl_client \
    && apk add --no-cache ca-certificates libatomic libstdc++ \
        'libssl3>=3.5.10-r0' 'libcrypto3>=3.5.10-r0' \
        'busybox>=1.37.0-r32' 'busybox-binsh>=1.37.0-r32' 'ssl_client>=1.37.0-r32'

WORKDIR /app
COPY --from=dependencies /usr/local/bin/node /usr/local/bin/node
COPY --from=dependencies /app/node_modules ./node_modules
COPY package.json config.json *.js ./
COPY public ./public

EXPOSE 9200
CMD ["node", "server.js"]
