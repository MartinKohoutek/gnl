/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   get_next_line_utils_bonus.c                        :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: mkohoute <mkohoute@student.42prague.fr>    +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/10/28 18:10:02 by marti             #+#    #+#             */
/*   Updated: 2026/12/14 00:43:08 by mkohoute         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include <stdlib.h>
#include <unistd.h>
#include <stdint.h>
#include "get_next_line_bonus.h"

t_status	resize(t_string *str)
{
	char	*new_str;
	size_t	new_capacity;
	size_t	n;

	new_capacity = 120;
	if (str->capacity && str->capacity > SIZE_MAX / 2)
		return (STATUS_ERROR);
	if (str->capacity)
		new_capacity = str->capacity * 2;
	new_str = malloc(new_capacity);
	if (!new_str)
		return (STATUS_ERROR);
	if (str->str)
	{
		n = 0;
		while (n < str->len)
		{
			new_str[n] = str->str[n];
			n++;
		}
		free(str->str);
	}
	str->str = new_str;
	str->capacity = new_capacity;
	return (STATUS_OK);
}

t_status	parsec(t_context *ctx, t_string *str, int *c)
{
	ssize_t	count;

	if (ctx->pos == ctx->end)
	{
		count = read(ctx->fd, ctx->buf, BUFFER_SIZE);
		if (count < 0)
			return (STATUS_ERROR);
		if (count == 0)
			return (STATUS_EOF);
		ctx->pos = 0;
		ctx->end = (size_t)count;
	}
	if (!str->capacity || str->len >= str->capacity - 1)
		if (resize(str) == STATUS_ERROR)
			return (STATUS_ERROR);
	*c = (unsigned char)ctx->buf[ctx->pos++];
	str->str[str->len++] = *c;
	return (STATUS_OK);
}

void	reset_context(t_context *ctx)
{
	free(ctx->buf);
	ctx->buf = NULL;
	ctx->pos = 0;
	ctx->end = 0;
}
