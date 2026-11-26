# Containerfile for Opentofu.
# Reason: https://opentofu.org/docs/intro/install/docker/
#   Previously, OpenTofu provided official Docker images that could be used
#   directly. Starting with OpenTofu 1.10, direct usage of the official images is
#   no longer supported. This page now focuses on how to build your own Docker
#   image with OpenTofu included.
#   If you were previously using docker run ghcr.io/opentofu/opentofu, you will
#   need to build your own image following the instructions below.
# Building
# * podman build -t alpine-tofu:1.9 -f cbuild.tofu .
# Dev instructions
# * podman run --rm alpine-tofu:1.9 tofu --version

FROM ghcr.io/opentofu/opentofu:minimal AS tofu
FROM alpine:3.20
COPY --from=tofu /usr/local/bin/tofu /usr/local/bin/tofu
# prevent tofu interactivity for CI and to keep it simple
ENV TF_IN_AUTOMATION=true
ENV TF_INPUT=0
#RUN apk add --no-cache git curl
WORKDIR /workspace
