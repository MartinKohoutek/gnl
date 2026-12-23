/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   get_next_line_bonus.c                              :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: mkohoute <mkohoute@student.42prague.fr>    +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/10/28 17:56:14 by marti             #+#    #+#             */
/*   Updated: 2026/12/22 08:04:59 by mkohoute         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include <stdlib.h>
#include "get_next_line_bonus.h"

static t_status	init_context(t_context *ctx, int fd)
{
	ctx->buf = malloc(BUFFER_SIZE);
	if (!ctx->buf)
		return (STATUS_ERROR);
	ctx->fd = fd;
	ctx->pos = 0;
	ctx->end = 0;
	return (STATUS_OK);
}

static void	init_line(t_string *str)
{
	str->str = NULL;
	str->len = 0;
	str->capacity = 0;
}

char	*get_next_line(int fd)
{
	static t_context	contexts[MAX_FD];
	t_context			*ctx;
	t_string			line;
	t_status			status;
	int					c;

	if (fd < 0 || fd >= MAX_FD || BUFFER_SIZE <= 0)
		return (NULL);
	ctx = &contexts[fd];
	if (!ctx->buf && init_context(ctx, fd) == STATUS_ERROR)
		return (NULL);
	init_line(&line);
	while (1)
	{
		status = parsec(ctx, &line, &c);
		if (status != STATUS_OK || c == DELIMITER)
			break ;
	}
	if (status != STATUS_OK)
		reset_context(ctx);
	if (status == STATUS_ERROR || !line.len)
		return (free(line.str), NULL);
	line.str[line.len] = '\0';
	return (line.str);
}
