#!/bin/bash

set -e
set -o pipefail

# Colors
RESET='\033[0m'
CYAN='\033[0;36m'
MAGENTA='\033[38;5;169m'
GREEN='\033[38;5;114m'
BLUE='\033[38;5;111m'
PINK='\033[38;5;175m'
WHITE='\033[38;5;255m'
GRAY='\033[38;5;243m'
RED='\033[38;5;167m'
YELLOW='\033[38;5;178m'
ORANGE='\033[0;33m'
CREAM='\033[38;5;222m'
SILVER='\033[38;5;250m'
BOLD='\033[1m'
INFO='\033[38;5;115m'
SUCCESS='\033[38;5;114m'
WARNING='\033[38;5;178m'
ERROR='\033[38;5;167m'
MUTED='\033[38;5;243m'
HIGHLIGHT='\033[38;5;176m'

# Configuration
#SIZES=(1 2 3 4 5 7 8 1024 1025 2048 2049 3071 3072 3073 4096)
# SIZES=(1 5 10 42 1024 2048 3072 4096 1000000)
SIZES=(100 1000 10000)

SILENT=1
VERBOSE=0
VALGRIND_MODE=0
DEBUG_MODE=0
LEAKS_ONLY=0
RUN_LEAKS=1
RUN_MULTIPLE=0
LEAKS_SIZE_LIMIT=5120

CUSTOM_BUFFER_SIZE=0
CURRENT_MODE=""

RUN_ALL_TESTS=0
RUN_MANDATORY=0
RUN_BONUS=0

# Test Statistics
TOTAL=0
PASSED=0
FAILED=0
LEAKS=0
FAILED_TESTS=()

# Temporary Files
OUTPUT_LOG="/tmp/gnl_output.log"
VALGRIND_LOG="/tmp/gnl_valgrind.log"

# Print Header
print_header()
{
	clear
	printf '%b' "$ORANGE"
	printf "╔═════════════════════════════════════════════════════════════════════════════╗\n"
	printf "║                                                                             ║\n"
	printf "║                           ██████╗  ███╗   ██╗ ██╗                           ║\n"
	printf "║                          ██╔════╝  ████╗  ██║ ██║                           ║\n"
	printf "║                          ██║  ███╗ ██╔██╗ ██║ ██║                           ║\n"
	printf "║                          ██║   ██║ ██║╚██╗██║ ██║                           ║\n"
	printf "║                          ╚██████╔╝ ██║ ╚████║ ███████╗                      ║\n"
	printf "║                           ╚═════╝  ╚═╝  ╚═══╝ ╚══════╝                      ║\n"
	printf "╠═════════════════════════════════════════════════════════════════════════════╣\n"
	printf "║                          %bGet Next Line Tester 1.0%b                           ║\n" "$CREAM" "$ORANGE"
	printf "║                     %bCreated by %bmkohoute%b • 42 Prague 2026%b                    ║\n" "$SILVER" "$BOLD$CREAM" "$RESET$SILVER" "$ORANGE"
	printf "╚═════════════════════════════════════════════════════════════════════════════╝\n"
	printf '\n%b' "$RESET"
}

