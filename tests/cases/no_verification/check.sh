expect_exit 1
expect_jq '.laws[0].reason == "vacuous" and .laws[0].steps == []'
expect_jq '.laws[0].message | contains("verified nothing")'
