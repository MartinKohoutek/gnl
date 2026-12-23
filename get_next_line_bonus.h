/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   get_next_line_bonus.h                              :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: mkohoute <mkohoute@student.42prague.fr>    +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/10/28 17:56:35 by marti             #+#    #+#             */
/*   Updated: 2026/12/22 08:04:40 by mkohoute         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#ifndef GET_NEXT_LINE_BONUS_H
# define GET_NEXT_LINE_BONUS_H

# include <stddef.h>

# ifndef BUFFER_SIZE
#  define BUFFER_SIZE 1
# endif

# define MAX_FD 1024
# define DELIMITER '\n'

typedef enum e_status
{
	STATUS_OK,
	STATUS_EOF,
	STATUS_ERROR
}	t_status;

typedef struct s_context
{
	int		fd;
	char	*buf;
	size_t	pos;
	size_t	end;
}	t_context;

typedef struct s_string
{
	char	*str;
	size_t	len;
	size_t	capacity;
}	t_string;

t_status	resize(t_string *str);
t_status	parsec(t_context *ctx, t_string *str, int *c);
void		reset_context(t_context *ctx);
char		*get_next_line(int fd);

#endif