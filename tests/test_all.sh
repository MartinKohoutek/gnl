#!/bin/bash

set -e
set -o pipefail

SIZES=(1 2 3 4 5 7 8 1024 1025 2048 2049 3071 3072 3073 4096)

SILENT=1

make_run()
{
	if [ "$SILENT" -eq 1 ]; then
		make "$@" > /dev/null
	else
		make "$@"
	fi
}

run_leaks()
{
	local passed=0
	local failed=0
	local failed_file
	local total
	local path
	local i
	local log

	for path in files/*; do
		[ -f "$path" ] || continue

		if ! total=$(./test_leaks "$path" 0 |
			sed -n 's/^mallocs=\([0-9]*\)$/\1/p') || [ -z "$total" ]; then
			echo "[FAIL] leaks/${path##*/}: could not get malloc count"
			failed=$((failed + 1))
			continue
		fi

		failed_file=0
		i=1
		while [ "$i" -le "$total" ]; do
			log=$(mktemp)

			if valgrind --leak-check=full \
				--show-leak-kinds=all \
				--errors-for-leak-kinds=all \
				--error-exitcode=42 \
				./test_leaks "$path" "$i" > /dev/null 2>"$log"
			then
				passed=$((passed + 1))
			else
				failed=$((failed + 1))
				failed_file=$((failed_file + 1))
				grep 'by .*get_next_line.*\.c:' "$log" | head -n 1 || true
			fi

			rm -f "$log"
			i=$((i + 1))
		done

		if [ "$failed_file" -eq 0 ]; then
			echo "[PASS] leaks/${path##*/} ($total malloc)"
		else
			echo "[FAIL] leaks/${path##*/} ($failed_file/$total failed)"
		fi
	done

	echo
	echo "================================"
	echo " Allocation failure test summary"
	echo "================================"
	echo "[PASS] $passed"
	echo "[FAIL] $failed"

	[ "$failed" -eq 0 ]
}

run_tests()
{
	local path

	for path in files/*; do
		[ -f "$path" ] || continue
		if ./test_basic "$path"; then
			echo "[PASS] file: $path"
		else
			echo "[FAIL] file: $path"
			return 1
		fi
	done

	for path in files/*; do
		[ -f "$path" ] || continue
		if ./test_stdin < "$path" | cmp - "$path"; then
			echo "[PASS] stdin: $path"
		else
			echo "[FAIL] stdin: $path"
			return 1
		fi
	done
}

run_mode()
{
	local mode=$1
	local make_flag
	local size

	if [ "$mode" = "mandatory" ]; then
		make_flag="M=1"
	else
		make_flag="B=1"
	fi

	echo
	echo "================================"
	echo " Testing $mode"
	echo "================================"

	echo
	echo " Testing default BUFFER_SIZE"
	echo "================================"
	make_run re "$make_flag"
	run_tests

	for size in "${SIZES[@]}"; do
		echo
		echo "================================"
		echo " Testing BUFFER_SIZE=$size"
		echo "================================"

		make_run re "$make_flag" BUFFER_SIZE="$size"
		run_tests
	done

	make_run re "$make_flag"

	echo
	echo "================================"
	echo " Testing Memory Leaks"
	echo "================================"
	run_leaks

	echo
	echo "================================"
	echo " Testing Errors"
	echo "================================"
	./test_errors

	if [ "$mode" = "bonus" ]; then
		echo
		echo "================================"
		echo " Testing Bonus (Multiple fds)"
		echo "================================"
		./test_multiple
	fi

	make_run fclean
}

if [ "$#" -gt 1 ] || { [ "$#" -eq 1 ] && [ "$1" != "mandatory" ] && [ "$1" != "bonus" ]; }; then
	echo "Usage: $0 [mandatory|bonus]"
	exit 1
fi

if [ "$#" -eq 1 ]; then
	run_mode "$1"
else
	run_mode mandatory
	run_mode bonus
fi

echo
echo "All test runs completed."