#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

for run in first second; do
  git clone --quiet --no-local --depth 1 "$root" "$scratch/$run"
  (
    cd "$scratch/$run"
    yarn install --immutable
    yarn pack --out "$scratch/$run.tgz"
  )
  rm -rf -- "$scratch/$run"
  mkdir "$scratch/$run"
  tar -xzf "$scratch/$run.tgz" -C "$scratch/$run"
done

diff -qr "$scratch/first/package" "$scratch/second/package"
cmp "$scratch/first.tgz" "$scratch/second.tgz"
sha256sum "$scratch/first.tgz" "$scratch/second.tgz"

commit=$(git -C "$root" rev-parse HEAD)
url=https://reproducibility.invalid/client.git
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0="url.file://$root.insteadOf"
export GIT_CONFIG_VALUE_0="$url"

for run in first second; do
  consumer="$scratch/consumer-$run"
  mkdir "$consumer"
  printf '{"name":"client-reproducibility-test","private":true,"packageManager":"yarn@4.17.1","dependencies":{"hypothesis":"%s#commit=%s"}}\n' \
    "$url" "$commit" > "$consumer/package.json"
  printf 'nodeLinker: node-modules\nenableGlobalCache: false\nenableMirror: false\napprovedGitRepositories:\n  - %s\n' \
    "$url" > "$consumer/.yarnrc.yml"
  if [[ "$run" == first ]]; then
    (cd "$consumer" && corepack yarn install --no-immutable)
  else
    cp "$scratch/consumer-first/yarn.lock" "$consumer/yarn.lock"
    (cd "$consumer" && corepack yarn install --immutable)
  fi
  diff -qr "$scratch/first/package/build" "$consumer/node_modules/hypothesis/build"
done
cmp "$scratch/consumer-first/yarn.lock" "$scratch/consumer-second/yarn.lock"
