FROM public.ecr.aws/docker/library/python:3.13-slim-trixie

ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN python -m venv /opt/certbot
ENV PATH="/opt/certbot/bin:${PATH}"

ARG CERTBOT_DNS_MULTI_VERSION
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --upgrade pip setuptools wheel && \
    pip install certbot && \
    pip install --only-binary=:all: "certbot-dns-multi${CERTBOT_DNS_MULTI_VERSION:+==${CERTBOT_DNS_MULTI_VERSION}}"

WORKDIR /etc/letsencrypt
VOLUME ["/etc/letsencrypt", "/var/lib/letsencrypt", "/var/log/letsencrypt"]

ENTRYPOINT ["certbot"]
