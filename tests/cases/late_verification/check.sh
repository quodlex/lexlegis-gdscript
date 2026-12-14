expect_exit 0
expect_jq '.laws[0].status == "passed" and (.laws[0] | has("reason") | not)'