# Show Usage
show_usage()
{
	printf '\n%bUsage:%b\n' "$BOLD$WHITE" "$RESET"
	printf '  ./tester.sh [OPTIONS] [mandatory|bonus]\n\n'

	printf '%bTEST MODES:%b\n' "$BOLD$WHITE" "$RESET"
	printf '  %b%-34s%b %s\n' "$GREEN" 'mandatory' "$RESET" 'Run mandatory tests only'
	printf '  %b%-34s%b %s\n' "$GREEN" 'bonus' "$RESET" 'Run bonus tests only'
	printf '  %b%-34s%b %s\n' "$GREEN" 'all' "$RESET" 'Run all tests (mandatory + bonus)'
	printf '\n%bOPTIONS:%b\n' "$BOLD$WHITE" "$RESET"
	printf '  %b%-34s%b %s\n' "$GREEN" '--help' "$RESET" 'Show this help message'
	printf '  %b%-34s%b %s\n' "$GREEN" '--debug' "$RESET" 'Enable debug mode (UBSan + ASan)'
	printf '  %b%-34s%b %s\n' "$GREEN" '--valgrind' "$RESET" 'Enable Valgrind memory checks'
	printf '  %b%-34s%b %s\n' "$GREEN" '--leaks' "$RESET" 'Run allocation failure tests only'
	printf '  %b%-34s%b %s\n' "$GREEN" '--multiple' "$RESET" 'Run multiple FD tests (bonus only)'
	printf '  %b%-34s%b %s\n' "$GREEN" '--verbose' "$RESET" 'Show detailed error output'
	printf '  %b%-34s%b %s\n' "$GREEN" '--buffer SIZE' "$RESET" 'Test only the specified BUFFER_SIZE'

	printf '\n%bEXAMPLES:%b\n' "$BOLD$WHITE" "$RESET"
	printf '  %b./tester.sh%b                         # Run all test modes\n' "$ORANGE" "$RESET"
	printf '  %b./tester.sh all%b                     # Run all test modes\n' "$ORANGE" "$RESET"
	printf '  %b./tester.sh mandatory%b               # Run mandatory tests only\n' "$ORANGE" "$RESET"
	printf '  %b./tester.sh bonus%b                   # Run bonus tests only\n' "$ORANGE" "$RESET"
	printf '  %b./tester.sh mandatory --buffer 1024%b # Mandatory tests with BUFFER_SIZE=1024\n' "$ORANGE" "$RESET"
	printf '  %b./tester.sh mandatory --leaks%b       # Run mandatory allocation failure tests\n' "$ORANGE" "$RESET"
	printf '  %b./tester.sh --buffer 42%b             # Test with BUFFER_SIZE=42\n' "$ORANGE" "$RESET"
	printf '  %b./tester.sh --debug%b                 # Run tests with sanitizers\n' "$ORANGE" "$RESET"
	printf '  %b./tester.sh --valgrind --verbose%b    # Run tests with Valgrind and detailed output\n' "$ORANGE" "$RESET"
	printf '  %b./tester.sh --leaks%b                 # Run allocation failure tests\n\n' "$ORANGE" "$RESET"
}

# Print Section
print_section()
{
	printf '\n'
	printf '%b╔═════════════════════════════════════════════════════════════════════════════╗%b\n' \
		"$BOLD$BLUE" "$RESET"
	printf '%b║%b  %s%b\n' "$BOLD$BLUE" "$WHITE" "$1" "$RESET"
	printf '%b╚═════════════════════════════════════════════════════════════════════════════╝%b\n' \
		"$BOLD$BLUE" "$RESET"
	printf '\n'
}

# Print Test Result
print_result()
{
	local status="$1"
	local description="$2"
	local test_number="$3"
	local total_tests="$4"
	local detail="${5:-}"
	local filename="${description##*: }"

	TOTAL=$((TOTAL + 1))

	if [ "$status" -eq 0 ]; then
		PASSED=$((PASSED + 1))
		printf '%b✓ PASS%b Test %d/%d: %b[%s]%b\n' \
			"$GREEN" "$RESET" "$test_number" "$total_tests" \
			"$GRAY" "$filename" "$RESET"
	else
		FAILED=$((FAILED + 1))

		if [ -n "$detail" ]; then
			FAILED_TESTS+=("$description - $detail")
		else
			FAILED_TESTS+=("$description")
		fi

		printf '%b✗ FAIL%b Test %d/%d: %b[%s]%b\n' \
			"$RED" "$RESET" "$test_number" "$total_tests" \
			"$GRAY" "$filename" "$RESET"
	fi
}

