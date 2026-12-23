import ../unittest2

suite "abort":
  test "passing":
    check(1 + 1 == 2)

require(1 + 1 == 3)
