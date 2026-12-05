FROM golang:1.27.4@sha256:6c84d962396dfb090cedb41e7ec9e9f979888641bb159a317a2bcb11c4f99bd5 AS builder

# The version the binary reports; our image tags start with it. Bump it with every change to the
# exporter's behaviour, so the tag tells which behaviour an image has.
ARG VERSION=1.7.3
ENV PKG=github.com/resmoio/kubernetes-event-exporter/pkg

ADD . /app
WORKDIR /app
RUN CGO_ENABLED=0 GOOS=linux GO11MODULE=on go build -ldflags="-s -w -X ${PKG}/version.Version=${VERSION}" -a -o /main .

FROM gcr.io/distroless/static:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5

# The source commit; the build pipeline passes it (ravnurv2development .woodpecker/build-eventexporter.yaml).
ARG REVISION
LABEL org.opencontainers.image.source="https://github.com/Ravnur-Inc/kubernetes-event-exporter" \
      org.opencontainers.image.revision="${REVISION}"

COPY --from=builder --chown=nonroot:nonroot /main /kubernetes-event-exporter

# https://github.com/GoogleContainerTools/distroless/blob/main/base/base.bzl#L8C1-L9C1
USER 65532

ENTRYPOINT ["/kubernetes-event-exporter"]
