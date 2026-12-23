# The verifier image: the builder program plus pinned toolchains. The same
# image runs the author's self-check and the house build.
# NOT YET BUILT OR TESTED: written before a container runtime was available.
FROM golang:1.27 AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o /out/builder ./cmd/builder

FROM ubuntu:24.04
ARG LEAN_TOOLCHAIN=leanprover/lean4:v4.33.1
ENV DEBIAN_FRONTEND=noninteractive ELAN_HOME=/opt/elan PATH=/opt/elan/bin:$PATH
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git make bubblewrap ghostscript z3 coq \
      latexmk texlive-latex-recommended texlive-latex-extra texlive-fonts-recommended texlive-science \
    && rm -rf /var/lib/apt/lists/*
RUN curl -sSf https://elan.lean-lang.org/elan-init.sh | sh -s -- -y --no-modify-path --default-toolchain "$LEAN_TOOLCHAIN" \
    && lean --version
COPY --from=build /out/builder /usr/local/bin/builder
