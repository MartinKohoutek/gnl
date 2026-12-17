#!/bin/bash

mkdir -p files

# T01 – empty file
: > files/empty

# T02 – single character
printf 'a' > files/one_char

# T03 – single line with newline
printf 'abc\n' > files/one_line

# T04 – single line without newline
printf 'abc' > files/no_newline

# T05 – empty line
printf '\n' > files/empty_line

# T06 – multiple empty lines
printf '\n\n\n' > files/empty_lines

# T07 – multiple lines
printf 'abc\ndef\nghi\n' > files/multiple

# T08 – newline at the buffer boundary (for BUFFER_SIZE=4)
printf 'abcd\nefgh\n' > files/boundary

# T09 – multiple lines in a single buffer
printf 'a\nb\nc\n' > files/multiple_in_buffer

# T10 – long line
printf 'abcdefghijklmnopqrstuvwxyz0123456789\n' > files/long_line

# T11 – single long line (2048 characters)
head -c 2048 /dev/zero | tr '\0' 'a' > files/long_2048
printf '\n' >> files/long_2048

# T12 – two long lines (2048 and 3072 characters)
head -c 2048 /dev/zero | tr '\0' 'a' > files/long_multiple
printf '\n' >> files/long_multiple
head -c 3072 /dev/zero | tr '\0' 'b' >> files/long_multiple
printf '\n' >> files/long_multiple

# T13 – single short line (1 character)
printf 'a\n' > files/short_one

# T14 – multiple short lines
printf 'a\nbb\nccc\n' > files/short_multiple

# T15 – combination of short and long lines
printf 'a\n' > files/mixed
head -c 2048 /dev/zero | tr '\0' 'b' >> files/mixed
printf '\n' >> files/mixed
printf 'cc\n' >> files/mixed
head -c 3072 /dev/zero | tr '\0' 'd' >> files/mixed
printf '\n' >> files/mixed

# T16 – empty lines between regular lines
printf 'abc\n\n\nxyz\n\n' > files/empty_mixed

echo "Test files created in files/"