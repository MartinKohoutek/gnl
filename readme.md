*This project has been created as part of the 42 curriculum by mkohoute.*

# get_next_line

## Table of Contents

- [Description](#description)
- [Instructions](#instructions)
  - [Mandatory Version Compilation](#mandatory-version-compilation)
  - [Bonus Version Compilation](#bonus-version-compilation)
  - [Mandatory Version Usage](#mandatory-version-usage)
  - [Bonus Version Usage](#bonus-version-usage)
- [Algorithm Explanation and Justification](#algorithm-explanation-and-justification)
  - [Buffered Reading](#buffered-reading)
  - [Persistent Context](#persistent-context)
  - [Dynamic String Allocation](#dynamic-string-allocation)
  - [Line Extraction](#line-extraction)
- [Data Structures](#data-structures)
- [Function Overview](#function-overview)
  - [`get_next_line()`](#get_next_line-1)
  - [`parsec()`](#parsec)
  - [`resize()`](#resize)
- [Examples](#examples)
  - [Mandatory Version Example](#mandatory-version-example)
  - [Bonus Version Example](#bonus-version-example)
- [Resources](#resources)
  - [Documentation](#documentation)
  - [Source Code References](#source-code-references)
- [AI Usage](#ai-usage)

## Description

The `get_next_line` project implements a function that reads from a file
descriptor one line at a time.

Each call returns the next line, including the newline character (`\n`)
if one is present. When there is nothing left to read, or an error
occurs, the function returns `NULL`.

The implementation uses: 
- `read()` to retrieve data from a file
descriptor. 
- A static context to preserve unread buffer data between
calls. 
- Dynamic memory allocation for the input buffer and returned
line. 
- A dynamically growing string to handle lines of varying lengths.

## Instructions

### Mandatory Version Compilation

The mandatory version can be compiled using:

``` bash
cc -Wall -Wextra -Werror -D BUFFER_SIZE=42 \
get_next_line.c get_next_line_utils.c main.c
```

The `BUFFER_SIZE` macro defines the number of bytes read by each
`read()` call. It can be changed at compilation time.

If `BUFFER_SIZE` is not explicitly defined, the default value specified
in `get_next_line.h` is used.

### Bonus Version Compilation

The bonus version can be compiled using:

``` bash
cc -Wall -Wextra -Werror -D BUFFER_SIZE=42 \
get_next_line_bonus.c get_next_line_utils_bonus.c main.c
```

The `BUFFER_SIZE` macro can be changed at compilation time. If it is not
explicitly defined, the default value specified in
`get_next_line_bonus.h` is used.

### Mandatory Version Usage

The function is declared in `get_next_line.h`:

``` c
char    *get_next_line(int fd);
```

It supports reading from a single file descriptor, returning a dynamically allocated string containing the next line, or `NULL` when EOF is reached or an error occurs.

The caller is responsible for freeing the returned string.

### Bonus Version Usage

The bonus version is declared in `get_next_line_bonus.h`:

```c
char    *get_next_line(int fd);
```
It supports reading from multiple file descriptors independently, maintaining a separate reading state for each one. Each call returns the next line from the specified file descriptor, or NULL when EOF is reached or an error occurs.

The caller is responsible for freeing each returned string.

## Algorithm Explanation and Justification

### Buffered Reading

The implementation uses `read()` to retrieve input data in blocks of
`BUFFER_SIZE` bytes instead of reading one byte at a time. This reduces the number of system calls while allowing the function to
process the input one character at a time.

### Persistent Context

A static context stores the input buffer and its current reading positions.

This allows unread data from a previous `read()` call to remain available for subsequent calls to `get_next_line()` without reading the same data again.

The mandatory implementation uses a single static context, while the bonus implementation maintains a separate static context for each file descriptor.

### Dynamic String Allocation

The output string is dynamically allocated and grows whenever more space is needed.

-   The output string starts with an initial capacity of 120 bytes.
-   Each subsequent allocation doubles the previous capacity.
-   Existing content is copied into the newly allocated buffer.
-   The previous allocation is freed only after successful allocation and copying.

This approach allows the function to handle lines of varying lengths without requiring a predefined maximum line size, subject to available memory and system limits.

### Line Extraction

The function processes the input one character at a time and appends
each character to the output string.

Reading continues until one of the following conditions occurs:

-   A newline character (`\n`) is encountered.
-   End of file is reached.
-   A `read()` or memory allocation error occurs.

If EOF is reached after some characters have been read, the remaining characters are returned as the final line, even if it does not end with a newline character.

## Data Structures

```mermaid
classDiagram
    class t_context {
        +int fd
        +char* buf
        +size_t pos
        +size_t end
    }

    class t_string {
        +char* str
        +size_t len
        +size_t capacity
    }

    class t_status {
        <<enum>>
        STATUS_OK
        STATUS_EOF
        STATUS_ERROR
    }
```

The implementation uses three custom data types:

- `t_context` – Stores the file descriptor, input buffer, and current read positions. It preserves unread data between function calls.

- `t_string` – Manages the dynamically allocated output string, tracking its current length and allocated capacity.

- `t_status` – Defines the possible states returned by internal functions: successful operation, end of file, or error.

These data types are shared between the mandatory and bonus implementations. The main difference is is how the reading context is managed:

- **Mandatory Version:** Uses a single static context `static t_context ctx;`

- **Bonus Version:** Uses an array of static contexts, one for each file descriptor `static t_context contexts[MAX_FD];`

## Function Overview

The implementation is divided into six functions:

| Function | Responsibility |
|---|---|
| `get_next_line()` | Controls the reading process and returns the completed line. |
| `parsec()` | Processes input characters, manages the input buffer,<br>and appends characters to the output string. |
| `resize()` | Allocates a larger output string buffer when needed. |
| `reset_context()` | Frees the input buffer and resets the context state. |
| `init_context()` | Allocates the input buffer and initializes its reading positions. |
| `init_line()` | Initializes the output string structure. |

### get_next_line()

The main function controls the entire process.

1.  Validates the file descriptor and `BUFFER_SIZE`.
2.  Initializes the input context if necessary.
3.  Initializes the output string.
4.  Repeatedly calls `parsec()` until a newline, EOF, or error occurs.
5.  Handles errors and empty EOF conditions.
6.  Null-terminates the output string.
7.  Returns the completed line.

``` mermaid
flowchart TD
    A(["get_next_line(fd)"]) --> B{"Invalid fd or BUFFER_SIZE?"}
    B -- Yes --> Z(["return NULL"])
    B -- No --> C{"Context buffer initialized?"}
    C -- No --> D["init_context(ctx)"]
    D --> E{"Allocation successful?"}
    E -- No --> Z
    E -- Yes --> F["Set current fd"]
    C -- Yes --> F
    F --> G["Initialize output string"]
    G --> H["parsec(ctx, line, c)"]
    H --> I{"STATUS_OK<br>and c != NEWLINE?"}
    I -- Yes --> H
    I -- No --> J{"STATUS_OK?"}
    J -- Yes --> K["Null-terminate output string"]
    K --> L(["return line"])
    J -- No --> M["reset_context(ctx)"]
    M --> N{"STATUS_ERROR<br>or empty line?"}
    N -- Yes --> O["free(line.str)"]
    O --> Z
    N -- No --> K
```

### parsec()

This function retrieves one character at a time.

1.  Checks whether the input buffer has been exhausted.
2.  Calls `read()` when more data is needed.
3.  Handles read errors and EOF.
4.  Resets the input buffer positions after a successful read
5.  Checks whether the output string has enough capacity.
6.  Calls `resize()` if necessary.
7.  Appends the next character to the output string.

``` mermaid
flowchart TD
    A(["parsec(ctx, str, c)"]) --> B{"Buffer exhausted?"}
    B -- Yes --> C["read()"]
    C --> D{"Read error?"}
    D -- Yes --> E(["STATUS_ERROR"])
    D -- No --> F{"EOF?"}
    F -- Yes --> G(["STATUS_EOF"])
    F -- No --> H["Reset buffer positions"]
    B -- No --> I{"Enough space in output string?"}
    H --> I
    I -- No --> J["resize(str)"]
    J --> K{"Success?"}
    K -- No --> E
    K -- Yes --> L["Get next character"]
    I -- Yes --> L
    L --> M["Append character to string"]
    M --> N(["STATUS_OK"])
```

### resize()

This function increases the output string capacity when more space is
needed.

1. The initial capacity is 120 bytes.
2. Each subsequent allocation doubles the previous capacity.
3. Existing content is copied into the new buffer.
4. The old buffer is freed after successful allocation and copying.
5. Capacity overflow and allocation failures return `STATUS_ERROR`.

``` mermaid
flowchart TD
    A(["resize(str)"]) --> B{"Would capacity overflow?"}
    B -- Yes --> E(["STATUS_ERROR"])
    B -- No --> C["Calculate new capacity"]
    C --> D["Allocate new buffer"]
    D --> F{"Allocation successful?"}
    F -- No --> E
    F -- Yes --> G{"Existing buffer?"}
    G -- Yes --> H["Copy existing content"]
    H --> I["Free old buffer"]
    G -- No --> J["Update string and capacity"]
    I --> J
    J --> K(["STATUS_OK"])
```

## Examples

### Mandatory Version Example

This example demonstrates how to use get_next_line() with a single file descriptor at a time. It reads a file line by line or directly from standard input (stdin), supports an optional filename argument, and frees each returned line after printing it.

``` c
#include "get_next_line.h"
#include <unistd.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv)
{
	char	*line;
	int		fd;

	if (argc > 2)
		return (1);
	else if (argc == 2)
		fd = open(argv[1], O_RDONLY);
	else
		fd = STDIN_FILENO;
	if (fd < 0)
		return (1);
	line = get_next_line(fd);
	while (line)
	{
		printf("%s", line);
		free(line);
		line = get_next_line(fd);
	}
	if (argc > 1)
		close(fd);
	return (0);
}
```
### Bonus Version Example

This example demonstrates the bonus functionality of get_next_line(), allowing multiple file descriptors to be read independently. It alternates between two files, maintaining a separate reading state for each descriptor until both return NULL. Each returned line is printed and freed, and both file descriptors are closed at the end.

``` c
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include "get_next_line_bonus.h"

int main(void)
{
	int		fd1;
	int		fd2;
	char	*line1;
	char	*line2;

	fd1 = open("file1.txt", O_RDONLY);
	if (fd1 < 0)
		return (1);
	fd2 = open("file2.txt", O_RDONLY);
	if (fd2 < 0)
	{
		close(fd1);
		return (1);
	}
	while (1)
	{
		line1 = get_next_line(fd1);
		line2 = get_next_line(fd2);
		if (!line1 && !line2)
			break ;
		if (line1)
		{
			printf("[fd1]: %s", line1);
			free(line1);
		}
		if (line2)
		{
			printf("[fd2]: %s", line2);
			free(line2);
		}
	}
	close(fd1);
	close(fd2);
	return (0);
}
```

## Resources

### Documentation

-   `read(2)` -- Linux manual page for the `read()` system call.
-   `malloc(3)` -- Linux manual page for dynamic memory allocation.
-   `free(3)` -- Linux manual page for releasing allocated memory.
-   42 get_next_line subject.

### Source Code References

- GNU C Library (`glibc`) -- `getline()` implementation:  
  https://github.com/bminor/glibc/blob/master/stdio-common/getline.c
- GNU C Library (`glibc`) -- `getdelim()` implementation:  
  https://github.com/bminor/glibc/blob/master/libio/iogetdelim.c

## AI Usage

AI was used as a supporting tool during development.

It helped with:

- Discussing implementation approaches and memory management.
- Reviewing code and identifying potential edge cases.
- Understanding error handling and file descriptor behavior.
- Designing and reviewing test cases.
- Developing and improving the testing suite.
- Preparing project documentation and flowcharts.

All implementation decisions and the final code were reviewed and tested by the author.
