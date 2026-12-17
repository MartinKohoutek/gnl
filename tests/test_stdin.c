#include "test_gnl.h"
#include <stdlib.h>
#include <unistd.h>

int	main(void)
{
	char	*line;
	size_t	len;

	while (1)
	{
		line = get_next_line(STDIN_FILENO);
		if (!line)
			break ;
		len = 0;
		while (line[len])
			len++;
		if (write(STDOUT_FILENO, line, len) < 0)
			return (free(line), 1);
		free(line);
	}
	return (0);
}