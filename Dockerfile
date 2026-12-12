FROM public.ecr.aws/docker/library/python:3.13-slim-trixie AS base

ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN python -m venv /opt/certbot
ENV PATH="/opt/certbot/bin:${PATH}"

RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --upgrade pip setuptools wheel && \
    pip install certbot

WORKDIR /etc/letsencrypt
VOLUME ["/etc/letsencrypt", "/var/lib/letsencrypt", "/var/log/letsencrypt"]

ENTRYPOINT ["certbot"]

# The release workflow supplies this stage as a named build context.
FROM scratch AS release-wheel

FROM base AS from-wheel
RUN --mount=type=bind,from=release-wheel,target=/wheels \
    --mount=type=cache,target=/root/.cache/pip \
    set -- /wheels/certbot_dns_multi-*.whl; \
    if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then \
        echo "Expected exactly one certbot-dns-multi wheel in the release-wheel context." >&2; \
        exit 1; \
    fi; \
    pip install --only-binary=:all: "$1"

FROM base AS from-pypi
ARG CERTBOT_DNS_MULTI_VERSION
RUN --mount=type=cache,target=/root/.cache/pip \
    pip install --only-binary=:all: "certbot-dns-multi${CERTBOT_DNS_MULTI_VERSION:+==${CERTBOT_DNS_MULTI_VERSION}}"
