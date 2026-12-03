#!/usr/bin/env bash
set -Eeuo pipefail

[ -f versions.json ] # run "versions.sh" first

cd "$(dirname "$(readlink -f "$BASH_SOURCE")")"

jqt='.jq-template.awk'
if [ -n "${BASHBREW_SCRIPTS:-}" ]; then
	jqt="$BASHBREW_SCRIPTS/jq-template.awk"
elif [ ! -f "$jqt" ] || [ "$BASH_SOURCE" -nt "$jqt" ]; then
	# https://github.com/docker-library/bashbrew/blob/master/scripts/jq-template.awk
	wget -qO "$jqt" 'https://github.com/docker-library/bashbrew/raw/9f6a35772ac863a0241f147c820354e4008edf38/scripts/jq-template.awk'
fi

# docker-cluster and k8s-cluster always follow the highest version in versions.json
# ex: 6.0 wins over 5.6 and 4.6
version="$(
	jq -r 'to_entries[] | [.value.version, .key] | @tsv' versions.json \
		| sort -rV \
		| head -n 1 \
		| cut -f 2
)"
[ -n "$version" ]
export version

generated_warning() {
	printf '#\n# NOTE: THIS FILE IS GENERATED VIA "apply-cluster-templates.sh"\n#\n# PLEASE DO NOT EDIT IT DIRECTLY.\n#\n\n'
}

rendered=''
trap 'rm -f "$rendered"' EXIT

while IFS= read -r template; do
	output="${template%.template}"
	echo "processing $output ..."
	rendered="$(mktemp)"
	{
		generated_warning
		# normalize to LF first so the result does not depend on the host platform
		tr -d '\r' < "$template" | gawk -f "$jqt"
	} > "$rendered"
	if [[ "$(od -An -tx1 "$template")" == *0d* ]]; then
		sed 's/$/\r/' "$rendered" > "$output"
		rm -f "$rendered"
	else
		mv "$rendered" "$output"
	fi
	chmod 644 "$output"
done < <(find docker-cluster k8s-cluster -type f -name '*.template' | sort)
