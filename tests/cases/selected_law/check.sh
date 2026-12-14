expect_exit 0
expect_jq '(.laws | length) == 1 and .laws[0].name == "a_passes"'
