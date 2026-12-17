NAME = test_basic
STDIN = test_stdin
LEAKS = test_leaks
ERRORS = test_errors
MULTIPLE = test_multiple

CC = cc
CFLAGS = -Wall -Wextra -Werror

CORE_SRC = ../get_next_line.c \
           ../get_next_line_utils.c

BONUS_SRC = ../get_next_line_bonus.c \
            ../get_next_line_utils_bonus.c

ifneq ($(M),)
	ifneq ($(B),)
		$(error Choose either M or B)
	endif
	GNL_SRC = $(CORE_SRC)
else ifneq ($(B),)
	GNL_SRC = $(BONUS_SRC)
else
	GNL_SRC = $(CORE_SRC)
endif

BUFFER_FLAG = $(if $(BUFFER_SIZE),-D BUFFER_SIZE=$(BUFFER_SIZE))

SRC = test_basic.c $(GNL_SRC)
STDIN_SRC = test_stdin.c $(GNL_SRC)
LEAKS_SRC = test_leaks.c $(GNL_SRC)
ERRORS_SRC = test_errors.c $(GNL_SRC)
MULTIPLE_SRC = test_multiple.c $(BONUS_SRC)

all: $(NAME) $(STDIN) $(LEAKS) $(ERRORS) $(MULTIPLE)

$(NAME): $(SRC)
	$(CC) $(CFLAGS) $(BUFFER_FLAG) -I.. $(SRC) -o $@

$(STDIN): $(STDIN_SRC)
	$(CC) $(CFLAGS) $(BUFFER_FLAG) -I.. $(STDIN_SRC) -o $@

$(LEAKS): $(LEAKS_SRC)
	$(CC) $(CFLAGS) $(BUFFER_FLAG) -I.. $(LEAKS_SRC) -Wl,--wrap=malloc -o $@

$(ERRORS): $(ERRORS_SRC)
	$(CC) $(CFLAGS) $(BUFFER_FLAG) -I.. $(ERRORS_SRC) -o $@

$(MULTIPLE): $(MULTIPLE_SRC)
	$(CC) $(CFLAGS) $(BUFFER_FLAG) -I.. $(MULTIPLE_SRC) -o $@

test: all
	./$(NAME) files/*

clean:

fclean: clean
	rm -f $(NAME) $(STDIN) $(LEAKS) $(ERRORS) $(MULTIPLE)

re: fclean all

.PHONY: all test clean fclean re