# =====================================================================
# SCRATCH/VALIDATION BUILD (assemble_kit docker build .); identical recipe to Dockerfile.offline.pinned, builds from vendored/. The hermetic --network=none build uses Dockerfile.offline.pinned. (opensearch, repackage of the official
# Apache-2.0 tarball). Run by build_kit's L-009 buildx:
#   docker buildx build --builder readystack-builder-max --network=none
#     --attest type=provenance,mode=max --attest type=sbom --push <git-context>
#
# Pinned-public-base + fully-vendored model (no network at build):
#   - ubuntu pinned BY DIGEST (cache-warm; RUN steps --network=none hermetic)
#   - vendored/debs               : apt CVE dist-upgrade closure + system
#                                   OpenJDK 21 + runtime pkgs, dpkg offline
#   - vendored/opensearch-src/... : the ALREADY-PATCHED OpenSearch tree
#                                   (patch-tree.sh: bundled JDK dropped, unused
#                                   security plugins removed, vulnerable jars
#                                   raised to version floors)
# The proven 0-fixable recipe is docs/OPENSEARCH_BUILDOUT.md.
# =====================================================================
FROM ubuntu:24.04@sha256:261d8cb462e9e7dba34577fd5e443220b1d9cc650157958bbab4523a5c5124e2
ARG SOURCE_DATE_EPOCH=1796335285
ENV DEBIAN_FRONTEND=noninteractive TZ=UTC LANG=C.UTF-8 LC_ALL=C.UTF-8

