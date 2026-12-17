#include "get_next_line_bonus.h"
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static int	check_line(int fd, FILE *file)
{
	char	*actual;
	char	*expected;
	size_t	capacity;
	ssize_t	len;

	actual = get_next_line(fd);
	expected = NULL;
	capacity = 0;
	len = getline(&expected, &capacity, file);
	if (len < 0 && !actual)
		return (free(expected), 2);
	if (len < 0 || !actual || strlen(actual) != (size_t)len
		|| memcmp(actual, expected, (size_t)len))
		return (free(actual), free(expected), 0);
	free(actual);
	free(expected);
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

int	main(void)
{
	int		fd[3];
	int		bad_fd;
	FILE	*file[3];
	char	*paths[3] = {"files/multiple", "files/mixed",
			"files/short_multiple"};
	int		done[3];
	int		i;
	int		result;

	i = 0;
	while (i < 3)
	{
		fd[i] = open(paths[i], O_RDONLY);
		file[i] = fopen(paths[i], "r");
		if (fd[i] < 0 || !file[i])
			return (perror(paths[i]), 1);
		done[i] = 0;
		i++;
	}
	bad_fd = open("files/one_line", O_RDONLY);
	if (bad_fd < 0)
		return (perror("bad fd"), 1);
	close(bad_fd);
	if (get_next_line(bad_fd))
		return (printf("[FAIL] closed fd\n"), 1);
	while (!done[0] || !done[1] || !done[2])
	{
		i = 0;
		while (i < 3)
		{
			if (!done[i])
			{
				result = check_line(fd[i], file[i]);
				if (!result)
					return (printf("[FAIL] %s\n", paths[i]), 1);
				if (result == 2)
					done[i] = 1;
			}
			i++;
		}
	}
	i = 0;
	while (i < 3)
	{
		close(fd[i]);
		fclose(file[i]);
		i++;
	}
	printf("[PASS] bonus: multiple file descriptors\n");
	printf("[PASS] bonus: closed file descriptor\n");
	if (!test_invalid_fd())
		return (printf("[FAIL] invalid fd\n"), 1);
	printf("[PASS] bonus: invalid fd\n");
	return (0);
}