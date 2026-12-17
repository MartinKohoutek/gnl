*This project has been created as part of the 42 curriculum by mkohoute.*

# get_next_line

## Description

The `get_next_line` project implements a function that reads from a file descriptor one line at a time.

Each call returns the next line, including the newline character (`\n`) if one is present. When there is nothing left to read, or an error occurs, the function returns `NULL`.

The implementation uses:
- `read()` to retrieve data from a file descriptor.
- A static context to preserve unread buffer data between calls.
- Dynamic memory allocation for the input buffer and returned line.
- A dynamically growing string to handle lines of arbitrary length.

## Instructions

### Compilation

The project can be compiled using:

```bash
cc -Wall -Wextra -Werror -D BUFFER_SIZE=42 \
get_next_line.c get_next_line_utils.c main.c
```

The `BUFFER_SIZE` macro defines the number of bytes read by each `read()` call. It can be changed at compilation time.

If `BUFFER_SIZE` is not explicitly defined, the default value specified in `get_next_line.h` is used.

### Usage

The function is declared in `get_next_line.h`:

```c
char    *get_next_line(int fd);
```

It returns a dynamically allocated string containing the next line, or `NULL` when EOF is reached or an error occurs.

The caller is responsible for freeing the returned string.

Example:

```c
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include "get_next_line.h"

int main(void)
{
    int     fd;
    char    *line;

    fd = open("test.txt", O_RDONLY);
    if (fd < 0)
        return (1);

    while ((line = get_next_line(fd)) != NULL)
    {
        printf("%s", line);
        free(line);
    }

    close(fd);
    return (0);
}
```

## Algorithm Explanation and Justification

### Buffered Reading

The implementation uses `read()` to retrieve input data in blocks of `BUFFER_SIZE` bytes instead of reading one byte at a time.

This reduces the number of system calls while allowing the function to process the input one character at a time.

### Persistent Context

A static context stores the input buffer and its current reading positions.

This allows unread data from a previous `read()` call to remain available for subsequent calls to `get_next_line()` without reading it again.

### Dynamic String Allocation

The output string is allocated dynamically and grows whenever more space is needed.

- The initial capacity is 120 bytes.
- Each subsequent allocation doubles the previous capacity.
- Existing content is copied into the new buffer.
- The previous allocation is freed only after successful allocation and copying.

This approach allows the function to handle lines of arbitrary length without requiring a fixed maximum line size.

### Line Extraction

The function processes the input one character at a time and appends each character to the output string.

Reading continues until one of the following conditions occurs:

- A newline character (`\n`) is encountered.
- End of file is reached.
- A reading or memory allocation error occurs.

If EOF is reached after some characters have been read, the remaining characters are returned as the final line, even if it does not end with a newline character.

## How It Works

The implementation is divided into six functions:

| Function | Responsibility |
|---|---|
| `get_next_line()` | Controls the reading process and returns the completed line. |
| `parsec()` | Reads the next character and manages the input buffer. |
| `resize()` | Allocates a larger output string buffer when needed. |
| `reset_context()` | Frees the input buffer and resets the context state. |
| `init_context()` | Dynamically allocates the input buffer and initializes its positions. |
| `init_line()` | Initializes the output string structure. |

### 1. get_next_line()

The main function controls the entire process.

1. Validates the file descriptor and `BUFFER_SIZE`.
2. Initializes the output string.
3. Repeatedly calls `parsec()` until a newline, EOF, or error occurs.
4. Handles errors and empty EOF conditions.
5. Ensures there is enough space for the null terminator.
6. Returns the completed line.

```mermaid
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
    H --> I{"STATUS_OK and c != '\\n'?"}
    I -- Yes --> H
    I -- No --> J{"STATUS_OK?"}
    J -- Yes --> K["Append '\\0'"]
    K --> L(["return line"])
    J -- No --> M["reset_context(ctx)"]
    M --> N{"STATUS_ERROR or empty line?"}
    N -- Yes --> O["free(line.str)"]
    O --> Z
    N -- No --> K
```

### 2. parsec()

This function retrieves one character at a time.

1. Checks whether the input buffer has been exhausted.
2. Calls `read()` when more data is needed.
3. Handles read errors and EOF.
4. Resets the buffer positions after successfully reading new data.
5. Checks whether the output string has enough capacity.
6. Calls `resize()` if necessary.
7. Appends the next character to the output string.

