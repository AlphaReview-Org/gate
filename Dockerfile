# The AlphaReview verifier image: the builder program plus pinned toolchains.
# The same image runs an author's self-check and AlphaReview's own rebuild.
FROM ubuntu:24.04

LABEL org.opencontainers.image.source="https://github.com/AlphaReview-Org/gate" \
      org.opencontainers.image.description="AlphaReview verifier: Lean 4, Coq, Z3, TeX and the builder program" \
      org.opencontainers.image.licenses="NOASSERTION"

ARG BUILDER_VERSION=v0.2.3
ARG BUILDER_SHA256=c4ba40cc25b8a488449982a81ebcc6af9a3e32fd8aa5b53ffbb2f92d2fe9ffda
ARG LEAN_TOOLCHAIN=leanprover/lean4:v4.33.1

ENV DEBIAN_FRONTEND=noninteractive ELAN_HOME=/opt/elan PATH=/opt/elan/bin:$PATH LANG=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git make bubblewrap ghostscript z3 coq \
      latexmk texlive-latex-recommended texlive-latex-extra texlive-fonts-recommended texlive-science \
    && rm -rf /var/lib/apt/lists/*

RUN curl -sSfL https://elan.lean-lang.org/elan-init.sh | sh -s -- -y --no-modify-path --default-toolchain "$LEAN_TOOLCHAIN" \
    && chmod -R a+rX /opt/elan && lean --version && lake --version

# The builder is released as a binary on this repository and pinned by hash.
RUN curl -sSfL -o /usr/local/bin/builder \
      "https://github.com/AlphaReview-Org/gate/releases/download/builder-${BUILDER_VERSION}/builder-linux-amd64" \
    && echo "${BUILDER_SHA256}  /usr/local/bin/builder" | sha256sum -c - \
    && chmod 755 /usr/local/bin/builder && builder version

RUN coqc --version && z3 --version && gs --version && latexmk --version | head -2