# Print Failed Tests
print_failed_tests()
{
	if [ "${#FAILED_TESTS[@]}" -gt 0 ]; then
		print_section "FAILED TESTS DETAILS"
		printf '%bThe following tests failed:%b\n\n' "$RED$BOLD" "$RESET"

		for test in "${FAILED_TESTS[@]}"; do
			printf '%b  ✗%b %s\n' "$RED" "$RESET" "$test"
		done

		printf '\n'
	fi
}

# Print Summary
print_summary()
{
	print_section "TEST SUMMARY"

	printf '%bTotal Tests: %b%s\n' "$BOLD$WHITE" "$CYAN" "$TOTAL"
	printf '%bPassed: %b%s%b\n' "$BOLD" "$GREEN" "$PASSED" "$RESET"
	printf '%bFailed: %b%s%b\n' "$BOLD" "$RED" "$FAILED" "$RESET"

	if [ "$LEAKS" -gt 0 ]; then
		printf '%bMemory Errors: %s%b\n' "$BOLD$YELLOW" "$LEAKS" "$RESET"
	fi

	print_failed_tests

	if [ "$FAILED" -eq 0 ] && [ "$LEAKS" -eq 0 ]; then
		printf '%b╔═════════════════════════════════════════════════════════════════════════════╗%b\n' \
			"$GREEN" "$RESET"
		printf '%b║%b%*s%b🎉 ALL TESTS PASSED! 🎉%b%*s%b║%b\n' \
			"$GREEN" "$BOLD$WHITE" 27 "" "$RESET" "$GREEN" 27 "" "$GREEN" "$RESET"
		printf '%b╚═════════════════════════════════════════════════════════════════════════════╝%b\n' \
			"$GREEN" "$RESET"
		return 0
	else
		printf '%b╔════════════════════════════════════════════════════════════════════════════╗%b\n' \
			"$RED" "$RESET"
		printf '%b║%b                        ❌ SOME TESTS FAILED ❌                        %b║%b\n' \
			"$RED" "$BOLD$WHITE" "$RED" "$RESET"
		printf '%b╚════════════════════════════════════════════════════════════════════════════╝%b\n' \
			"$RED" "$RESET"
		return 1
	fi
}

# Run all tests when no arguments are provided
if [ "$#" -eq 0 ]; then
	RUN_ALL_TESTS=1
fi

