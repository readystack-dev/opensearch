# Provenance — OpenSearch (`3.9.0-CE-ubuntu24.04-r8`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/opensearch-project/OpenSearch
- Upstream release: `3.9.0` (commit `4ee42a94e87f66fbf1e62a9871b1b87f91e02472`), the revision upstream built its prebuilt release artifact from
- Release artifact: https://artifacts.opensearch.org/releases/bundle/opensearch/3.9.0/opensearch-3.9.0-linux-x64.tar.gz (sha256 `f52702238e4c3b331f19178008c24939a18f7d2df3107934b6090934406ecb12`); repackaged, not compiled
- Source tree: `2ae217a7cfe15e67871dcb85116f6032694851802f619e60e9921326333b0902` over 19243 files [`docs/provenance/SOURCE_TREE_HASH.json`] — upstream's tree at that revision, cloned for the licence and Community Edition audit; the image is not built from it
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `kit-prebuilt-tarball`; base image `ubuntu:24.04`
- Built with `--network=none` from the vendored upstream release artifact (upstream's binaries, repackaged rather than compiled), dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1795543323` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/opensearch:3.9.0-CE-ubuntu24.04-r8` — index digest `sha256:0ddc3331ce40fc9196d0de294a7d0cb6149e5a22b17a083305b02659960808e0` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:46a266e4fb5c6cf62ffc65ceba58c49392c93eecd9d738385d1f6411e62415e9` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/opensearch:3.9.0-CE-ubuntu24.04-r8`

## Pinned inputs, and why

- 18 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 1, image digests 1, dependency versions readystack sets 8, files the vendor stage downloads 1, pins in the kit's dockerfiles 2, readystack's build engine 1, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r8.trail.json`, published beside this archive and signed with the release key (`ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r8.trail.json.sigstore`), and readable at https://readystack.dev/products/opensearch/trail/3.9.0-CE-ubuntu24.04-r8.

