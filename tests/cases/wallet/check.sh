expect_exit 1
expect_jq '.laws[0].name == "balance_never_negative" and .laws[0].status == "failed" and .laws[0].reason == "check"'
expect_jq '.laws[0].steps | last | .action == "withdraw"'
expect_jq '.laws[0].message == "balance is -1"'
# A second run with the reported seed gives the same steps.
steps=$(jq -c '.laws[0].steps' "$json")
seed=$(jq -r '.laws[0].seed' "$json")
LEXLEGIS_SEED=$seed run_again
[ "$(jq -c '.laws[0].steps' "$json")" = "$steps" ] || fail "replay with seed $seed gave other steps"
