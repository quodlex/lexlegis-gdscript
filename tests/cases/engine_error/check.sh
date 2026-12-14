expect_exit 1
expect_jq ".laws[0].reason == \"error\" and .laws[0].steps[0].action == \"crash\""
