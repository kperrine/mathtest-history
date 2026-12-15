// MATHCGAP.C - The main part of the PRNT routine for Mathtest 3.0
/*
#include <graph.h>
#include <stdio.h>
#include <stdlib.h>
*/
extern void clearbuf (char _far *destptr);
extern void placebuf (char _far *srcptr, char _far *destptr, int x);
extern void placeandbuf (char _far *srcptr, char _far *destptr, int x);
extern void cgatoega (char _far *srcptr, char _far *destptr, int c0, int c1,
	int c2, int c3);
/*
int cc[95][10], ec[78][10];
char work[1400];
char work2[1800];
char work3[1400];
long indicator;
*/

int temp[10];

int shr (int num, int rot)
{
	return (num >> rot);
}

int shl (int num, int rot)
{
	return (num << rot);
}

int length_of_string (char _far *string)
{
	int i = 0;
	while (string[i] != 0)
		i++;
	return (i);
}

integocheck (char _far *buffer, int length, unsigned int _far *retval)
{
	unsigned int sum[5];
	int d, a = 0, c = 1;
	int i;

	for (d = 0; d < 5; d++)
		sum[d] = retval[d];
	d = 0;

	for (i = 0; i <= length; i++)
	{
		sum[d++] += (unsigned int)buffer[i];
		if (d == 4)
			d = 0;
		a++;
		if (a == c)
		{
			sum[4] += (unsigned int)buffer[i];
			a = 0;
			c++;
			if (c == 6)
				c = 1;
		}
	}

	for (d = 0; d < 5; d++)
		retval[d] = sum[d];
}

integoasci (char _far *buffer, int length, unsigned int _far *retval)
{
	unsigned int sum[5];
	unsigned char st;
	int d, a, c;
	int i;

	for (i = 0; i < 5; i++)
		sum[i] = retval[i];
	d = retval[5];
	a = retval[6];
	c = retval[7];

	for (i = 0; i <= length; i++)
	{
		st = buffer[i];
		if ((st != 13) && (st != 9) && (st != 10) && (st != 0) &&
			(st != 12) && (st != 32))
		{
			sum[d++] += (unsigned int)st;
			if (d == 4)
				d = 0;
			a++;
			if (a == c)
			{
				sum[4] += (unsigned int)buffer[i];
				a = 0;
				c++;
				if (c == 6)
					c = 1;
			}
		}
	}

	for (i = 0; i < 5; i++)
		retval[i] = sum[i];
	retval[5] = d;
	retval[6] = a;
	retval[7] = c;
}

