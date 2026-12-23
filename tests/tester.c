#define _POSIX_C_SOURCE 200809L

#ifdef BONUS
# include "get_next_line_bonus.h"
#else
# include "get_next_line.h"
#endif

#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define ERROR_TESTS_NUM 4

typedef struct s_options
{
	int		stdin;
	int		leaks;
	int		multiple;
	char	*file;
	char	*log_path;
	size_t	fail_at;
	int		file_count;
	char	**files;
}	t_options;

typedef struct s_multiple
{
	int		fd;
	FILE	*file;
	int		done;
}	t_multiple;

#ifdef MALLOC_WRAP
static size_t	g_malloc_count;
static size_t	g_fail_at;

void	*__real_malloc(size_t size);

void	*__wrap_malloc(size_t size)
{
	g_malloc_count++;
	if (g_fail_at != 0 && g_malloc_count == g_fail_at)
		return (NULL);
	return (__real_malloc(size));
}
#endif

static int	parse_size(const char *str, size_t *value)
{
	char				*end;
	unsigned long long	num;

	if (!str || !*str || str[0] == '-')
		return (1);
	errno = 0;
	num = strtoull(str, &end, 10);
	if (errno || *end || num > (unsigned long long)SIZE_MAX)
		return (1);
	*value = (size_t)num;
	return (0);
}

static int	parse_args(int argc, char **argv, t_options *opts)
{
	int	i;

	i = 1;
	if (i < argc && !strcmp(argv[i], "--errors"))
	{
		if (argc == 2)
			return (2);
		if (argc != 3 || parse_size(argv[2], &opts->fail_at)
			|| opts->fail_at < 1 || opts->fail_at > ERROR_TESTS_NUM)
			return (1);
		return (0);
	}
	if (i < argc && !strcmp(argv[i], "--multiple"))
	{
		opts->multiple = 1;
		i++;
		if (i + 1 >= argc || strcmp(argv[i], "--log"))
			return (1);
		opts->log_path = argv[++i];
		opts->files = &argv[++i];
		opts->file_count = argc - i;
		return (opts->file_count < 1);
	}
	while (i < argc)
	{
		if (!strcmp(argv[i], "-s") || !strcmp(argv[i], "--stdin"))
			opts->stdin = 1;
		else if (!strcmp(argv[i], "-l") || !strcmp(argv[i], "--leaks"))
			opts->leaks = 1;
		else if (argv[i][0] == '-')
			return (1);
		else if (!opts->file)
			opts->file = argv[i];
		else if (opts->leaks)
			return (parse_size(argv[i], &opts->fail_at));
		else
			return (1);
		i++;
	}
	if (!opts->file || (opts->leaks && opts->stdin))
		return (1);
	if (opts->leaks && argc < 4)
		return (1);
	return (0);
}

static int	test_file(const char *path, int use_stdin)
{
	FILE	*file;
	char	*expected;
	char	*actual;
	size_t	capacity;
	size_t	line_no;
	ssize_t	len;
	int		fd;
	int		ok;

	fd = STDIN_FILENO;
	if (!use_stdin)
	{
		fd = open(path, O_RDONLY);
		if (fd < 0)
			return (perror(path), 0);
	}
	file = fopen(path, "r");
	if (!file)
	{
		if (!use_stdin)
			close(fd);
		return (perror(path), 0);
	}
	expected = NULL;
	capacity = 0;
	line_no = 0;
	ok = 1;
	while (1)
	{
		len = getline(&expected, &capacity, file);
		actual = get_next_line(fd);
		if (len < 0)
		{
			if (ferror(file) || actual)
				ok = 0;
			free(actual);
			break ;
		}
		line_no++;
		if (!actual || strlen(actual) != (size_t)len
			|| memcmp(actual, expected, (size_t)len))
			ok = 0;
		free(actual);
		if (!ok)
			break ;
	}
	if (!ok)
		fprintf(stderr, "[FAIL] %s: line %zu\n", path, line_no);
	free(expected);
	fclose(file);
	if (!use_stdin)
		close(fd);
	return (ok);
}

#ifdef MALLOC_WRAP
static int	test_leaks(const char *path, size_t fail_at)
{
	char	*line;
	int		fd;

	g_fail_at = fail_at;
	fd = open(path, O_RDONLY);
	if (fd < 0)
		return (perror(path), 0);
	while ((line = get_next_line(fd)) != NULL)
		free(line);
	close(fd);
	printf("mallocs=%zu\n", g_malloc_count);
	return (1);
}
#endif

static void	close_multiple(t_multiple *tests, int count)
{
	int	i;

	i = 0;
	while (i < count)
	{
		if (tests[i].fd >= 0)
			close(tests[i].fd);
		if (tests[i].file)
			fclose(tests[i].file);
		i++;
	}
}

