
#include "test_gnl.h"
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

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

	fd = open("files/one_line", O_RDONLY);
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

int	main(void)
{
	int	passed;

	passed = 0;
	if (test_invalid_fd())
		printf("[PASS] errors: invalid fd\n"), passed++;
	else
		printf("[FAIL] errors: invalid fd\n");
	if (test_closed_fd())
		printf("[PASS] errors: closed fd\n"), passed++;
	else
		printf("[FAIL] errors: closed fd\n");
	if (test_write_only_fd())
		printf("[PASS] errors: write-only fd\n"), passed++;
	else
		printf("[FAIL] errors: write-only fd\n");
	if (test_directory_fd())
		printf("[PASS] errrors: directory fd\n"), passed++;
	else
		printf("[FAIL] errors: directory fd\n");
	return (passed != 4);
}