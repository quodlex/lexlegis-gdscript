expect_exit 2
expect_no_json
grep -q 'after ran' "$HOOK_LOG" || fail "after_run did not run"
