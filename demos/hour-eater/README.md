# Hour Eater

Small Commodore 64 text-mode hourglass. Sand runs down, pauses at the neck, then rewinds; Space exits to BASIC.

Build from `demos/` with `./build.sh hour-eater`. Source uses the shared `$0810` code area and under 1 KB of PRG payload; display uses stock character ROM and screen/color RAM. No bitmap or full-screen buffer.