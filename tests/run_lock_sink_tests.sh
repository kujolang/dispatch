#!/usr/bin/env bash
set -euo pipefail
KUJO_BIN="${KUJO_BIN:-kujo}"
mkdir -p tests/tmp
root="$(mktemp -d tests/tmp/lock-sink.XXXXXX)"
trap 'rm -r "$root"' EXIT
fixture=("$KUJO_BIN" run tests/fixtures/run_lock_workflow.kujo --)

for scenario in fresh matching conflict unavailable; do
	run_id="$("${fixture[@]}" prepare "$root")"
	marker="$root/$scenario"
	key="$run_id:work"
	case "$scenario" in
		fresh) ;;
		matching) printf %s "$key" > "$marker" ;;
		conflict) printf %s different > "$marker" ;;
		unavailable) touch "$root/file"; marker="$root/file/effect" ;;
	esac

	"${fixture[@]}" idempotent "$root" "$run_id" "$marker" > "$root/result.json"
	state="$root/$run_id/state.json"
	case "$scenario" in
		fresh|matching)
			jq -e '.ok == true' "$root/result.json" >/dev/null
			jq -e '.status == "completed"' "$state" >/dev/null
			printf %s "$key" | cmp - "$marker"
			;;
		conflict|unavailable)
			jq -e '.ok == false' "$root/result.json" >/dev/null
			jq -e '.status == "failed" and .steps[0].status == "failed"' "$state" >/dev/null
			if [[ "$scenario" == conflict ]]; then
				printf %s different | cmp - "$marker"
			else
				[[ ! -e "$marker" && -f "$root/file" ]]
			fi
			;;
	esac
	echo "Sink check passed: $scenario"
done