# Parse command line arguments
while [[ $# -gt 0 ]]; do
	case "$1" in
		all)
			RUN_ALL_TESTS=1
			RUN_MANDATORY=0
			RUN_BONUS=0
			shift
			;;
		--help)
			show_usage
			exit 0
			;;
		--debug)
			DEBUG_MODE=1
			VALGRIND_MODE=0
			RUN_LEAKS=0
			shift
			;;
		--multiple)
			RUN_MULTIPLE=1
			RUN_BONUS=1
			RUN_ALL_TESTS=0
			RUN_MANDATORY=0
			RUN_LEAKS=0
			shift
			;;
		--valgrind)
			VALGRIND_MODE=1
			DEBUG_MODE=0
			shift
			;;
		--leaks)
			VALGRIND_MODE=1
			DEBUG_MODE=0
			LEAKS_ONLY=1
			RUN_LEAKS=1
			shift
			;;
		--verbose)
			VERBOSE=1
			shift
			;;
		--buffer)
			if [[ $# -lt 2 || ! "$2" =~ ^[0-9]+$ ]]; then
				printf '%bInvalid BUFFER_SIZE: %s%b\n' \
					"$RED" "${2:-missing}" "$RESET" >&2
				exit 1
			fi

			CUSTOM_BUFFER_SIZE=$((10#$2))

			if [ "$CUSTOM_BUFFER_SIZE" -le 0 ]; then
				printf '%bBUFFER_SIZE must be greater than zero%b\n' \
					"$RED" "$RESET" >&2
				exit 1
			fi

			shift 2
			;;
		mandatory)
			RUN_MANDATORY=1
			RUN_ALL_TESTS=0
			RUN_BONUS=0
			shift
			;;
		bonus)
			RUN_BONUS=1
			RUN_ALL_TESTS=0
			RUN_MANDATORY=0
			shift
			;;
		*)
			printf '%bUnknown option: %s%b\n' \
				"$RED" "$1" "$RESET" >&2
			show_usage
			exit 1
			;;
	esac
done

# Default: Run all tests when no specific mode is selected
if [ "$RUN_MANDATORY" -eq 0 ] && [ "$RUN_BONUS" -eq 0 ]; then
	RUN_ALL_TESTS=1
fi

# Make
make_run()
{
	if [ "$SILENT" -eq 1 ]; then
		make "$@" > /dev/null 2>&1
	else
		make "$@"
	fi
}

# Compile Tester
compile_tester()
{
	local mode="$1"
	local buffer_size="$2"
	local malloc_wrap="${3:-0}"
	local make_args=()
	local target="re"
	local buffer_label="DEFAULT"

	CURRENT_MODE="$mode"

	if [ -n "$buffer_size" ]; then
		make_args+=("BUFFER_SIZE=$buffer_size")
		buffer_label="$buffer_size"
	fi

	if [ "$mode" = "bonus" ]; then
		make_args+=("BONUS=1")
	fi

	if [ "$malloc_wrap" -eq 1 ]; then
		make_args+=("MALLOC_WRAP=1")
	fi

	if [ "$DEBUG_MODE" -eq 1 ]; then
		if [ "$mode" = "bonus" ]; then
			target="bdebug"
		else
			target="debug"
		fi
	fi

	printf '%bCompiling GNL tester (BUFFER_SIZE=%s)...%b\n' \
		"$YELLOW" "$buffer_label" "$RESET"

	if [ "$VERBOSE" -eq 1 ]; then
		if make "$target" "${make_args[@]}"; then
			printf '%b✓ Compilation successful%b\n' "$GREEN" "$RESET"
		else
			printf '%b✗ Compilation failed%b\n' "$RED" "$RESET"
			return 1
		fi
	else
		if make_run "$target" "${make_args[@]}"; then
			printf '%b✓ Compilation successful%b\n' "$GREEN" "$RESET"
		else
			printf '%b✗ Compilation failed%b\n' "$RED" "$RESET"
			return 1
		fi
	fi
}

# Run Single Test
run_test()
{
	local test_name="$1"
	local mode="$2"
	local path="$3"
	local test_number="$4"
	local total_tests="$5"
	local status

	if [ "$VALGRIND_MODE" -eq 1 ]; then
		if [ "$mode" = "stdin" ]; then
			if valgrind --leak-check=full \
				--show-leak-kinds=all \
				--errors-for-leak-kinds=all \
				--error-exitcode=42 \
				./tester -s "$path" \
				< "$path" > "$OUTPUT_LOG" 2> "$VALGRIND_LOG"; then
				status=0
			else
				status=$?
			fi
		else
			if valgrind --leak-check=full \
				--show-leak-kinds=all \
				--errors-for-leak-kinds=all \
				--error-exitcode=42 \
				./tester "$path" \
				> "$OUTPUT_LOG" 2> "$VALGRIND_LOG"; then
				status=0
			else
				status=$?
			fi
		fi

		if [ "$status" -eq 42 ]; then
			LEAKS=$((LEAKS + 1))

			printf '%b⚠ LEAK%b %s: Memory error detected!\n' \
				"$YELLOW" "$RESET" "$test_name"

			if [ "$VERBOSE" -eq 1 ]; then
				cat "$VALGRIND_LOG"
			fi

			print_result 1 "$test_name" "$test_number" "$total_tests" "Memory error"
			return 0
		fi

		if [ "$status" -ne 0 ]; then
			if [ "$VERBOSE" -eq 1 ]; then
				cat "$VALGRIND_LOG"
				cat "$OUTPUT_LOG"
			fi

			print_result 1 "$test_name" "$test_number" "$total_tests" "Valgrind error"
			return 0
		fi
	else
		if [ "$mode" = "stdin" ]; then
			if ./tester -s "$path" < "$path" \
				> "$OUTPUT_LOG" 2>&1; then
				status=0
			else
				status=$?
			fi
		else
			if ./tester "$path" > "$OUTPUT_LOG" 2>&1; then
				status=0
			else
				status=$?
			fi
		fi

		if [ "$status" -ne 0 ] || {
			[ "$DEBUG_MODE" -eq 1 ] &&
			grep -Eq 'runtime error:|ERROR: AddressSanitizer|ERROR: LeakSanitizer' \
				"$OUTPUT_LOG"
		}; then
			if [ "$VERBOSE" -eq 1 ]; then
				cat "$OUTPUT_LOG"
			fi

			print_result 1 "$test_name" "$test_number" "$total_tests" \
				"Sanitizer error (exit code $status)"
			return 0
		fi
	fi

	print_result 0 "$test_name" "$test_number" "$total_tests"
}

# Run Tests
run_tests()
{
	local mode="$1"
	local path
	local total=0
	local current=0
	local passed=0
	local failed=0
	local description

	if [ "$mode" = "stdin" ]; then
		printf '\n%bTesting stdin ...%b\n' "$CYAN" "$RESET"
	else
		printf '\n%bTesting files ...%b\n' "$CYAN" "$RESET"
	fi

	# Count input files
	for path in files/*; do
		[ -f "$path" ] || continue
		total=$((total + 1))
	done

	if [ "$total" -eq 0 ]; then
		printf '%b[FAIL] No input files found in files/%b\n' \
			"$RED" "$RESET"
		return 1
	fi

	# Run tests
	for path in files/*; do
		[ -f "$path" ] || continue

		current=$((current + 1))

		if [ "$mode" = "stdin" ]; then
			description="stdin: ${path##*/}"
		else
			description="file: ${path##*/}"
		fi

		local failed_before="$FAILED"

		run_test "$description" "$mode" "$path" "$current" "$total"

		if [ "$FAILED" -eq "$failed_before" ]; then
			passed=$((passed + 1))
		else
			failed=$((failed + 1))
		fi
	done

	printf '\n%bResults: %b%d passed, %d failed%b\n' \
		"$BOLD$WHITE" "$GREEN" "$passed" "$failed" "$RESET"
}

