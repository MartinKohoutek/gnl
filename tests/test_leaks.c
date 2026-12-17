#include "test_gnl.h"
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static size_t	g_malloc_count;
static size_t	g_fail_at;

void	malloc_fail_at(size_t n)
{
	g_fail_at = n;
}

size_t	malloc_count(void)
{
	return (g_malloc_count);
}

void	*__real_malloc(size_t size);

void	*__wrap_malloc(size_t size)
{
	g_malloc_count++;
	if (g_malloc_count == g_fail_at && g_fail_at != 0)
		return (NULL);
	return (__real_malloc(size));
}

int	main(int argc, char **argv)
{
	int		fd;
	char	*line;

	if (argc != 3)
		return (1);
	malloc_fail_at((size_t)atoi(argv[2]));
	fd = open(argv[1], O_RDONLY);
	if (fd < 0)
		return (perror(argv[1]), 1);
	while ((line = get_next_line(fd)) != NULL)
		free(line);
	close(fd);
	printf("mallocs=%zu\n", malloc_count());
	return (0);
}