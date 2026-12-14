expect_exit 2
cmp -s "$json" "$scratch/before.txt" || fail "the file changed"