# Run Error Tests
run_error_tests()
{
	local error_total
	local current=0
	local passed=0
	local failed=0
	local status
	local description
	local i

	local error_names=(
		"invalid fd"
		"closed fd"
		"write-only fd"
		"directory fd"
	)

	printf '\n%bTesting error handling ...%b\n' "$CYAN" "$RESET"

	# Get number of error tests from tester
	if ./tester --errors; then
		error_total=0
	else
		error_total=$?
	fi

	if [ "$error_total" -le 0 ] || [ "$error_total" -gt 255 ]; then
		printf '%b✗ Could not get error test count%b\n' "$RED" "$RESET"
		return 1
	fi

	# Run individual error tests
	i=1
	while [ "$i" -le "$error_total" ]; do
		current=$((current + 1))
		description="errors: ${error_names[$((i - 1))]}"

		if [ "$VALGRIND_MODE" -eq 1 ]; then
			if valgrind --leak-check=full \
				--show-leak-kinds=all \
				--errors-for-leak-kinds=all \
				--error-exitcode=42 \
				./tester --errors "$i" \
				> "$OUTPUT_LOG" 2> "$VALGRIND_LOG"; then
				status=0
			else
				status=$?
			fi

			if [ "$status" -eq 42 ]; then
				LEAKS=$((LEAKS + 1))

				printf '%b⚠ LEAK%b %s: Memory error detected!\n' \
					"$YELLOW" "$RESET" "$description"

				if [ "$VERBOSE" -eq 1 ]; then
					cat "$VALGRIND_LOG"
				fi

				print_result 1 "$description" "$current" \
					"$error_total" "Memory error"

				failed=$((failed + 1))
				i=$((i + 1))
				continue
			fi
		else
			if ./tester --errors "$i" > "$OUTPUT_LOG" 2>&1; then
				status=0
			else
				status=$?
			fi

			if [ "$status" -ne 0 ] || {
				[ "$DEBUG_MODE" -eq 1 ] &&
				grep -Eq 'runtime error:|ERROR: AddressSanitizer|ERROR: LeakSanitizer' \
					"$OUTPUT_LOG"
			}; then
				if [ "$VERBOSE" -eq 1 ]; then
					cat "$OUTPUT_LOG"
				fi

				print_result 1 "$description" "$current" \
					"$error_total" "Error test failed"

				failed=$((failed + 1))
				i=$((i + 1))
				continue
			fi
		fi

		print_result 0 "$description" "$current" "$error_total"
		passed=$((passed + 1))
		i=$((i + 1))
	done

	printf '\n%bResults: %b%d passed, %d failed%b\n' \
		"$BOLD$WHITE" "$GREEN" "$passed" "$failed" "$RESET"

	[ "$failed" -eq 0 ]
}

