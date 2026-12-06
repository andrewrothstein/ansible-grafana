#!/usr/bin/env sh
set -e
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT
MIRROR=https://dl.grafana.com/oss/release

dl() {
    ver=$1
    os=$2
    arch=$3
    archive_type=${4:-tar.gz}
    platform="${os}-${arch}"
    file="grafana-${ver}.${platform}.${archive_type}"
    url="${MIRROR}/${file}"
    # upstream publishes one <archive>.sha256 per archive
    lsum="${DIR}/${file}.sha256"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lsum" "${url}.sha256"
    sum=$(awk 'NR == 1 {print $1}' "$lsum")
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 in ${url}.sha256" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1
    printf "  '%s':\n" "$ver"
    dl "$ver" darwin amd64
    dl "$ver" linux amd64
    dl "$ver" linux arm64
    dl "$ver" windows amd64 zip
}

for v in "${@:-13.3.2}"; do
    dl_ver "$v"
done
