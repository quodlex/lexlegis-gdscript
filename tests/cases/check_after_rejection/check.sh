expect_exit 1
expect_jq '.laws[0].reason == "check" and (.laws[0].steps | length) == 1 and .laws[0].steps[0].action == "break" and .laws[0].steps[0].rejected == true'