# Run Mode
run_mode()
{
	local mode="$1"
	local size
	local test_mode="STANDARD"

	CURRENT_MODE="$mode"

	if [ "$DEBUG_MODE" -eq 1 ]; then
		test_mode="DEBUG"
	elif [ "$VALGRIND_MODE" -eq 1 ]; then
		test_mode="VALGRIND"
	fi

	# Default buffer size
	if [ "$CUSTOM_BUFFER_SIZE" -eq 0 ]; then
		print_section "BASIC TESTS - ${mode^^}, DEFAULT BUFFER_SIZE ($test_mode)"

		compile_tester "$mode" || return 1

		if [ "$RUN_MULTIPLE" -eq 1 ]; then
			run_multiple || true
		else
			run_tests file
			run_tests stdin
			run_error_tests || true
		fi

		if [ "$mode" = "bonus" ] && [ "$RUN_MULTIPLE" -eq 0 ]; then
			run_multiple || true
		fi
	fi

	# Custom buffer size
	if [ "$CUSTOM_BUFFER_SIZE" -gt 0 ]; then
		print_section "BASIC TESTS - ${mode^^}, BUFFER_SIZE=$CUSTOM_BUFFER_SIZE ($test_mode)"

		compile_tester "$mode" "$CUSTOM_BUFFER_SIZE" || return 1

		if [ "$RUN_MULTIPLE" -eq 1 ]; then
			run_multiple || true
		else
			run_tests file
			run_tests stdin
			run_error_tests || true
		fi

		if [ "$mode" = "bonus" ] && [ "$RUN_MULTIPLE" -eq 0 ]; then
			run_multiple || true
		fi
	fi

	# Additional buffer sizes
	if [ "$CUSTOM_BUFFER_SIZE" -eq 0 ]; then
		for size in "${SIZES[@]}"; do
			print_section "BASIC TESTS - ${mode^^}, BUFFER_SIZE=$size ($test_mode)"

			compile_tester "$mode" "$size" || return 1

			if [ "$RUN_MULTIPLE" -eq 1 ]; then
				run_multiple || true
			else
				run_tests file
				run_tests stdin
				run_error_tests || true
			fi

			if [ "$mode" = "bonus" ] && [ "$RUN_MULTIPLE" -eq 0 ]; then
				run_multiple || true
			fi
		done
	fi

	make_run fclean
}

