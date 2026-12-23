# AlphaReview gate

The self-check that every paper repository submitted to [AlphaReview](https://alphareview.org) runs on its own commits.

A paper repository calls the reusable workflow in this repository from a job named `gate`:

```yaml
name: AlphaReview self-check
on: [push, workflow_dispatch]
jobs:
  gate:
    uses: AlphaReview-Org/gate/.github/workflows/gate.yml@v1
    permissions: { contents: read }
```

The workflow runs on the author's own runner, needs no secret, and uploads the build report and the compiled PDF as an artifact. A green run on the submitted commit is a condition for submitting. It is not evidence: AlphaReview rebuilds every submission itself from a clean copy.

Start from the [paper template](https://github.com/AlphaReview-Org/paper-template).

## How the image is made

`Dockerfile` installs Lean 4.33.1, Coq, Z3, TeX Live and Ghostscript on Ubuntu 24.04 and adds the verifier program `builder`, which is published as a binary under this repository's releases and pinned by hash. The `image` workflow builds it and publishes `ghcr.io/alphareview-org/gate`.

Limits today: Lean projects must have no dependencies (no Mathlib yet), and the only Lean version is 4.33.1.

## What the check does

1. Runs the paper's own build command. It must succeed.
2. Starts again from a clean copy and, with its own commands: builds the Lean project, replays it through the Lean kernel, reads the axioms under each claimed theorem, compiles the Coq files and prints their assumptions, runs each Z3 file, and compiles the paper without shell escape.

A Lean proof passes only if it depends on nothing beyond `propext`, `Classical.choice` and `Quot.sound`. A Coq proof passes only if it has no assumptions.
