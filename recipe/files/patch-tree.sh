#!/bin/sh
# =====================================================================
# patch-tree.sh <opensearch-dir> <jar-cache-dir>
#
# The ONE recipe that turns upstream's extracted Apache-2.0 tarball into the
# tree we ship. Dockerfile.vendor runs it (online); run it by hand on an
# extracted tarball to see exactly what the vendor stage will do.
#
#  1. Drop the bundled JDK (the image runs the dist-upgraded system OpenJDK 21;
#     every 3.9.0 class file targets Java 21 or lower) and REMOVE the two
#     security plugins (removed, not disabled: plugins.security.disabled is a
#     setting the plugin itself registers, so it aborts boot once the plugin
#     is gone). docs/OPENSEARCH_BUILDOUT.md.
#     Also REMOVE the k-NN plugin's nmslib engine library (2026-11-09, chain 907): upstream's x64 build compiles
#     it for its own build host's CPU (k-NN scripts/build.sh rebuilds it without the x86-64 flag it sets first,
#     so nmslib's CMakeLists falls back to -march=native), and the 3.9.0 copy is AVX-512 code throughout: a
#     static constructor runs an EVEX instruction (vpbroadcastq xmm0,rax at +0x61f0a) the moment it is loaded,
#     so the JVM dies of SIGILL on any CPU without AVX-512, including every build host (measured on <redacted: internal host>
#     and <redacted: internal host>). OpenSearch 3.x refuses new nmslib indexes (400 "cannot be used for new index creation"),
#     so only an index created by 2.x with the nmslib engine ever loads it. The faiss and lucene engines,
#     and faiss's per-CPU builds, stay.
#  2. Jar overlays as VERSION FLOORS. A bundled jar is replaced only when its
#     version is LOWER than the floor, and only on the floor's major line; an
#     equal or newer jar is kept. The 3.7.0 kit replaced every
#     jackson-databind-2.*, jackson-core-* and netty-*-4.2.* unconditionally:
#     on 3.9.0, which ships jackson 2.22.2 / 3.2.2 and netty 4.2.18.Final, that
#     would have DOWNGRADED them to 2.21.4 / 3.1.4 / 4.2.16.Final.
#  3. Single-node config (discovery.type, network.host).
#
# The floors come from syft + grype run on the real 3.9.0 tarball with jdk/
# and the two security plugins removed (2026-10-10, grype DB 2026-10-10):
# every fixable finding, raised to the newest release of the fixed line.
# Each overlay jar is pinned by sha256 (checked against Maven Central's .sha1
# and .sha512 when pinned). Netty needs no overlay on 3.9.0 (4.2.18.Final is
# past every netty fix grype knows); the 3.7.0 netty overlay is gone.
# guava (2026-10-27): CVE-2026-102554 / GHSA-xxph-c9ww-hj94 (high) is fixed only in 33.7.2-jre, and six directories
# bundle an older copy (opensearch-ml 32.1.3, transport-grpc and performance-analyzer 33.2.1, opensearch-sql 33.3.0,
# anomaly-detection 33.5.0, search-relevance 33.7.1). Every guava class, method and field the other jars of each
# directory reference (their class files' constant pools, 896 references in all) exists in 33.7.2-jre; the same check
# finds 3 missing against guava 19.0 in opensearch-sql, so it sees removals. 33.7.2 declares failureaccess 1.0.3; the
# 1.0.1/1.0.2 copies beside it already hold the four internal classes it uses, so they stay.
# =====================================================================
set -eu
OS_DIR=${1:?usage: patch-tree.sh <opensearch-dir> <jar-cache-dir>}
CACHE=${2:?usage: patch-tree.sh <opensearch-dir> <jar-cache-dir>}
M=${MAVEN_CENTRAL:-https://repo1.maven.org/maven2}
[ -f "$OS_DIR/config/opensearch.yml" ] || { echo "patch-tree: $OS_DIR is not an OpenSearch tree" >&2; exit 2; }
mkdir -p "$CACHE"
LIST=$(mktemp)
trap 'rm -f "$LIST"' EXIT

# --- 1) bundled JDK + the two security plugins + k-NN's AVX-512 nmslib library -
rm -rf "$OS_DIR/jdk" "$OS_DIR/plugins/opensearch-security" "$OS_DIR/plugins/opensearch-security-analytics"
rm -f "$OS_DIR/plugins/opensearch-knn/lib/libopensearchknn_nmslib.so"

# lower A B: true when version A sorts strictly before version B.
lower() { [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -n 1)" = "$1" ]; }

# fetch GROUP-PATH ARTIFACT VERSION SHA256: download once into the cache, verify, set FETCHED.
fetch() {
  FETCHED="$CACHE/$1/$2-$3.jar"
  if [ ! -f "$FETCHED" ]; then
    mkdir -p "$CACHE/$1"
    curl -fsSL "$M/$1/$2/$3/$2-$3.jar" -o "$FETCHED.part"
    mv "$FETCHED.part" "$FETCHED"
  fi
  echo "$4  $FETCHED" | sha256sum -c - >/dev/null || { echo "patch-tree: sha256 mismatch for $1/$2-$3.jar" >&2; exit 1; }
}

# --- 2) jar overlays (version floors) --------------------------------------
# group-path                artifact              major  floor    sha256  [version suffix]
# jackson 2.x (com.fasterxml) and 3.x (tools.jackson) are separate lines with separate floors; databind and core
# move together (annotations stays at 2.22, unversioned past 2.20, and is not affected).
# The jline family moves as one (3.21.0 in opensearch-ml -> 3.30.17); jline-native is new in 3.24+ (see companions).
# major is a find -name glob: guava's 3[23] reaches opensearch-ml's 32.1.3 too. A suffix column names the flavour
# guava carries in its version (33.7.2-jre): a jar without it (the -android flavour) is not ours.
n_over=0; n_keep=0
while read -r grp art major floor sha sfx; do
  case "$grp" in ''|'#'*) continue ;; esac
  find "$OS_DIR" -type f -name "$art-$major.*.jar" | sort > "$LIST"
  while read -r jar; do
    v=$(basename "$jar" .jar); v=${v#"$art-"}
    if [ -n "$sfx" ]; then
      case "$v" in *"$sfx") v=${v%"$sfx"} ;; *) continue ;; esac
    fi
    case "$v" in *[!0-9A-Za-z.]*) continue ;; esac   # a classifier jar or a longer artifact name: not ours
    if lower "$v" "$floor"; then
      fetch "$grp" "$art" "$floor$sfx" "$sha"
      rm -f "$jar"
      cp "$FETCHED" "$(dirname "$jar")/"
      echo "overlay ${jar#"$OS_DIR"/}  $v -> $floor"
      n_over=$((n_over + 1))
    else
      echo "keep    ${jar#"$OS_DIR"/}  ($v >= floor $floor)"
      n_keep=$((n_keep + 1))
    fi
  done < "$LIST"