# Run Allocation Failure Tests
run_leaks()
{
	local passed=0
	local failed=0
	local failed_file
	local total
	local total_files=0
	local current=0
	local path
	local file_size
	local i
	local log

	if [ "$DEBUG_MODE" -eq 1 ]; then
		return 0
	fi

	printf '\n%bRunning allocation failure tests...%b\n' \
		"$CYAN" "$RESET"

	# Count input files smaller than 5 KB
	for path in files/*; do
		[ -f "$path" ] || continue

		file_size=$(wc -c < "$path")
		[ "$file_size" -lt "$LEAKS_SIZE_LIMIT" ] || continue

		total_files=$((total_files + 1))
	done

	# Run tests
	for path in files/*; do
		[ -f "$path" ] || continue

		file_size=$(wc -c < "$path")
		[ "$file_size" -lt "$LEAKS_SIZE_LIMIT" ] || continue

		current=$((current + 1))

		if ! total=$(./tester -l "$path" 0 |
			sed -n 's/^mallocs=\([0-9]*\)$/\1/p') \
			|| [ -z "$total" ]; then
			printf '%b✗ FAIL%b Test %d/%d: %b[%s] [could not get malloc count]%b\n' \
				"$RED" "$RESET" "$current" "$total_files" \
				"$GRAY" "${path##*/}" "$RESET"
			failed=$((failed + 1))
			continue
		fi

		failed_file=0
		i=1
		while [ "$i" -le "$total" ]; do
			log=$(mktemp)

			if ! valgrind --leak-check=full \
				--show-leak-kinds=all \
				--errors-for-leak-kinds=all \
				--error-exitcode=42 \
				./tester -l "$path" "$i" > /dev/null 2>"$log"
			then
				failed_file=1

				if [ "$VERBOSE" -eq 1 ]; then
					printf '%b✗ FAIL%b %s: malloc #%s\n' \
						"$RED" "$RESET" "${path##*/}" "$i"
					cat "$log"
				else
					grep 'by .*get_next_line.*\.c:' "$log" |
						head -n 1 || true
				fi
			fi

			rm -f "$log"
			i=$((i + 1))
		done

		if [ "$failed_file" -eq 0 ]; then
			passed=$((passed + 1))
			printf '%b✓ PASS%b Test %d/%d: %b[%s] %b[%s mallocs]%b\n' \
				"$GREEN" "$RESET" "$current" "$total_files" \
				"$GRAY" "${path##*/}" "$BLUE" "$total" "$RESET"
		else
			failed=$((failed + 1))
			printf '%b✗ FAIL%b Test %d/%d: %b[%s] [allocation failure]%b\n' \
				"$RED" "$RESET" "$current" "$total_files" \
				"$GRAY" "${path##*/}" "$RESET"
		fi
	done

	PASSED=$((PASSED + passed))
	FAILED=$((FAILED + failed))
	TOTAL=$((TOTAL + passed + failed))

	[ "$failed" -eq 0 ]
}

