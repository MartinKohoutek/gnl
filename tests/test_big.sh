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


run_tests()
{
	local path

	for path in big/*; do
		[ -f "$path" ] || continue
		if ./test_basic "$path"; then
			echo "[PASS] file: $path"
		else
			echo "[FAIL] file: $path"
			return 1
		fi
	done

	for path in big/*; do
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
	echo " Testing Big $mode"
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