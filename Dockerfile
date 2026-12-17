FROM cgr.dev/chainguard/wolfi-base@sha256:349d1adbd25aa286f696c7b98fecf82e61949dffb6bc10f408958125ef678464 AS base

RUN mkdir -p /rootfs/tmp /rootfs/var/lib/nginx/logs /rootfs/usr/share/nginx/html && \
    apk add --no-cache --initdb --no-scripts \
      --root=/rootfs \
      --keys-dir=/etc/apk/keys \
      --repositories-file=/etc/apk/repositories \
      wolfi-baselayout \
      nginx-mainline \
      wget && \
    printf 'root:x:0:0:root:/root:/sbin/nologin\nnginx:x:101:101:nginx:/var/lib/nginx:/sbin/nologin\n' > /rootfs/etc/passwd && \
    printf 'root:x:0:\nnginx:x:101:\n' > /rootfs/etc/group && \
    printf '%s\n' \
      'worker_processes auto;' \
      'error_log /dev/stderr notice;' \
      'pid /tmp/nginx.pid;' \
      'events {' \
      '    worker_connections 1024;' \
      '}' \
      'http {' \
      '    proxy_temp_path /tmp/proxy_temp;' \
      '    client_body_temp_path /tmp/client_temp;' \
      '    fastcgi_temp_path /tmp/fastcgi_temp;' \
      '    uwsgi_temp_path /tmp/uwsgi_temp;' \
      '    scgi_temp_path /tmp/scgi_temp;' \
      '    include /etc/nginx/mime.types;' \
      '    default_type application/octet-stream;' \
      '    access_log /dev/stdout;' \
      '    sendfile on;' \
      '    keepalive_timeout 65;' \
      '    server {' \
      '        listen 8080;' \
      '        server_name localhost;' \
      '        location / {' \
      '            root /usr/share/nginx/html;' \
      '            index index.html index.htm;' \
      '        }' \
      '    }' \
      '}' > /rootfs/etc/nginx/nginx.conf && \
    chown -R 101:101 /rootfs/var/lib/nginx && \
    chmod 1777 /rootfs/tmp && \
    rm -rf /rootfs/etc/shadow /rootfs/etc/apk /rootfs/var/cache/apk

FROM scratch

COPY --from=base /rootfs /

COPY index.html script.js style.css background.js /usr/share/nginx/html/
COPY icons /usr/share/nginx/html/icons

ENV PATH=/usr/bin

STOPSIGNAL SIGQUIT
USER 101

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
    CMD ["/usr/bin/wget", "-q", "-O", "/dev/null", "http://127.0.0.1:8080/"]

CMD ["nginx", "-e", "/dev/stderr", "-g", "daemon off;"]