```mermaid
flowchart TD
    A(["parsec(ctx, str, c)"]) --> B{"Buffer exhausted?"}
    B -- Yes --> C["read()"]
    C --> D{"Read error?"}
    D -- Yes --> E(["STATUS_ERROR"])
    D -- No --> F{"EOF?"}
    F -- Yes --> G(["STATUS_EOF"])
    F -- No --> H["Reset buffer positions"]
    B -- No --> I{"String needs more capacity?"}
    H --> I
    I -- Yes --> J["resize(str)"]
    J --> K{"Success?"}
    K -- No --> E
    K -- Yes --> L["Read next character"]
    I -- No --> L
    L --> M["Append character to string"]
    M --> N(["STATUS_OK"])
```

### 3. resize()

This function increases the output string capacity when more space is needed..

- The initial capacity is 120 bytes.
- Each subsequent allocation doubles the previous capacity.
- Existing content is copied into the new buffer.
- The old buffer is freed after successful allocation and copying.
- Capacity overflow and allocation failures return `STATUS_ERROR`.

```mermaid
flowchart TD
    A(["resize(str)"]) --> B{"Capacity overflow?"}
    B -- Yes --> E(["STATUS_ERROR"])
    B -- No --> C["Calculate new capacity"]
    C --> D["Allocate new buffer"]
    D --> F{"Allocation successful?"}
    F -- No --> E
    F -- Yes --> G{"Existing string?"}
    G -- Yes --> H["Copy existing content"]
    H --> I["Free old buffer"]
    G -- No --> J["Update string and capacity"]
    I --> J
    J --> K(["STATUS_OK"])
```

### 4. Other Functions

The implementation uses a few additional helper functions to initialize and manage its internal state.

| Function | Responsibility |
|---|---|
| `init_context()` | Dynamically allocates the input buffer and initializes its positions. |
| `init_line()` | Initializes the output string structure. |
| `reset_context()` | Frees the input buffer and resets the context state. |

`reset_context()` is called when EOF or an error occurs. It releases the input buffer and prepares the context for possible reuse.

## Memory Management

The returned line is dynamically allocated and belongs to the caller.

The caller is responsible for freeing the returned string after use.

The implementation:
- Allocates the input buffer and output string dynamically.
- Preserves existing content when resizing the output string.
- Frees the previous output buffer only after successful allocation and copying.
- Frees the partially constructed line when an error occurs.
- Keeps unread input data in the static context between calls.
- Frees the input buffer and resets the context when EOF or an error occurs.

## Error Handling

The function returns `NULL` in the following situations:

- Invalid file descriptor.
- Invalid `BUFFER_SIZE`.
- Read failure.
- Memory allocation failure.
- EOF when no characters remain to be returned.

When a reading or allocation error occurs, the partially constructed line is freed and the context is reset.

If EOF is reached after reading some characters, the remaining line is returned even if it does not end with a newline character.

## Bonus

The bonus implementation supports multiple file descriptors simultaneously.

Each file descriptor maintains its own reading context, including its input buffer and buffer positions. This allows calls to `get_next_line()` on different files to be interleaved without losing unread data.

### Differences from the Mandatory Version

- **Mandatory:** Uses a single static context shared by all file descriptors.

  ```c
  static t_context ctx;
  ```

- **Bonus:** Maintains a separate static context for each file descriptor.

  ```c
  static t_context contexts[MAX_FD];
  ```

This allows the bonus implementation to handle multiple files independently, even when calls to `get_next_line()` are interleaved.

### Compilation

The bonus version can be compiled using:

```bash
cc -Wall -Wextra -Werror -D BUFFER_SIZE=42 \
get_next_line_bonus.c get_next_line_utils_bonus.c main.c
```

The `BUFFER_SIZE` macro can be changed at compilation time. If it is not explicitly defined, the default value specified in `get_next_line_bonus.h` is used.

## Resources

### Documentation

- `read(2)` – Linux manual page for the `read()` system call.
- `malloc(3)` – Linux manual page for dynamic memory allocation.
- `free(3)` – Linux manual page for releasing allocated memory.
- 42 get_next_line subject.

### Source Code References

- GNU C Library (`glibc`) – `getline()` implementation:
  https://github.com/bminor/glibc/blob/master/libio/iogetdelim.c

### AI Usage

AI was used as a supporting tool during development.

It helped with:
- Discussing implementation approaches and memory management.
- Reviewing code and identifying potential edge cases.
- Understanding error handling and file descriptor behavior.
- Designing and reviewing test cases.
- Preparing project documentation and flowcharts.

All implementation decisions and final code were reviewed and tested by the author.