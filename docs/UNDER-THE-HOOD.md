# Under the hood

| | |
|---|---|
| Bytes explained | 32,768, 100% |
| Code | 10,371 bytes |
| Data | 22,397 bytes |
| Instructions | 5,146 |
| Commented | 2,242, 43.6% |
| Routines and labels | 486 |
| sha1 of the dump | `de6db54cef2cc4cbcc09c57c8ed0a1ff01347b6e` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 984 are written by hand, besides the names of the routines; the rest say which variable, which data or which routine each thing is.

## How it aims

It takes the distance across and the distance down, divides the smaller by the larger and sees which of three ranges it falls in. With that and the two signs it gets **one of sixteen directions** (`apunta_al_otro`, 0x5497).

## A pose is two drawings

A robot is four sprites: legs and body, in two colours. There are thirteen poses, and **the rifle is painted over the body** each time, depending on where it aims (`monta_un_robot`, 0x4C13). They are built in two sets that take turns, so that you never see one half done.

## So that they do not vanish

The MSX only shows four sprites per line. The game sends the list **starting from a different place each time** (`manda_los_sprites_2`, 0x4B74).

## Chance comes from the cartridge itself

A pointer jumps around **inside the program**, and the byte it finds is the number (`al_azar`, 0x43FE).

## Half a ROM of scenes

The twenty take up fourteen kilobytes. Each brings where the two robots start, its squares and **its own drawings**, with repetitions counted (`descomprime`, 0x6D35). It also says from which character on something is ground, stops shots or breaks: the game knows nothing else about them.

![the drawings](imagenes/sprites.png)

*The drawings of the robots, in white.*

## What has been checked

- The scenes were set up by writing the scene, the place of the robots or their energy into memory, and then letting the game run on our emulator.
- The four secret scenes with their digit and with another, the diamond and the cross, the changes during the pause, the balls, choosing a scene and TAPE, all with the keys pressed.
- There are two other dumps with a few bytes changed, a disk copy and several versions on Italian tapes under other names. We have not looked into them.
- We have not tried loading a scene from tape, nor the game on a real MSX.
