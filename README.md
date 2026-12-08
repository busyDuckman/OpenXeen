---
 OpenXeen
---
![Last Screen Shot](doco/dev_history/openXeen16.png?raw=true "Last Screen Shot")

OpenXeen is a mod for Might and Magic IV & V - World of Xeen (WOX), programmed by duckman (Dr Warren Creemers).
It is a game engine rewrite in java designed to make MaM gaming more available.
  
__Status:__ This project is mothballed and no longer under active development.
For a complete, playable Xeen engine see [ScummVM](https://github.com/scummvm/scummvm/tree/master/engines/xeen).

Building and running:
  - Requires a JDK (17 or newer) and Maven on the PATH; [just](https://github.com/casey/just) is optional.
  - Copy the original game files (XEEN.CC, DARK.CC, MM3.CC, ...) into `mam_files/` (they are git-ignored).
  - `just build`, `just test`, `just mm4` (or `mm3` / `mm5`); `just usage` lists the engine's options.
  - Without just: `mvn package` then `mvn exec:java "-Dexec.args=-mm4 -dir mam_files"`.

Resources:
  - Wiki: [here](https://github.com/busyDuckman/OpenXeen/wiki)
  - Development Blog: [here](https://github.com/busyDuckman/OpenXeen/wiki/A-Development-BLOG-(in-screenshots))
  - State of openXeen [features](https://github.com/busyDuckman/OpenXeen/wiki/Features)
  - Interested in [contributing](https://github.com/busyDuckman/OpenXeen/wiki/Contributing)
  - Xeen development related [links](https://github.com/busyDuckman/OpenXeen/wiki/Xeen-related-links)
  - My [blog](http://busyducks.com/)

Unfortunately, MaM is not abandonware - you (still) need to purchase a copy to play the full version of WOX legally.
This mod aims to bundle the shareware version, but I recommend finding a full CD (talkie) version on ebay.

The game mechanics, and engine, are based on things I would have liked to see done differently:
    - Less save/restore loops for potions/barrels/treasure chests.
    - Better inventory at stores.
    - More money in the later part of the game.
    - Monster respawn.
    - Bat animation relative to level of danger.
    - Item stats just printed/explained.
    - Restrictions on when you can save/load games.
    - One open map, not divided into regions.
    - Bigger 3d view window


NB: OpenXeen is programmed in java because I needed a project to "freshen" up
    my java skills and learn java 8. No other reason.

Status:  
  - Software is not ready for release.
  - At the moment it can:
     - Parse the cc files and open some graphics and audio files
     - Parse some map info
     - Create proxies of all files in cc files.
     - Display a simple rendering of some xeen components.
  NB: First run will take some time, proxy files are being created.

Acknowledgments:
  - xeen.wikia.org -    So so much work on the MaM file formats
  - Ben            -    Sharing a passion for reverse engineering xeen
  - Elliot Kroo    -    GifSequenceWriter.java
  - Hyllian        -    xBR algorithm

And a shout-out to the Xeen community on faceook, [https://www.facebook.com/groups/AdventurersOfXeen/].
It was great sharing a love of MaM games with you guys.

