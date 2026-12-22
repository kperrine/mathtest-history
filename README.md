# The History of Mathtest
Kenneth Perrine

![Mathtest math problem screen](http://mathtest.academiken.com/assets/graphics/mathscrn.gif)

This repo contains the source codes for historic versions of Mathtest, an educational math game written by Kenneth A. Perrine that he started writing in middle school.

Website for current version (insecure, straight-text): [http://mathtest.academiken.com/](http://mathtest.academiken.com/)

More history and technical notes: [http://mathtest.academiken.com/mathhist.html](http://mathtest.academiken.com/mathhist.html)

Contact: Kenneth Perrine, info@academiken.com. (The postal addresses, e-mail addresses and registration instructions inside these historic files are out of date and no longer in use; please don't send anything to them.)

## Testing the Waters

The very first of it!

### ["Version 0"](https://github.com/kperrine/mathtest-history/tree/main/MATH0)

Basic drill for solving multiplication problems interspersed with a simple game in 4-color CGA. Run this in GW-BASIC (version 3.20 from 1986 is known to work). GW-BASIC is Microsoft's and is not included here: copy your own `GWBASIC.EXE` into the `MATH0` folder and run `GO.BAT`.

### [Version 1](https://github.com/kperrine/mathtest-history/tree/main/MATH1)

Beefed up as a cohesive app, with appearance inspired by [Davidson *Math Blaster!* (the 1983 version!)](https://www.mobygames.com/game/1899/math-blaster/). Runs in GW-BASIC and compiles with QuickBASIC 2.0.

## Gone to Market

Now being distributed as Shareware, but offering a printed user manual and an "ad-free" experience in exchange for a registration fee.

### [Version 2.01 Shareware](https://github.com/kperrine/mathtest-history/tree/main/MATH201S) and [Version 2.01 Registered](https://github.com/kperrine/mathtest-history/tree/main/MATH201R)

Released under the business name, "BOCC Software". Runs and compiles with QuickBASIC 2.0.

(As for the proprietary message at the top of the source code, consider in 1991, with me entering into high school, that I wanted to be secret-careful about source code as I snail-mailed floppy disks to my friend Tom. There was no Internet as we know it today, and we weren't cool enough to be using BBSes.)

## Getting More Colorful

Continuing the Shareware trend, but now supporting 16-color EGA graphics!

### [Version 3.0 Shareware](https://github.com/kperrine/mathtest-history/tree/main/MATH30S) and [Version 3.0 Registered](https://github.com/kperrine/mathtest-history/tree/main/MATH30R)

In addition to running in EGA, this one also brought about the ability to run on fast PCs. I was learning how to create C and assembly language routines. I also wrote in the ability to do carrying, borrowing, long multiplication, and long division, plus new games. Runs and compiles with QuickBASIC 4.5; requires loading the .QLB QuickLibrary.

## Leaving a Legacy

### [Version 3.5 Freeware](https://github.com/kperrine/mathtest-history/tree/main/MATH35)

Just out of university and with the marketing "heyday" past (all ~$800 of it) I decided to no longer be trying to sell, also simplifying on-screen text. Again, QuickBASIC 4.5.

### [Version 3.6 Freeware](https://github.com/kperrine/mathtest-history/tree/main/MATH36)

For the new millennium, a "final" version to keep the essence of Mathtest good for as long as one could run 16-bit DOS programs on PCs... which wasn't very long without help from DOSBox. This also introduced a larger number font in math problems and the ability to review missed problems.

## Touching a New Domain

There's still a need for free software like this. And, I still haven't seen a math game do long division. Touchscreens, tablets and phones are replacing desktop PCs, and everything has a web browser.

### Version 3.7

Meant to curate the '90s Mathtest experience for the widest set of platforms today. I discovered from a recent experience a viable end-to-end solution for hosting a DOS game in a web browser with [js-dos](https://js-dos.com/overview.html). Mathtest has enough interactions that it had been high time to finally add mouse support to it, to facilitate interactivity made by touches on a touch interface. This plus simplifications in the user interface shall allow this middle-school inspired code to remain the true core of the game as it is run today.

## Other Platforms

With the help of AI, other platform ports are now available. (It only took 37 years to get them finished.)

* [Mathtest 1.0 for Apple II](Math1_Apple2/)
* [Mathtest 1.0 for Commodore 64](Math1_C64/)
