NAME		= tester

CC			= cc
CFLAGS		= -Wall -Wextra -Werror
CPPFLAGS	= -I..
LDFLAGS		=
DEPFLAGS	= -MMD -MP
DEBUG_FLAGS	= -g3 -O0 -fsanitize=address,undefined \
			  -fno-omit-frame-pointer -fno-sanitize-recover=all

SRC_DIR		= ..
OBJ_DIR		= obj

MANDATORY_SRC	= tester.c \
				  get_next_line.c \
				  get_next_line_utils.c

BONUS_SRC		= tester.c \
				  get_next_line_bonus.c \
				  get_next_line_utils_bonus.c

SRC			= $(MANDATORY_SRC)

ifdef BONUS
SRC			= $(BONUS_SRC)
CPPFLAGS	+= -DBONUS
endif

ifdef DEBUG
OBJ_DIR		:= obj/debug
else
OBJ_DIR		:= obj/normal
endif

ifeq ($(MALLOC_WRAP),1)
LDFLAGS		+= -Wl,--wrap=malloc
CPPFLAGS	+= -DMALLOC_WRAP
endif

ifneq ($(BUFFER_SIZE),)
CPPFLAGS	+= -D BUFFER_SIZE=$(BUFFER_SIZE)
endif

OBJ			= $(addprefix $(OBJ_DIR)/, $(notdir $(SRC:.c=.o)))
DEPS		= $(OBJ:.o=.d)

vpath %.c $(SRC_DIR)

include config/colors.mk
include config/banners.mk

all: banner $(NAME)

banner:
	@printf '%b' "$$BANNER"

$(NAME): $(OBJ)
	@printf "$(C_CLEAR_LINE)$(C_YELLOW)$(C_BOLD)Linking: $(C_WHITE)%s$(C_RESET)\n" "$@"
	@$(CC) $(CFLAGS) $^ $(LDFLAGS) -o $@
	@printf "$(C_GREEN)$(C_BOLD)GNL tester built successfully!$(C_RESET)\n"

$(OBJ_DIR)/%.o: %.c Makefile
	@mkdir -p $(OBJ_DIR)
	@printf '%b' "$(C_CLEAR_LINE)$(C_BLUE)  ›  Compiling: $(C_WHITE)$<...$(C_RESET)\n"
	$(CC) $(CFLAGS) $(CPPFLAGS) $(DEPFLAGS) -c $< -o $@

bonus:
	@$(MAKE) --no-print-directory re BONUS=1

debug:
	@$(MAKE) --no-print-directory re DEBUG=1 \
		CFLAGS="$(CFLAGS) $(DEBUG_FLAGS)"

bdebug:
	@$(MAKE) --no-print-directory re BONUS=1 DEBUG=1 \
		CFLAGS="$(CFLAGS) $(DEBUG_FLAGS)"

clean:
	@rm -rf obj
	@printf "$(C_YELLOW)Object files cleaned.$(C_RESET)\n"

fclean: clean
	@rm -f $(NAME)
	@printf "$(C_RED)Executable removed.$(C_RESET)\n"

re: fclean all

-include $(DEPS)

.PHONY: all bonus debug bdebug clean fclean re banner