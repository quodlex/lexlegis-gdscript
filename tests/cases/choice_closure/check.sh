expect_exit 1
expect_jq '.laws[0].reason == "check" and (.laws[0].steps | length) <= 4 and (.laws[0].steps | last | .action) == "remove"'
steps=$(jq -c '.laws[0].steps' "$json"); seed=$(jq -r '.laws[0].seed' "$json")
LEXLEGIS_SEED=$seed run_again
[ "$(jq -c '.laws[0].steps' "$json")" = "$steps" ] || fail "replay gave other steps"
