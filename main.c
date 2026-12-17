/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   main.c                                             :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: marti <marti@student.42.fr>                +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/10/28 19:12:51 by marti             #+#    #+#             */
/*   Updated: 2026/10/28 21:03:25 by marti            ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include <unistd.h>
#include <stdio.h>
#include <fcntl.h>
#include <string.h>
#include <stdlib.h>
#include "get_next_line_bonus.h"

int main(void)
{
	int		fd;
	int		count;
	char	*line;

	fd = open("test.txt", O_RDONLY);
	if (fd == -1)
		return (perror("test.txt"), 1);
	count = 0;
	while ((line = get_next_line(fd)) != NULL)
	{
		line[strcspn(line, "\n")] = '\0';
		printf("Call %d: [%s]\n", ++count, line);
		free(line);
	}
	printf("Call %d: [EOF]\n", ++count);
	close(fd);
	return (0);
}