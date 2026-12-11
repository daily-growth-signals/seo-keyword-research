#!/usr/bin/env bash
# 先单独推送 main，再运行 bash scripts/release.sh vX.Y.Z。已有标签只做校验。
set -euo pipefail
cd "$(dirname "$0")/.."
tag=${1:?Provide a local release tag, e.g. v2.0.0}
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 2
repo=daily-growth-signals/seo-keyword-research
[[ $(git remote get-url --push origin) =~ ^(git@github(-secondary)?:|https://github\.com/)daily-growth-signals/seo-keyword-research(\.git)?$ ]] || exit 2
sha=$(git rev-parse "refs/tags/$tag^{commit}")
remote=$(git ls-remote origin refs/heads/main "refs/tags/$tag" "refs/tags/$tag^{}")
ref_sha() { awk -v ref="$1" '$2==ref {print $1}' <<<"$remote"; }
existing=$(ref_sha "refs/tags/$tag")
if [[ -z $existing ]]; then
  [[ $(ref_sha refs/heads/main) == "$sha" && $(git rev-parse HEAD) == "$sha" && -z $(git status --porcelain) ]] ||
    { echo "Push main separately and tag its clean HEAD first." >&2; exit 1; }
  python3 scripts/package.py "$tag"
  [[ $(gh api "repos/$repo/actions/workflows/release.yml" --jq .state) == active ]] ||
    { echo "Wait for GitHub to register release.yml." >&2; exit 1; }
  git push --no-follow-tags origin "refs/tags/$tag"
else
  peeled=$(ref_sha "refs/tags/$tag^{}")
  [[ ${peeled:-$existing} == "$sha" ]] || { echo "Remote tag conflict" >&2; exit 1; }
fi
url="https://github.com/$repo/releases/latest/download/seo-keyword-research.zip"
git show "$sha:README.md" | grep -F "($url)" >/dev/null
for attempt in {1..12}; do
  digest=$(gh api "repos/$repo/releases/latest" --jq 'select(.tag_name=="'"$tag"'") | .assets[] | select(.name=="seo-keyword-research.zip") | .digest' 2>/dev/null || true)
  if [[ $digest == sha256:* ]] && actual=$(curl -fsSL --max-time 30 "$url" | shasum -a 256 | awk '{print $1}') && [[ $digest == "sha256:$actual" ]]; then
    echo "Verified $tag $url"
    exit 0
  fi
  sleep 5
done
echo "Check https://github.com/$repo/actions/workflows/release.yml and run the workflow on tag $tag if missing." >&2
exit 1