int prntcga (int c, char *s, int _far *cc, int _far *ec, int _far *buffer)
{
	int sp, tc, ei, cl, bc, st, xo, i, length = 0, nr, lstr, du;
	char a, j;

	ei = 0;
	tc = 1;
	xo = 0;
	sp = 1;

	lstr = length_of_string(s);

	for (i = 0; i < lstr; i++)
	{
		a = s[i];
		if (a == '@')
		{
			a = s[i + 1];
			if (a == 'S')
			{
				sp = s[i + 2] - 48;
				i += 2;
				goto skovcntr;
			}
			if ((a == 'F') || (a == 'B') || (a == 'K'))
			{
				i += 2;
				goto skovcntr;
			}
			if ((a == 'r') || (a == 'x') || (a == '8'))
			{
				i++;
				if (s[i] == 'r')
					tc = 1;
				if (s[i] == 'x')
					tc = 2;
				if (s[i] == '8')
					ei = ~ei;
				goto skovcntr;
			}
			if ((a == 'i') || (a == 'n'))
			{
				i++;
				goto skovcntr;
			}
			if ((a >= 'A') && (a <= 'Z'))
			{
				i++;
				goto skovcntr;
			}
			i++;
		}
		if (ei)
		{
			length += 8 + sp;
			goto skovcntr;
		}

		if (tc == 2)
			length += (ec[10 * (a - 32)] >> 1) + sp;
		else
			length += (cc[10 * (a - 32)] >> 1) + sp;
skovcntr:;
	}

	if (c == -1)
		c = 160 - (length >> 1);

	buffer[0] = ((c & 3) << 1) + (length << 1);
	buffer[1] = 8;
	clearbuf ((char _far *)buffer);
	length = c;
	c &= 3;

	sp = 1;
	tc = 1;
	ei = 0;
	j = 0;
	cl = 3;
	bc = -1;
	st = 1;
	xo = 0;
	nr = 1;

	for (i = 0; i < lstr; i++)
	{
		a = s[i];
		if (a == '@')
		{
			j = s[i + 1];
			switch (j)
			{
				case 'r':
					tc = 1;
					break;
				case 'x':
					tc = 2;
					break;
			}
			if ((j >= 'a') && (j < 'i'))
				st = j - 96;
			if (j == 'S')
			{
				sp = (int) s[i + 2] - 48;
				i++;
			}
			if (j == '8')
				ei = ~ei;
			if (j == 'X')
				xo = 1;
			if (j == 'i')
				nr = 2;
			if (j == 'n')
				nr = 1;
			if (j == 'F')
			{
				j = s[++i + 1];
				if ((j > 64) && (j < 69))
					cl = j - 65;
				i++;
				goto skovrest;
			}
			if (j == 'B')
			{
				j = s[++i + 1];
				if ((j > 64) && (j < 69))
					bc = j - 65;
				if (j == 84)
					bc = -1;
				i++;
				goto skovrest;
			}
			i++;
			if (j != '@')
				goto skovrest;
			else
				a = '@';
		}

		a -= 32;
		du = a * 10;
		if ((st == 1) && (cl == 3) && (nr == 1))
		{
			if (tc == 1)
			{
				placebuf ((char _far *)&(cc[du]), (char _far *)buffer, c);
				goto pmlsp;
			}
			placebuf ((char _far *)&(ec[du]), (char _far *)buffer, c);
			goto pmlsp;
		}

		if (tc == 1)
			for (j = 0; j <= 9; j++)
				temp[j] = cc[du++];

		if (tc == 2)
			for (j = 0; j <= 9; j++)
				temp[j] = ec[du++];

		if (nr == 2)
			for (j = 2; j <= 9; j++)
				temp[j] = ~temp[j];
		if (cl != 3)
		{
			if (cl == 1)
				for (j = 2; j <= 9; j++)
					temp[j] &= 0x5555;
			if (cl == 2)
				for (j = 2; j <= 9; j++)
					temp[j] &= 0xAAAA;
		}

		if (nr == 1)
			placebuf ((char _far *)temp, (char _far *)buffer, c);
		else
			placeandbuf ((char _far *)temp, (char _far *)buffer, c);

/*
		if (xo == 0)
			switch (st)
			{
				case 1:
					if (bc != -1)
						putch13b (data, destptr, (char) charblockn, a, c, r,
							cl, (int) bytewidthn, bc);
					else
						putch13 (data, destptr, (char) charblockn, a, c, r,
							cl, (int) bytewidthn);
					break;
				case 2:
					if (bc != -1)
						putch13b (data, destptr, (char) charblockn, a,
							c, r, cl, (int) bytewidthn, bc);
					else
						putch13 (data, destptr, (char) charblockn, a,
							c, r, cl, (int) bytewidthn);
					putch13 (data, destptr, (char) charblockn, a,
						c + 1, r, cl, (int) bytewidthn);
					break;

				case 3:
						putch13 (data, destptr, (char) charblockn, a,
							c + 1, r, bc, (int) bytewidthn);
						putch13 (data, destptr, (char) charblockn, a,
							c, r, cl, (int) bytewidthn);
						break;

					case 4:
						putch13i (data, destptr, (char) charblockn, a,
							c, r, cl, (int) bytewidthn);
						break;

					case 5:
						putch13t (data, destptr, (char) charblockn, a,
							c, r, cl, (int) bytewidthn);
						break;

					case 6:
					case 7:
						putch13 (data, destptr, (char) charblockn, a,
							c, r, bc, (int) bytewidthn);
						putch13 (data, destptr, (char) charblockn, a,
							c + 2, r, bc, (int) bytewidthn);
						putch13 (data, destptr, (char) charblockn, a,
							c + 1, r - 1, bc, (int) bytewidthn);
						putch13 (data, destptr, (char) charblockn, a,
							c + 1, r + 1, bc, (int) bytewidthn);
						if (st == 7)
						{
							putch13 (data, destptr, (char) charblockn, a,
								c + 2, r + 2, bc, (int) bytewidthn);
							putch13 (data, destptr, (char) charblockn, a,
								c + 3, r + 1, bc, (int) bytewidthn);
						}
						putch13 (data, destptr, (char) charblockn, a,
							c + 1, r, cl, (int) bytewidthn);
						break;

					case 8:
						putch13 (data, destptr, (char) charblockn, a,
							c + 1, r + 1, bc, (int) bytewidthn);
						putch13 (data, destptr, (char) charblockn, a,
							c, r, cl, (int) bytewidthn);
						break;
				}
*/

pmlsp:
		if (ei)
		{
			c += 8 + sp;
			goto skovrest;
		}
		if (tc == 1)
			c += (cc[a * 10] >> 1) + sp;
		if (tc == 2)
			c += (ec[a * 10] >> 1) + sp;
			//c += data[(a - 32) * charblockn] + sp - 1;
			//if (((st == 1) || (st == 2)) && (sp > 0) && (bc != -1))
			//   box (c - sp + st - 1, r, c - 1, r + 7, bc, 0);
skovrest:;
	}

	return (length);
}
/*
main()
{
	int i, j;
	FILE *fp;

	_setvideomode (_MRES4COLOR);
	if ((fp = fopen("e:\\qb45\\math30\\stdmath.pc1", "rb")) == NULL)
	{
		puts ("Problem!");
		exit (1);
	}
	for (i = 0; i <= 94; i++)
		for (j = 0; j <= 9; j++)
			fread (&cc[i][j], 2, 1, fp);
	for (i = 0; i <= 77; i++)
		for (j = 0; j <= 9; j++)
			fread (&ec[i][j], 2, 1, fp);
	fclose (fp);

	//prntcga (0, "Hello->@xABC@rtoday", (int _far *)cc, (int _far *)ec,
	//        (int _far *)work);
	//_putimage (0, 0, work, _GPSET);
//for (i = 25; i <= 66; i++)
//{
	gets (work3);
	i = atoi(work3);

	_clearscreen (_GCLEARSCREEN);

	prntcga (1, "This @S0@x45@S1@r is ext. text.", (int _far *)cc, (int _far *)ec,
		(int _far *)work);
	_putimage (0, 10, work, _GPSET);
	prntcga (2, "@FBTesting 1234!", (int _far *)cc, (int _far *)ec,
		(int _far *)work);
	_putimage (0, 20, work, _GPSET);
	prntcga (3, "@FCTesting 1234!", (int _far *)cc, (int _far *)ec,
		(int _far *)work);
	_putimage (0, 30, work, _GPSET);
	prntcga (4, "Testing 1234!", (int _far *)cc, (int _far *)ec,
		(int _far *)work);
	_putimage (0, 40, work, _GPSET);
	prntcga (5, "@xABC", (int _far *)cc, (int _far *)ec,
		(int _far *)work);
	_putimage (0, 50, work, _GPSET);

	indicator = _imagesize (2, 2, 51, 45);
	_getimage (2, 2, i, 45, work3);
	_clearscreen (_GCLEARSCREEN);
	_putimage (0, 0, work3, _GPSET);
	getch ();
	_setvideomode (_MRES16COLOR);
	cgatoega (work3, work2, 0, 11, 12, 15);
	_setcolor (14);
	_moveto (0, 0);
	_lineto (100, 40);
	_putimage (0, 0, work2, _GPSET);

	getch ();
//}
}
*/
