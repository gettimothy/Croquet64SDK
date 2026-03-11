# Setup Guide Overview

This directory contains the documentation that we used as we set out trying to get the original 32 bit Croquet running on a 64 bit squeak.
The "running commmentary" of this process is in howto.text

---

## Documents
### 0. Howto.text
This is the historical running commentary of what we did as we hacked our way forward. The document ends when we , with Claude.ai solve the TAvatarReplica problem. After that I had claude add a "project handoff" section.
With that document, you can start with a pristine squeak image and compile a vm for it, then import the Croquet objects into the image....etc..

### 1. Platform Prerequisites
CroquetDebugVM.org  describes compiling a VM with Bit Aligned Floating Point bult in
It also describes how to get gdb interacting with the debug vm


### 2. Getting my head around the archtecture documents
CroquetSDKHelp.org (a start at building a HelpTopic via Doc's org to HelpTopic conversion tool (a side project of mine))
ProgrammingCroquet.org  (first step at trying to document the croquet architecture...can be ignored.)
CroquetSDK64Hacking.org  (this is an org wrapper on the howto.text)
The Squeak Foreign Function Interface and its implementation demystified.pdf  Croquet uses FFI to talk to OpenGL. This document provides useful tips on FFI for understanding that subystem in squeak 


### 3. 32-bit Compatibility Libraries (Slackware)
*See [slackware-compat32.md](slackware-compat32.md)*

Once the port to 64 was up and running with the TAvatar appearance,  I got the original 32 bit Croquet running with 32 bit compat libraries...my system uses Alien-Bob's compat on Slackware
your system will vary.

The purpose in getting these 32 bit things running is to , down the line, test 64bit <-> 32Bit TIsland compatability? i.e. are the TIslands stand-alone machines that can communicate with any TISland on any machine?

Also, I got the original 32 bit apps installed on a QEMU Emulator...I did not get networking running on it as I was too busy with the hacking.


### 4. Running the 64-bit Port
*Work in progress.*

---

## Status

| Guide | Platform | Status |
|-------|----------|--------|
| slackware-compat32.md | Slackware 15.0 | ✅ Complete |
| linux-32bit.md | General Linux | 🔴 Needed |
| linux-64bit.md | General Linux | 🔴 Needed |

---

## Notes

*(Add your notes here)*
