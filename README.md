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

## Status: not usable yet

- The container image `ghcr.io/alphareview-org/gate` has **not been published**. Until it is, the workflow fails at its first step.
- There is no `v1` tag yet.
- `Dockerfile` is the definition the image will be built from. It builds the verifier program from the AlphaReview platform source, which is not in this repository, so it cannot be built from here alone.

## What the check does

1. Runs the paper's own build command. It must succeed.
2. Starts again from a clean copy and, with its own commands: builds the Lean project, replays it through the Lean kernel, reads the axioms under each claimed theorem, compiles the Coq files and prints their assumptions, runs each Z3 file, and compiles the paper without shell escape.

A Lean proof passes only if it depends on nothing beyond `propext`, `Classical.choice` and `Quot.sound`. A Coq proof passes only if it has no assumptions.
