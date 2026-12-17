#!/usr/bin/env bash
# Tests for the calculator.   Usage: bash test.sh PATH_TO_PROGRAM
# Prints PASS for each test and stops with exit code 1 at the first failure.

program=$1

if [ -z "$program" ]; then
    echo "Usage: bash test.sh PATH_TO_EXECUTABLE"
    exit 1
fi
if [ ! -x "$program" ]; then
    echo "Executable missing or not executable: $program"
    exit 1
fi

# check EXPECTED OPERATION A B: runs the program and compares what it prints
check() {
    expected=$1
    shift
    actual=$("$program" "$@")
    if [ "$actual" != "$expected" ]; then
        echo "FAIL: $* expected $expected, got $actual"
        exit 1
    fi
    echo "PASS: $*"
}

check 100 add 1 99
check -3  add -5 2
check 0   add 0 0
check 7   sub 10 3
check -7  sub 3 10
check 0   sub 5 5

# Wrong input must be refused (the program must exit with a non-zero code)
if "$program" add 2 > /dev/null; then
    echo "FAIL: missing input accepted"
    exit 1
fi
echo "PASS: rejects missing input"

if "$program" mul 2 3 > /dev/null; then
    echo "FAIL: invalid input accepted"
    exit 1
fi
echo "PASS: rejects invalid input"

echo "All 8 tests passed."