# Offline apt: dpkg-install the vendored closure (CVE dist-upgrade + OpenJDK 21
# + curl/tzdata). Two passes + configure-a resolve inter-deb ordering, no network.
# The passes hide dpkg's errors, so every vendored deb is then checked installed at
# its vendored version: one that did not land would ship the base's older package.
# ca-certificates-java stamps every cacerts entry with the time it was added: the only difference in this
# layer between the published image and its rebuild (chain 542). kitforge-jks-sde.java dates them
# SOURCE_DATE_EPOCH. The logs and caches dpkg leaves are removed in the SAME layer (a later RUN only hides them).
# The CVE minimums of strategies/opensearch.json apt_refresh (apt, libapt-pkg6.0t64) fail the build if the vendored
# closure predates the fixed packages: a stale vendored/debs would otherwise ship the base's apt 2.8.3 (3.9.0-r3).
# vendored/debs, kitforge-jks-sde.java: bind-mounted (read-only), so never a layer of the image (kit migration vendored-bind-mount)
RUN --mount=type=bind,source=vendored/debs,target=/tmp/debs --mount=type=bind,source=kitforge-jks-sde.java,target=/tmp/kitforge-jks-sde.java \
    dpkg -i /tmp/debs/*.deb 2>/dev/null || true; \
    dpkg -i /tmp/debs/*.deb 2>/dev/null || true; \
    dpkg --configure -a; \
    bad=0; for d in /tmp/debs/*.deb; do p=$(dpkg-deb -f "$d" Package); v=$(dpkg-deb -f "$d" Version); \
      case "$(dpkg-query -W -f='${Version} ${db:Status-Abbrev}' "$p" 2>/dev/null)" in "$v ii"*) ;; \
        *) echo "vendored deb did not install: $p $v" >&2; bad=1 ;; esac; done; \
    for m in apt=2.8.4ubuntu0.1 libapt-pkg6.0t64=2.8.4ubuntu0.1; do p=${m%%=*} v=${m#*=}; \
      dpkg --compare-versions "$(dpkg-query -W -f='${Version}' "$p" 2>/dev/null)" ge "$v" || \
        { echo "$p is below $v, the CVE minimum of strategies/opensearch.json apt_refresh" >&2; bad=1; }; done; \
    rm -rf /var/lib/apt/lists/* /var/log/dpkg.log /var/log/alternatives.log /var/log/apt \
           /var/cache/ldconfig/aux-cache /var/cache/fontconfig; \
    [ "$bad" = 0 ] && \
    java -XX:-UsePerfData /tmp/kitforge-jks-sde.java /etc/ssl/certs/java/cacerts "${SOURCE_DATE_EPOCH:?}" changeit

# Non-root user (OpenSearch REFUSES to run as root). Auto UID (L-049).
RUN groupadd -r opensearch && useradd -r -g opensearch -d /opt/opensearch -s /bin/false opensearch

# Lay down the pre-patched Grade-A OpenSearch tree (already: no bundled JDK, no
# security plugins, jar floors applied, single-node config baked in).
# The data directory is part of the image, owned by opensearch: the tarball has none, so the documented
# `-v opensearch-data:/opt/opensearch/data` mounted a volume Docker created root-owned (a new named volume takes the
# owner of the image directory it covers) and the non-root node died with AccessDeniedException in NodeEnvironment
# (chain 542 run-command smoke, 2026-10-17). These are strategy.runtime_dirs, which a hand kit does not read.
# No `bin/opensearch --version` here: OPENSEARCH_JAVA_HOME is set only below, so it never found a JVM and printed nothing.
# vendored/opensearch-src/opensearch-patched.tar.gz: bind-mounted (read-only), so never a layer of the image (kit migration vendored-bind-mount)
# The k-NN plugin's nmslib library is AVX-512 code that kills the JVM with SIGILL on load on any CPU without AVX-512
# (patch-tree.sh, chain 907): a vendored tree that still carries it predates that recipe, so the build fails here.
RUN --mount=type=bind,source=vendored/opensearch-src/opensearch-patched.tar.gz,target=/tmp/os.tgz \
    mkdir -p /opt && tar -xzf /tmp/os.tgz -C /opt && \
    mkdir -p /opt/opensearch/data /opt/opensearch/logs && \
    { [ ! -e /opt/opensearch/plugins/opensearch-knn/lib/libopensearchknn_nmslib.so ] || \
      { echo "vendored tree carries libopensearchknn_nmslib.so (AVX-512 only): vendor again with patch-tree.sh" >&2; exit 1; }; } && \
    chown -R opensearch:opensearch /opt/opensearch

# LD_LIBRARY_PATH: where the k-NN and neural-search plugins' native libraries are found (upstream's own image sets the
# same two directories; the JVM's java.library.path is built from it). Without it the first vector written to a faiss
# index (the default k-NN engine) stops the node: UnsatisfiedLinkError "no opensearchknn_faiss in java.library.path",
# then "fatal error in thread [write], exiting" (3.9.0-CE-ubuntu24.04-r3 on <redacted: internal host>, 2026-11-09).
ENV OPENSEARCH_JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64 \
    OPENSEARCH_PATH_CONF=/opt/opensearch/config \
    OPENSEARCH_JAVA_OPTS="-Xms1g -Xmx1g" \
    DISABLE_INSTALL_DEMO_CONFIG=true \
    LD_LIBRARY_PATH=/opt/opensearch/plugins/opensearch-knn/lib:/opt/opensearch/plugins/opensearch-neural-search/lib

# >>> readystack OCI labels: strategies/opensearch.json image_labels plus the standard OCI labels,
# the set a generated kit carries (gen_dockerfile.label_lines). Written by scripts/kit_migrations.py;
# scripts/retarget.py re-renders it with every retarget. Never edit it by hand.
LABEL org.opencontainers.image.title="OpenSearch"
LABEL org.opencontainers.image.description="OpenSearch 3.9.0 Community Edition: the Apache-2.0 search and analytics engine on Ubuntu 24.04 and the system OpenJDK 21, repackaged by ReadyStack"
LABEL org.opencontainers.image.version="3.9.0-CE-ubuntu24.04-r10"
LABEL org.opencontainers.image.licenses="Apache-2.0"
LABEL org.opencontainers.image.source="https://github.com/readystack-dev/opensearch"
LABEL org.opencontainers.image.vendor="ReadyStack.dev"
LABEL readystack.product="opensearch"
LABEL readystack.edition="CE"
LABEL readystack.build_method="kit-prebuilt-tarball"
LABEL readystack.open_source_note="Apache-2.0 OSS fork of Elasticsearch (which went SSPL/Elastic-License); repackaged from the official Apache tarball, hardened + jar-CVE-patched to Grade A"
LABEL org.opencontainers.image.revision="4ee42a94e87f66fbf1e62a9871b1b87f91e02472"
LABEL readystack.upstream.source="https://github.com/opensearch-project/OpenSearch"
LABEL org.opencontainers.image.url="https://readystack.dev/products/opensearch"
LABEL org.opencontainers.image.documentation="https://github.com/readystack-dev/opensearch#readme"
LABEL org.opencontainers.image.authors="ReadyStack <contact@readystack.dev>"
# <<< readystack OCI labels

HEALTHCHECK --interval=30s --timeout=10s --start-period=45s --retries=5 \
  CMD curl -fsS http://127.0.0.1:9200/_cluster/health >/dev/null || exit 1

USER opensearch
WORKDIR /opt/opensearch
EXPOSE 9200 9300
ENTRYPOINT ["/opt/opensearch/bin/opensearch"]
