#define _GNU_SOURCE
#include "test_gnl.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>

static int	test_file(const char *path)
{
	FILE	*file;
	char	*expected;
	char	*actual;
	size_t	capacity;
	ssize_t	len;
	int		fd;
	int		ok;

	fd = open(path, O_RDONLY);
	if (fd < 0)
		return (perror(path), 0);
	file = fopen(path, "r");
	if (!file)
		return (perror(path), close(fd), 0);
	expected = NULL;
	capacity = 0;
	ok = 1;
	while (1)
	{
		len = getline(&expected, &capacity, file);
		actual = get_next_line(fd);
		if (len < 0 && !actual)
			break ;
		if (len < 0 || !actual || strlen(actual) != (size_t)len
			|| memcmp(actual, expected, len))
			ok = 0;
		free(actual);
		if (!ok)
			break ;
	}
	free(expected);
	fclose(file);
	close(fd);
	return (ok);
}

int	main(int argc, char **argv)
{
	int	i;

	if (argc < 2)
		return (1);
	i = 1;
	while (i < argc)
	{
		if (!test_file(argv[i]))
			return (1);
		i++;
	}
	return (0);
}