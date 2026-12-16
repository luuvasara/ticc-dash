FROM docker.io/library/alpine:3.24.1

EXPOSE 5000
ENV TZ=Etc/UTC
ENV PYTHONUNBUFFERED=1
WORKDIR /server

RUN apk add --no-cache \
    python3 py3-flask py3-gunicorn chrony tzdata su-exec

COPY ticc-dash.py /server/
COPY static /server/static
COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod 0755 /usr/local/bin/docker-entrypoint.sh

ENV CHRONY_USE_SUDO=false
ENV CHRONY_SOCKET=/var/run/chrony/chronyd.sock

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["--bind", "0.0.0.0:5000"]