# OpenSearch: ReadyStack build kit

The offline build kit for the Docker image `readystack/opensearch:3.9.0-CE-ubuntu24.04-r7`. It holds what the image is built from (upstream source, base images, toolchain, pinned dependencies) and the documents, so the image can be rebuilt with no network access (`docker build --network=none`).

- Release: [3.9.0-CE-ubuntu24.04-r7](https://github.com/readystack-dev/opensearch/releases/tag/3.9.0-CE-ubuntu24.04-r7)
- Image: [`docker.io/readystack/opensearch:3.9.0-CE-ubuntu24.04-r7`](https://hub.docker.com/r/readystack/opensearch/tags), manifest digest `sha256:a094681b3c747c44cdfb0f02394892832573833d8a28a8bdb0166b181b701d20`
- Product page: https://readystack.dev/products/opensearch
- Defects: this repository's Issues (defects recorded from 25 November 2026 on) and https://readystack.dev/defects.html?product=opensearch

OpenSearch is distributed under its upstream licence (Apache-2.0); the kit contains upstream's source under that licence, and each vendored component under its own.

## Download

From the [3.9.0-CE-ubuntu24.04-r7 release](https://github.com/readystack-dev/opensearch/releases/tag/3.9.0-CE-ubuntu24.04-r7): `ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r7.tar.gz` (1.1 GB), SHA-256 `421b684a6450c9bdddc51dd248e1db545725010fff756ca2f2182ffab98fcd20`.

```sh
sha256sum --check --ignore-missing SHA256SUMS
```

## Verify and rebuild

The rebuild statement is signed with the ReadyStack release key. Check the signature before you rely on it:

```sh
cosign verify-blob --key https://readystack.dev/keys/cosign.pub \
  --bundle ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r7.rebuild.json.sigstore ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r7.rebuild.json
```

Unpack with `-p` so file modes are kept, then follow the kit's own README.md and docs/REBUILD.md:

```sh
tar -xpzf ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r7.tar.gz
cd 3.9.0-CE-ubuntu24.04-r7
less README.md docs/REBUILD.md
```

The build trail (`ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r7.trail.json`, signed the same way, and its Markdown copy) records how this release was built and checked.

## This repository

`recipe/` holds the kit's recipe files (Dockerfiles, build scripts, pins) as published at https://readystack.dev/products/opensearch/recipe. The complete kit is the release download. Each release is a tag here.
