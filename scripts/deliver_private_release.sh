#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${GH_TOKEN:?A destination-scoped token is required}"
dest=shokiogawa/natumori-release-delivery
platform="$1"
src="$2"
[[ "$GITHUB_REPOSITORY" == shokiogawa/focus_app && "$GITHUB_EVENT_NAME" == push ]]
case "$platform:$GITHUB_REF" in
  android:refs/heads/store-signing/natumori-android) ext=aab ;;
  ios:refs/heads/ios-signing/natumori-store) ext=ipa ;;
  *) echo 'Unexpected platform or source branch' >&2; exit 1 ;;
esac
[[ "$src" == *."$ext" && -s "$src" ]]
tmp="$(mktemp -d "$RUNNER_TEMP/natumori-private.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
tag="natumori-$platform-$GITHUB_RUN_ID-a$GITHUB_RUN_ATTEMPT"
asset="natumori-$platform-${GITHUB_SHA:0:12}-$GITHUB_RUN_ID-a$GITHUB_RUN_ATTEMPT.$ext"
cp "$src" "$tmp/$asset"
sum="$(shasum -a 256 "$tmp/$asset" | awk '{print $1}')"
bytes="$(wc -c < "$tmp/$asset" | tr -d '[:space:]')"
(
  cd "$tmp"
  printf '%s  %s\n' "$sum" "$asset" > "$asset.sha256"
)
verify_destination() {
  gh api "repos/$dest" --jq 'select(.full_name == "shokiogawa/natumori-release-delivery" and .private == true and .visibility == "private" and .owner.login == "shokiogawa" and .archived == false) | .full_name' | grep -Fxq "$dest"
}
verify_destination
note="$(printf 'Private signed %s candidate. Not submitted to any store.\nSource commit: %s\nValidation: %s\nSHA-256: %s\n' "$platform" "$GITHUB_SHA" "$GITHUB_RUN_ID" "$sum")"
gh release create "$tag" "$tmp/$asset" "$tmp/$asset.sha256" --repo "$dest" --draft --title "$tag" --notes "$note" > /dev/null
id="$(gh api --paginate "repos/$dest/releases?per_page=50" --jq ".[] | select(.tag_name == \"$tag\" and .draft == true) | .id")"
[[ "$id" =~ ^[0-9]+$ ]]
releases="$(gh api "repos/$dest/releases/$id/assets" --jq ".[] | select(.name == \"$asset\") | [.state,.size,.digest] | @tsv")"
[[ "$releases" == "$(printf 'uploaded\t%s\tsha256:%s' "$bytes" "$sum")" ]]
verify_destination
echo "Verified hash and size in owner-only private delivery draft (release $id). No store upload."
