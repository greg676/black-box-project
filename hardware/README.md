# hardware/

Board-level files for the Black Box Project:

- Vivado constraints (XDC) for the BlackRock Pt V2 on the wide carrier, derived from [docs/PIN-MAP.md](../docs/PIN-MAP.md).
- Block-design wrappers that instantiate the packaged `dynamic_mcu` IP with AXI SmartConnect, DMA, and the TDM codec stream.
- Later: BlackStone (Arty Z7-20) and GreyBox (Kria KV260) board files.

No constraints or bitstreams are checked in yet.
