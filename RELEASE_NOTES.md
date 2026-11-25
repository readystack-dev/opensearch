# OpenSearch 3.9.0 — ReadyStack release `3.9.0-CE-ubuntu24.04-r7`

Generated 2026-11-19 from this release's build records and strategy. Statements that come from a single record name it in brackets; the others come from this release's strategy and build log.

## Release

- **Image:** `readystack/opensearch:3.9.0-CE-ubuntu24.04-r7` (linux/amd64). Index digest `sha256:dcf889baf9fef8d89f7656aad6fb6df9a234299a0067e20b302395249ae82401` [`docs/provenance/LOCKED_DIGEST.txt`].
- **Image manifest digest:** `sha256:a094681b3c747c44cdfb0f02394892832573833d8a28a8bdb0166b181b701d20` [`TARGET_DIGEST.txt`].
- **Upstream:** OpenSearch 3.9.0 repackaged from upstream's prebuilt release artifact https://artifacts.opensearch.org/releases/bundle/opensearch/3.9.0/opensearch-3.9.0-linux-x64.tar.gz (sha256 `f52702238e4c3b331f19178008c24939a18f7d2df3107934b6090934406ecb12`), which upstream built from `3.9.0` of https://github.com/opensearch-project/OpenSearch; this build compiles none of upstream's code — upstream notes: https://github.com/opensearch-project/OpenSearch/releases/tag/3.9.0 [`docs/provenance/BUILD_RECIPE.json`].
- **Base image:** `ubuntu:24.04`; runtime user `opensearch`.
- **Build:** `kit-prebuilt-tarball`, built offline with `--network=none`.
- **Supersedes:** ReadyStack release `3.9.0-CE-ubuntu24.04-r6`.

## What changed in this release

- Upstream version unchanged (3.9.0); ReadyStack rebuild.
- OpenSearch 3.9.0 is unchanged from the release this supersedes (3.9.0-CE-ubuntu24.04-r6); this release rebuilds it. Changes: openjdk-21-jre-headless moves from 21.0.13.0.3+1-1~24.04.1 to 21.0.13.1+2-1~24.04.1 (USN-9156-1). Settings, ports and data volumes are those of 3.9.0-CE-ubuntu24.04-r6: replace the container with this image on the same volumes.

## Security status at release (measured 2026-11-19)

- **Docker Scout:** 0 fixable critical/high vulnerabilities; runs as `opensearch` (non-root); SBOM + provenance attestations present (SPDX SBOM + SLSA v1) [`docs/provenance/SCOUT_VERDICT.json`].
- **OSV cross-check:** no fixable critical/high vulnerability beyond Docker Scout's findings.
- **Signature:** cosign signature verified by ReadyStack's release gate before publishing; check it yourself with `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/opensearch:3.9.0-CE-ubuntu24.04-r7` (signatures are recorded in the public Sigstore transparency log).
- **ReadyStack release check at release:** passed (ReadyStack's own test, not a Docker Scout grade). Vulnerabilities are disclosed every day and the image never changes, so it is re-checked daily, beside Docker Scout's own dated grade, at https://readystack.dev/queue.

## Reproducibility

Rebuilds offline from this archive to the identical image digest `sha256:a094681b3c747c44cdfb0f02394892832573833d8a28a8bdb0166b181b701d20`: run `./BUILD_OFFLINE.sh`, then `./VERIFY_OFFLINE.sh` (add `--online` to confirm the Docker Hub tag holds the same digest). Before publishing, ReadyStack rebuilt the kit with `./BUILD_OFFLINE.sh` and compared the result with the published digest [`docs/provenance/REPRO_VERIFICATION.json`], then ran `./BUILD_OFFLINE.sh` and `./VERIFY_OFFLINE.sh` from this archive (without `--online`).

## Validation

- 4 of 4 use cases passed (4 authored) against the running image [`docs/validation/test-results.json`].

## Known issues

- None recorded.

## Defects fixed

- 8 problems found before release and fixed before it shipped (8 by review); each is listed in `docs/defects/defects.json`.

## Verify this archive

```
sha256sum -c CHECKSUMS.sha256
./BUILD_OFFLINE.sh && ./VERIFY_OFFLINE.sh --online
cosign verify --key https://readystack.dev/keys/cosign.pub readystack/opensearch:3.9.0-CE-ubuntu24.04-r7
```

ReadyStack records every signature in the public Sigstore transparency log (Rekor), so the command needs no extra flags.

