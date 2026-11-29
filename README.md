# S-1 Controller

A Windows control surface for the Roland S-1 (AIRA Compact) over USB. It puts every
MIDI-controllable S-1 parameter on one screen, so you don't have to work through
SHIFT + pad menus on the hardware.

## Get it

**Windows installer (recommended):** download `S1-Controller-Setup-x.y.z.exe` from the
[latest release](https://github.com/rechandler/s1-controller/releases/latest) and run it.
It installs for your user only, so it doesn't need admin rights. It adds S-1 Controller to the
Start menu and the desktop, and it opens in its own window using Microsoft Edge (or Chrome).
You can uninstall it from Settings → Apps.

**In the browser:** open <https://rechandler.github.io/s1-controller/> in Edge or Chrome.
Nothing to install.

**From the files:** copy this folder to your PC and double-click `S1 Controller.cmd`.

## First run

1. Plug in the S-1 with USB-C. Windows installs the driver by itself.
2. Close any DAW that has the S-1 open. Windows lets only one program use a MIDI port at a time.
3. Click **Connect MIDI** and allow MIDI access. The app finds the S-1 ports by itself.

The app works offline. It is a single HTML file and uses the browser's built-in Web MIDI support.

## What it does

- **Menu settings tab**: the parameters the S-1 keeps behind SHIFT menus. These include portamento
  mode, time and on/off; bend ranges; LFO key trigger and sync; polyphony and chord voices;
  transpose; fine tune; noise and LFO modes; chorus type; delay and reverb time; and OSC Draw/Chop.
- **Full panel tab**: all 51 synth parameters, grouped as Oscillator, Draw/Chop, Filter, Envelope,
  LFO, Voice, Chord and Effects.
- **Search**: type `porta`, `bend`, `chord` or `cc 74` to jump to a setting.
- **Two-way**: when the S-1's MIDI CC transmit is on, turning a knob on the S-1 moves the slider in the app.
  A grey value means the app hasn't learned that setting yet.
- **Patches tab**: program change on channel 16, plus snapshots. A snapshot saves every known value,
  can send them all back to the S-1, and can be exported or imported as JSON.
- **Keyboard, bend, mod, expression, hold**: play with the mouse or the computer keys
  (`A W S E D F T G Y H U J K`, with `Z`/`X` for octave). **Panic** stops stuck notes.
- **Oscilloscope**: the S-1 also shows up in Windows as a USB audio input, so the app can show its
  live output. Click **Start**, allow microphone access, and pick the S-1 under **Input** (it is
  picked automatically when found). It has a triggered waveform view and a spectrum view, time and
  gain controls, and a readout of frequency, note, cents and peak level. Click the trace to freeze it.
  The app only listens to this audio. It never plays it back, so there's no feedback.
- **MIDI log**: shows every message sent and received, with parameter names.

## MIDI reference used

Default channels: synth on **ch 3**, program change on **ch 16** (programs 1–64). Change them in
the header if you changed them on the S-1.

| Section | CC |
|---|---|
| Performance | 1 mod, 11 expression, 64 damper, pitch bend |
| Oscillator | 14 range, 76 fine tune, 13 LFO→pitch, 15 pulse width, 16 PWM source, 19 square, 20 saw, 21 sub, 22 sub type, 23 noise, 78 noise mode, 18 bend sens |
| OSC Draw/Chop | 107 draw step/slope, 102 draw multiply, 103 chop overtone, 104 chop comb |
| Filter | 74 cutoff, 71 resonance, 24 env depth, 25 LFO depth, 26 key follow, 27 bend sens |
| Envelope | 73 A, 75 D, 30 S, 72 R, 29 trigger mode, 28 amp env mode |
| LFO | 3 rate, 12 waveform, 79 mode, 106 sync (fw 1.02+), 105 key trigger, 17 mod depth |
| Voice | 80 polyphony mode, 31 portamento mode, 5 portamento time, 65 portamento on/off, 77 transpose, 10 pan |
| Chord | 81–83 voices 2–4 on/off, 85–87 voices 2–4 key shift |
| Effects | 93 chorus type, 92 delay level, 90 delay time, 91 reverb level, 89 reverb time |

Sources: Roland's S-1 owner's manual (v1.02) MIDI implementation chart and control change list,
and the [midi.guide S-1 dataset](https://midi.guide/d/roland/s-1/) (CC-BY-SA-4.0).

**Switch parameters.** Switch settings are buttons: range, PWM source, sub osc type, noise mode,
draw switch, envelope trigger, amp mode, LFO waveform, LFO mode, sync and key trigger, polyphony mode,
portamento mode and chorus. The S-1 numbers switch positions 0, 1, 2…, so each button sends its
position number. The option order matches open-source S-1 editors ([s1_dashboard](https://github.com/jobarbo/s1_dashboard),
[s1-grid](https://github.com/pzuzarte/s1-grid)) and a [capture of the CCs a real S-1 sends](https://github.com/russellyvr/Synths)
for LFO waveform, range, PWM source, portamento mode and polyphony mode. Continuous settings, such as
fine tune, transpose, chord key shift and bend ranges, stay as sliders. Every parameter is defined in the
`SECTIONS` table at the top of the script in `index.html`.

## Troubleshooting

- **"No MIDI outputs found"**: another program is using the S-1 port, or the cable carries power
  only. Close the DAW and click **Rescan**.
- **Sliders don't follow the S-1**: pick the S-1 under **In**, and turn on CC transmit in the S-1's MIDI settings.
- **Nothing changes on the S-1**: check that **Synth ch** matches the S-1's MIDI channel, and that
  the S-1's MIDI receive (Rx) for CC is on.
- **Scope is flat**: pick the S-1 under **Input**, and play a note. If it's still flat, open
  Windows Sound settings → Input and check that the S-1 is enabled and not muted.
- **MIDI permission was denied**: click the lock icon in the address bar, set MIDI to Allow, then reload.

## Building

- `.github/workflows/installer.yml` builds the installer with Inno Setup (`installer/s1-controller.iss`)
  on every push. The `.exe` is attached to the workflow run. The version lives in `VERSION`: when a push
  to `main` carries a version that has no release yet, the workflow publishes release `v<version>` with
  the installer. To ship a new version, bump `VERSION`.
- `.github/workflows/pages.yml` publishes `index.html` and `assets/` to GitHub Pages on every push to `main`.
