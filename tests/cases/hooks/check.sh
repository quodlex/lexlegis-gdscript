expect_exit 0
before=$(grep -c '^before$' "$HOOK_LOG"); after=$(grep -c '^after$' "$HOOK_LOG"); runs=$(jq '.laws[0].runs' "$json")
[ "$before" = "$after" ] || fail "before_run ran $before times, after_run $after"
[ "$before" -ge "$runs" ] || fail "hooks ran $before times for $runs runs"
