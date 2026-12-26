FROM quay.io/nginx/nginx-unprivileged:stable-alpine@sha256:b21a4fb0c5ab736b3f6f6f268d1b99880a1e5b3d45bab58791280ec317aaa25d

COPY web/ /usr/share/nginx/html/
COPY --chmod=755 docker/40-write-config.sh /docker-entrypoint.d/40-write-config.sh
COPY docker/cache.conf /etc/nginx/conf.d/cache.conf

# Keep the public module URL stable with a read-only document root.
USER root
RUN ln -s /tmp/credentials.js /usr/share/nginx/html/credentials.js
USER 101:101
EXPOSE 8080