# Run Multiple FD Tests
run_multiple()
{
	local log="/tmp/gnl_multiple.log"
	local path
	local status
	local total=0
	local current=0
	local input_files=()
	local result_status
	local result_path

	# Collect input files
	for path in files/*; do
		[ -f "$path" ] || continue
		input_files+=("$path")
	done

	total=${#input_files[@]}

	if [ "$total" -eq 0 ]; then
		printf '%b[FAIL] No input files found in files/%b\n' \
			"$RED" "$RESET"
		return 1
	fi

	printf '\n%bTesting multiple file descriptors ...%b\n' \
		"$CYAN" "$RESET"

	rm -f "$log"

	if [ "$VALGRIND_MODE" -eq 1 ]; then
		if valgrind --leak-check=full \
			--show-leak-kinds=all \
			--errors-for-leak-kinds=all \
			--error-exitcode=42 \
			./tester --multiple --log "$log" "${input_files[@]}" \
			> "$OUTPUT_LOG" 2> "$VALGRIND_LOG"; then
			status=0
		else
			status=$?
		fi

		if [ "$status" -eq 42 ]; then
			LEAKS=$((LEAKS + 1))

			printf '%b⚠ LEAK%b multiple FD: Memory error detected!\n' \
				"$YELLOW" "$RESET"

			if [ "$VERBOSE" -eq 1 ]; then
				cat "$VALGRIND_LOG"
			fi
		fi
	else
		if ./tester --multiple --log "$log" "${input_files[@]}" \
			> "$OUTPUT_LOG" 2>&1; then
			status=0
		else
			status=$?
		fi
	fi

	# Read results from the C tester
	if [ -f "$log" ]; then
		while IFS='|' read -r result_status result_path; do
			[ -n "$result_status" ] || continue

			current=$((current + 1))

			case "$result_status" in
				PASS)
					print_result 0 \
						"multiple: ${result_path##*/}" \
						"$current" "$total"
					;;
				FAIL)
					print_result 1 \
						"multiple: ${result_path##*/}" \
						"$current" "$total" \
						"Multiple FD comparison failed"
					;;
			esac
		done < "$log"
	fi

	# Handle failures not associated with an individual file
	# (e.g. closed FD or invalid FD tests).
	if [ "$status" -ne 0 ] && [ "$current" -eq "$total" ]; then
		if [ "$VERBOSE" -eq 1 ]; then
			cat "$OUTPUT_LOG"
		fi
	elif [ "$status" -ne 0 ] && [ "$current" -eq 0 ]; then
		print_result 1 "multiple: file descriptors" \
			1 1 "Multiple FD test failed"

		if [ "$VERBOSE" -eq 1 ]; then
			cat "$OUTPUT_LOG"
		fi
	fi

	printf '\n%bResults: %b%d passed, %d failed%b\n' \
		"$BOLD$WHITE" "$GREEN" "$current" "$((total - current))" "$RESET"

	[ "$status" -eq 0 ]
}

# Check Valgrind
if { [ "$VALGRIND_MODE" -eq 1 ] || [ "$RUN_LEAKS" -eq 1 ]; } &&
	! command -v valgrind > /dev/null 2>&1; then
	printf '%b✗ Valgrind is not installed.%b\n' "$RED" "$RESET"
	exit 1
fi

# Main
print_header

if [ "$LEAKS_ONLY" -eq 0 ]; then
	if [ "$RUN_ALL_TESTS" -eq 1 ]; then
		run_mode mandatory
		run_mode bonus
	elif [ "$RUN_MANDATORY" -eq 1 ]; then
		run_mode mandatory
	elif [ "$RUN_BONUS" -eq 1 ]; then
		run_mode bonus
	else
		printf '%bNo tests selected.%b\n' "$YELLOW" "$RESET"
		exit 1
	fi
fi

# Allocation failure tests
leaks_status=0

if [ "$RUN_LEAKS" -eq 1 ] &&
	[ "$DEBUG_MODE" -eq 0 ] &&
	[ "$RUN_MULTIPLE" -eq 0 ]; then

	if [ "$CUSTOM_BUFFER_SIZE" -gt 0 ]; then
		buffer_size="$CUSTOM_BUFFER_SIZE"
		buffer_label="BUFFER_SIZE=$buffer_size"
	else
		buffer_size=""
		buffer_label="DEFAULT BUFFER_SIZE"
	fi

	# Mandatory allocation failure tests
	if [ "$RUN_ALL_TESTS" -eq 1 ] ||
		[ "$RUN_MANDATORY" -eq 1 ]; then

		print_section "ALLOCATION FAILURE TESTS - MANDATORY, $buffer_label (VALGRIND)"

		compile_tester mandatory "$buffer_size" 1

		if run_leaks; then
			:
		else
			leaks_status=1
		fi
	fi

	# Bonus allocation failure tests
	if [ "$RUN_ALL_TESTS" -eq 1 ] ||
		[ "$RUN_BONUS" -eq 1 ]; then

		print_section "ALLOCATION FAILURE TESTS - BONUS, $buffer_label (VALGRIND)"

		compile_tester bonus "$buffer_size" 1

		if run_leaks; then
			:
		else
			leaks_status=1
		fi
	fi

	make_run fclean
fi

if print_summary; then
	summary_status=0
else
	summary_status=1
fi

[ "$leaks_status" -eq 0 ] && [ "$summary_status" -eq 0 ]