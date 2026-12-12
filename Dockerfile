FROM nginxinc/nginx-unprivileged:alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e

COPY web/ /usr/share/nginx/html/
COPY --chmod=755 docker/40-write-config.sh /docker-entrypoint.d/40-write-config.sh
COPY docker/cache.conf /etc/nginx/conf.d/cache.conf

# Keep the public module URL stable with a read-only document root.
USER root
RUN ln -s /tmp/credentials.js /usr/share/nginx/html/credentials.js
USER 101:101
EXPOSE 8080
