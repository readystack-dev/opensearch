[![ReadyStack](https://readystack.dev/logo.svg)](https://readystack.dev)

**Stable, Open-source Releases, Automated** · [readystack.dev](https://readystack.dev)

[![Docker Hub](https://img.shields.io/badge/Docker%20Hub-readystack%2Fopensearch-2496ED?logo=docker&logoColor=white)](https://hub.docker.com/r/readystack/opensearch) [![Docker pulls](https://img.shields.io/docker/pulls/readystack/opensearch)](https://hub.docker.com/r/readystack/opensearch)

# OpenSearch: ReadyStack build kit

The offline build kit for the Docker image `readystack/opensearch:3.9.0-CE-ubuntu24.04-r11`. It holds what the image is built from (upstream source, base images, toolchain, pinned dependencies) and the documents, so the image can be rebuilt with no network access (`docker build --network=none`).

- Release: [3.9.0-CE-ubuntu24.04-r11](https://github.com/readystack-dev/opensearch/releases/tag/3.9.0-CE-ubuntu24.04-r11)
- Image: [`docker.io/readystack/opensearch:3.9.0-CE-ubuntu24.04-r11`](https://hub.docker.com/r/readystack/opensearch/tags), manifest digest `sha256:08a7553f8d01daf25c80b2c701091ebbc053c718182217fece8b8913a2d988cf`
- Product page: https://readystack.dev/products/opensearch
- Defects: this repository's Issues (defects recorded from 25 November 2026 on) and https://readystack.dev/defects.html?product=opensearch

## The image

Single container, JVM (system OpenJDK 21) search + analytics engine, foreground `bin/opensearch`. HTTP REST API on :9200, transport on :9300. Indices persist under /opt/opensearch/data. NO SQL DB, NO sidecar (single-node). This is the OpenSearch ENGINE only (OpenSearch Dashboards is a separate product). The lean CE image drops the bundled JDK (uses our dist-upgraded system OpenJDK 21), the two heavy security/security-analytics plugins and the k-NN plugin's nmslib engine library (upstream's build of it needs AVX-512). k-NN vector search uses the faiss engine (the default) or the lucene engine; OpenSearch 3.x itself refuses new nmslib indexes.

## Who uses OpenSearch and why

Developers and operations teams who need full-text search, log analytics or vector search over large amounts of data.

OpenSearch is an open-source search and analytics suite for full-text search, application monitoring, log analytics and vector search, with OpenSearch Dashboards for visualisation and management.

A typical use: An online store wants full-text search across its product catalogue. It indexes the catalogue in OpenSearch and sends shoppers' queries there; the same cluster also stores the shop's application logs, which the operations team explores in OpenSearch Dashboards.

From the upstream project's own description: https://github.com/opensearch-project/OpenSearch, https://docs.opensearch.org/latest/about/.

OpenSearch is distributed under its upstream licence (Apache-2.0); the kit contains upstream's source under that licence, and each vendored component under its own.

## Download

From the [3.9.0-CE-ubuntu24.04-r11 release](https://github.com/readystack-dev/opensearch/releases/tag/3.9.0-CE-ubuntu24.04-r11): `ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r11.tar.gz` (1.1 GB), SHA-256 `c739e0e7289e22cccd40d7e39c47b3d5f908b4efcba23ad5822db103864cfc2e`.

```sh
sha256sum --check --ignore-missing SHA256SUMS
```

## Verify and rebuild

The rebuild statement is signed with the ReadyStack release key. Check the signature before you rely on it:

```sh
cosign verify-blob --key https://readystack.dev/keys/cosign.pub \
  --bundle ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r11.rebuild.json.sigstore ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r11.rebuild.json
```

Unpack with `-p` so file modes are kept, then follow the kit's own README.md and docs/REBUILD.md:

```sh
tar -xpzf ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r11.tar.gz
cd 3.9.0-CE-ubuntu24.04-r11
less README.md docs/REBUILD.md
```

The build trail (`ReadyStack-opensearch-3.9.0-CE-ubuntu24.04-r11.trail.json`, signed the same way, and its Markdown copy) records how this release was built and checked.

## This repository

`recipe/` holds the kit's recipe files (Dockerfiles, build scripts, pins) as published at https://readystack.dev/products/opensearch/recipe. The complete kit is the release download. Each release is a tag here. How to report a vulnerability: [SECURITY.md](SECURITY.md).

## About ReadyStack

**Stable, Open-source Releases, Automated.** ReadyStack releases popular open-source apps every week with every available critical and high security fix applied, plus full documentation, reference data, tests and a build recipe that recreates each release bit-for-bit. Each release is rebuilt from its pinned inputs with the network off, checked against its published digest, signed, and scanned and graded again every day. The images and build kits are free, and ReadyStack is soon to be a nonprofit.

[readystack.dev](https://readystack.dev) · [All products](https://readystack.dev/products.html) · [Build kits on GitHub](https://github.com/readystack-dev) · [Defect log](https://readystack.dev/defects.html) · contact@readystack.dev

— ReadyStack · https://readystack.dev
