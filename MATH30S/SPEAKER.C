// SPEAKER.C - Interface for the sound routines in TIMING.ASM

extern void _far addnote (unsigned int calc, int pdur);
extern int _far checknote (void);
extern void _far clearnote (void);

int playmode = 1, tempo = 120, notemode = 1, octave = 4, deflength = 4;

void bsound (float pitch, float duration)
{
	int pdur;
	unsigned int calc;

	if (duration == 0)
		clearnote ();
	else
	{
		pdur = (int)(18 * duration);
		if (pdur == 0)
			pdur = 1;
		if (pitch == 0)
			calc = 0x0008;
		else
			calc = (unsigned int)(1193280 / pitch);

		if (playmode == 0)
			while (checknote ());

		addnote (calc, pdur);
	}
}

int embednum (int *i, char _far *string)
{
	int len = 0, total = 0, j, ordop = 1;

	while ((string[*i + len] >= '0') && (string[*i + len] <= '9'))
		len++;

	if (len < 0)
		len = 0;

	if (len)
		for (j = len - 1; j >= 0; j--)
		{
			total += ordop * (int)(string[*i + j] - 48);
			ordop *= 10;
		}

	*i += len;
	return (total);
}

void bplay (char _far *string)
{
	const float pitch[] = {1975.53, 2093.00, 2217.46, 2349.32, 2489.02,
		2637.02, 2793.83, 2959.96, 3135.96, 3322.44, 3520.00, 3729.31,
		3951.07, 4186.01};
	int i = 0, len = 0, j, k;
	float calc, durc, pitc;

	do;
	while (string[len++] != '\0');
	len--;
	if (len == 0) goto bplayend;
	do
		if ((string[i] >= 'a') && (string[i] <= 'z'))
			string[i] -= 32;
	while (i++ < len);
	i = 0;

	do
	{
		switch (string[i])
		{
			case 'O':
				i++;
				j = embednum (&i, string);
				if ((j >= 0) && (j <= 6))
					octave = j;
				else
					goto bplayend;
				break;
			case '>':
				i++;
				if (octave < 6)
					octave++;
				break;
			case '<':
				i++;
				if (octave > 0)
					octave--;
				break;
			case 'L':
				i++;
				j = embednum (&i, string);
				if ((j >= 1) && (j <= 64))
					deflength = j;
				else
					goto bplayend;
				break;
			case 'T':
				i++;
				j = embednum (&i, string);
				if ((j >= 32) && (j <= 255))
					tempo = j;
				else
					goto bplayend;
				break;
			case 'M':
				i++;
				switch (string[i])
				{
					case 'F':
						i++;
						playmode = 0;
						break;
					case 'B':
						i++;
						playmode = 1;
						break;
					case 'N':
						i++;
						notemode = 1;
						break;
					case 'L':
						i++;
						notemode = 2;
						break;
					case 'S':
						i++;
						notemode = 3;
						break;
					default:
						goto bplayend;
				}
				break;
			default:
				if ((string[i] >= 'A') && (string[i] <= 'G')
					|| (string[i] == 'P'))
				{
					j = (int)(string[i]);
					if (j == 'C')
						k = 1;
					if (j == 'D')
						k = 3;
					if (j == 'E')
						k = 5;
					if (j == 'F')
						k = 6;
					if (j == 'G')
						k = 8;
					if (j == 'A')
						k = 10;
					if (j == 'B')
						k = 12;
					if (j == 'P')
						k = 14;
					i++;
					if ((string[i] == '#') ||
						(string[i] == '+'))
					{
						k++;
						i++;
					}
					if (string[i] == '-')
					{
						k--;
						i++;
					}
					if (k == 14)
						pitc = 0;
					else
					{
						pitc = pitch[k];
						if (octave == 6)
							pitc *= 2;
						if (octave < 5)
						{
	for (k = 1; k < (6 - octave); k++)
		pitc /= 2;                      }
					}


					k = i;
					j = embednum (&i, string);
					if (k == i)
						j = deflength;
					calc = 1;
					if (string[i] == '.')
					{
						calc = 0.6666667;
						i++;
					}
					while (string[i] == '.')
					{
						i++;
						calc *= .5;
					}
					durc = (float)j * calc;
					durc = 3600/*4320*/ / (tempo * durc);

					calc = durc;
					if (notemode == 1)
						durc *= .94;
					if (notemode == 3)
						durc *= .75;

					bsound (pitc, durc);

					if ((notemode == 1) ||
						(notemode == 3))
						bsound (0, calc - durc);
				}
				else
					goto bplayend;
		}
	} while (i < len);


bplayend:;
}

/*
main ()
{
	timing (1);

	//bplay ("c4d8d8c16c16c16c16");

	bsound (600, .1);

	printf ("Done.\n");
	getch ();
	timing (2);
}
*/