done <<'EOF'
com/fasterxml/jackson/core  jackson-databind      2  2.22.3   556db5439e206114346043f68d200497dc96a0bca62a360a81784092ebd0e0a9
com/fasterxml/jackson/core  jackson-core          2  2.22.3   8a501126a385b25841915d839508f8a66e2a0dbc8a6709d055ef3b3e852b094c
tools/jackson/core          jackson-databind      3  3.2.3    235b72436af983857e44efa42449f4f0a2c571e69d6c5d9dd1253ae7d192dcf2
tools/jackson/core          jackson-core          3  3.2.3    a0c17e7e665a5e95c82f5fb45c0fec2ae3dc556c80f0016452c9c84cd23f3817
org/jline                   jline-terminal        3  3.30.17  382ee369588cb014592e3bef08fbf3fbe47c8f76bdc5c5a7aeb1efb1506983f0
org/jline                   jline-terminal-jansi  3  3.30.17  27d609e0c56b6cab81ccf6caffb39a3723f282f093e982bcf3816c52b1a93aeb
org/jline                   jline-reader          3  3.30.17  6efae5be31bf8abca2c27ce4c406685c7726faff22416fe00932dce78f3cda8e
org/jline                   jline-style           3  3.30.17  aca9a3d5a35ef1c96c193f766735ca7a1a3cd23fff29e983d139f880aaf30215
org/jline                   jline-builtins        3  3.30.17  7bc9cac2bdaeb6e76facacf353fe2e2e3d7ff289ae06940c32b4846b978e62c2
org/jline                   jline-native          3  3.30.17  ddfd2cc87e60ffaf9646736d77d81a7a851020d74057069e86b474a066914085
org/jsoup                   jsoup                 1  1.23.2   e9d8c856856680427f096d156f02a414289985c930998fcb519ce5be39b42003
com/google/guava            guava                 3[23]  33.7.2  b530942257fb935f8b2cfaa5f8eb5bd59c555fd8e8d01b8ce98912e077ea606c  -jre
EOF

# Companions: a jar an overlaid version newly DEPENDS ON, added beside it when that directory has none.
# jline-terminal 3.24+ declares jline-native (compile scope); the 3.21.0 family opensearch-ml bundles predates it.
# trigger-jar                  group-path  artifact      version  sha256
while read -r trig grp art ver sha; do
  case "$trig" in ''|'#'*) continue ;; esac
  find "$OS_DIR" -type f -name "$trig.jar" | sort > "$LIST"
  while read -r jar; do
    d=$(dirname "$jar")
    if ls "$d/$art-"[0-9]*.jar >/dev/null 2>&1; then continue; fi
    fetch "$grp" "$art" "$ver" "$sha"
    cp "$FETCHED" "$d/"
    echo "add     ${d#"$OS_DIR"/}/$art-$ver.jar  (required by $trig)"
    n_over=$((n_over + 1))
  done < "$LIST"
done <<'EOF'
jline-terminal-3.30.17  org/jline  jline-native  3.30.17  ddfd2cc87e60ffaf9646736d77d81a7a851020d74057069e86b474a066914085
EOF
echo "patch-tree: $n_over jar(s) overlaid or added, $n_keep kept at or above their floor"

# --- 3) single-node config (once, so a re-run never duplicates a key) -------
grep -q '^discovery.type:' "$OS_DIR/config/opensearch.yml" ||
  printf '\ndiscovery.type: single-node\nnetwork.host: 0.0.0.0\n' >> "$OS_DIR/config/opensearch.yml"