static int	check_multiple_line(t_multiple *test)
{
	char	*actual;
	char	*expected;
	size_t	capacity;
	ssize_t	len;

	actual = get_next_line(test->fd);
	expected = NULL;
	capacity = 0;
	len = getline(&expected, &capacity, test->file);
	if (len < 0 && !actual)
		return (free(expected), 2);
	if (len < 0 || !actual || strlen(actual) != (size_t)len
		|| memcmp(actual, expected, (size_t)len))
		return (free(actual), free(expected), 0);
	free(actual);
	free(expected);
	return (1);
}

static int	test_multiple(int count, char **paths, const char *log_path)
{
	t_multiple	*tests;
	FILE		*log;
	int			active;
	int			start;
	int			i;
	int			index;
	int			result;

	log = fopen(log_path, "w");
	if (!log)
		return (perror(log_path), 0);
	tests = calloc(count, sizeof(t_multiple));
	if (!tests)
		return (fclose(log), 0);
	i = 0;
	while (i < count)
		tests[i++].fd = -1;
	i = 0;
	while (i < count)
	{
		tests[i].fd = open(paths[i], O_RDONLY);
		tests[i].file = fopen(paths[i], "r");
		if (tests[i].fd < 0 || !tests[i].file)
		{
			fprintf(log, "FAIL|%s\n", paths[i]);
			fflush(log);
			perror(paths[i]);
			close_multiple(tests, count);
			free(tests);
			fclose(log);
			return (0);
		}
		i++;
	}
	active = count;
	start = 0;
	while (active > 0)
	{
		i = 0;
		while (i < count)
		{
			index = (start + i) % count;
			if (!tests[index].done)
			{
				result = check_multiple_line(&tests[index]);
				if (result == 0)
				{
					fprintf(log, "FAIL|%s\n", paths[index]);
					fflush(log);
					close_multiple(tests, count);
					free(tests);
					fclose(log);
					return (0);
				}
				if (result == 2)
				{
					tests[index].done = 1;
					active--;
					fprintf(log, "PASS|%s\n", paths[index]);
					fflush(log);
				}
			}
			i++;
		}
		start = (start + 1) % count;
	}
	close_multiple(tests, count);
	free(tests);
	fclose(log);
	return (1);
}

static int	test_invalid_fd(void)
{
	char	*line;

	line = get_next_line(-1);
	if (line)
		return (free(line), 0);
	return (1);
}

static int	test_closed_fd(void)
{
	int		fd;
	char	*line;

	fd = open("/dev/null", O_RDONLY);
	if (fd < 0)
		return (0);
	close(fd);
	line = get_next_line(fd);
	if (line)
		return (free(line), 0);
	return (1);
}

static int	test_write_only_fd(void)
{
	int		fd;
	char	*line;

	fd = open("errors_tmp", O_WRONLY | O_CREAT | O_TRUNC, 0644);
	if (fd < 0)
		return (0);
	line = get_next_line(fd);
	close(fd);
	unlink("errors_tmp");
	if (line)
		return (free(line), 0);
	return (1);
}

static int	test_directory_fd(void)
{
	int		fd;
	char	*line;

	fd = open(".", O_RDONLY);
	if (fd < 0)
		return (0);
	line = get_next_line(fd);
	close(fd);
	if (line)
		return (free(line), 0);
	return (1);
}

static int	test_errors(size_t test_num)
{
	if (test_num == 1)
		return (test_invalid_fd());
	if (test_num == 2)
		return (test_closed_fd());
	if (test_num == 3)
		return (test_write_only_fd());
	if (test_num == 4)
		return (test_directory_fd());
	return (0);
}

int	main(int argc, char **argv)
{
	t_options	opts = {0};
	int			result;

	result = parse_args(argc, argv, &opts);
	if (argc > 1 && !strcmp(argv[1], "--errors"))
	{
		if (result == 2)
			return (ERROR_TESTS_NUM);
		if (result != 0)
			return (1);
		return (!test_errors(opts.fail_at));
	}
	if (result)
	{
		fprintf(stderr,
			"Usage: %s [-s | -l] file [fail_at]\n"
			"       %s --multiple --log logfile file1 file2 [...]\n"
			"       %s --errors [test_num]\n",
			argv[0], argv[0], argv[0]);
		return (1);
	}
#ifdef MALLOC_WRAP
	if (opts.leaks)
		return (!test_leaks(opts.file, opts.fail_at));
#else
	if (opts.leaks)
		return (1);
#endif
	if (opts.multiple)
	{
		if (!test_multiple(opts.file_count, opts.files, opts.log_path))
			return (1);
		return (0);
	}
	return (!test_file(opts.file, opts.stdin));
}