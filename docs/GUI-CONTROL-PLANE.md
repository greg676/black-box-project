# GUI Control Plane

Migrated from the LOOM GUI design notes (2026-06-27) and the July UI widget mapping.
The display is the 2.4" ILI9341, 320x240, with an XPT2046 resistive pen touchscreen
(confirmed 2026-12-25).

The GUI is the control plane. It edits settings that the assembler turns into the DSP
microprogram. It does not process audio samples itself.

## Layout

```
+-----------------------------------------------+
| [>] [||] [ ] [o]   timer    o o o o            |  transport + selectors
+-----------------------------------------------+
|                                               |
|        active tab content                     |
|                                               |
+-----------------------------------------------+
|   Inputs  |  Mix  |  Output  |  Mastering     |
+-----------------------------------------------+
```

The top bar stays visible on every page: play, pause, stop, record, a timer, and four
selector dots.

## Pages: 4 tabs + Library

| Page | Contents |
| --- | --- |
| **Inputs** | Up to 6 input channel strips (scrollable). Each strip: name, record arm, low-resolution waveform. Tapping an empty strip opens an "Add Input" popup (source, gain, TDM slot). |
| **Mix** | Channel strips for active mix buses. Per-bus popup selects real-time DSP elements (EQ, compressor, reverb, delay). The June notes sized this as up to 6 elements per pipe across 6 pipes. |
| **Output** | Multitrack output routing, master mix levels, monitor mixing, recording-bus destinations. |
| **Mastering** | Same structure as Mix with heavier processing chains and more elements. The June notes mentioned HLS blocks here; in this project those effects are Migen DSP (or optional open-source HLS), not Vitis. |
| **Library** | Project save/load, SD card management, file export. |

## UX rules for 320x240 with a pen

1. Pen targets can be smaller than finger targets (about 15-20 px).
2. Modal full-screen popups for EQ and channel configuration, not side-by-side panels.
3. Transport bar persists on every page.
4. Channel strips scroll; about 6-8 visible at once.
5. Encoder-style faders: vertical drag on narrow strips.
6. Color: red dot recording, green armed, gray muted.

## Widget to control-plane mapping (July concepts)

| Widget | Effect on the action list |
| --- | --- |
| Channel fader | Updates the gain coefficient of that channel's input command |
| Pan | Updates pan, or adds a pan command |
| Mute / solo | Toggles mute; solo mutes the other channels |
| EQ / compressor buttons | Open editors for that command's coefficients |
| Track lane, overdub/punch, effect send/return, transport, meters | Create or modify the matching track, mix, send, transport, and meter commands |

Updates are double-buffered: the UI edits a pending list, and the engine swaps it in at
the next frame boundary. Gain, pan, and EQ changes can be ramped over a few frames to
avoid clicks.

## Implementation notes

- GUI state machine in controller firmware.
- Touch: XPT2046 coordinates, calibration transform, hit detection.
- Display: partial updates for meters and transport animation; full redraw on page change.
- Project data on SD card.
- Open from June: XPT2046 calibration matrix; an earlier display ID read returned zeros
  (a 5 V / 3.3 V mismatch was suspected). Not re-verified for this migration.
