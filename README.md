# Sunrise Alarm Lamp

A bedside lamp that wakes me with a slow artificial sunrise instead of an alarm sound. It runs on an Arduino Nano with a DS3231 real-time clock, and a MOSFET drives a 12 V LED strip. I set the wake time with an IR remote and see it on a 16x2 LCD. I hand-soldered the electronics on perfboard and housed them in a 3D-printed enclosure.

<p align="center">
  <img src="docs/images/00_finished_lamp.jpg" width="320" alt="The finished lamp lit up, with the LCD showing the time and Sunrise...">
</p>

**Build video (1 min):** 

https://github.com/user-attachments/assets/aa17a2b5-049b-43f8-b974-b8f42d2879b8



## Why I built it

I often get up before sunrise to surf before work, which meant waking up in the dark to a phone alarm. I wake up calmer and have a better day when I wake up with the sunrise. So I wanted my room to do that for me: at the wake time, the light rises slowly, like a sunrise, and then stays on.

## What it does

- At the wake time, the strip fades from off to full brightness over 20 minutes, stays on for 30 minutes, then turns off.
- **Setting the wake time:** press **OK**, type four digits (HHMM, 24-hour), press **OK**. The time is saved in EEPROM, so it survives unplugging.
- **#** turns the light off at any time. **\*** cancels typing.
- The LCD shows the current time on the top row. The bottom row shows the wake time, `Set wake __:__` while typing, `Sunrise...` during the fade, or short messages (`Saved!`, `Invalid time`).
- The DS3231 keeps time on its coin cell through power cuts.

## Hardware

| Part | Used |
|---|---|
| Microcontroller | Arduino Nano clone (ATmega328P, CH340 USB), in sockets on the board |
| Clock | DS3231 RTC module with coin cell (I2C, 0x68) |
| Display | LCD 1602 with I2C backpack (0x27) |
| Remote | IR receiver module (1838-type) + 17-key IR remote |
| Light | 12 V COB LED strip, cool white, cut to 3 m |
| Switch | IRLZ44N logic-level N-channel MOSFET (low-side) |
| Resistors | 220 Ω gate resistor, 10 kΩ gate pull-down (keeps the strip off while the Nano boots) |
| Power | 12 V 3 A adapter; the Nano runs from it through VIN |
| Board | 70 x 90 mm perfboard, screw terminals, female headers |

### Wiring

```
12 V adapter + ──┬─────────────── Strip +
                 └─ Nano VIN
Strip − ──────── Drain ┐
                       IRLZ44N
Nano D9 ─ 220 Ω ─ Gate ┤
                10 kΩ to GND
GND ─────────── Source ┘  (12 V − and Nano GND joined)

I2C:  A4 = SDA, A5 = SCL  →  DS3231 (0x68) and LCD backpack (0x27)
D7:   IR receiver signal
5V:   DS3231, LCD and IR receiver
```

Perfboard layout (parts side and wiring side):

<p align="center">
  <img src="docs/images/perfboard_layout.png" width="800" alt="Perfboard layout, top and underside">
</p>

## How the firmware works

`firmware/sunrise_alarm_remote/sunrise_alarm_remote.ino` is the lamp's sketch.

- `loop()` checks the remote, reads the RTC every 200 ms and refreshes the LCD every 200 ms.
- When the RTC's hour and minute match the wake time, the fade starts, once per day.
- The fade uses PWM on D9 (`analogWrite`), rising linearly from 0 to `maxBrightness`. `maxBrightness` is 180 (about 70%). I capped it while the strip was still 5 m long and drew more than the 3 A adapter can supply. Now that the strip is 3 m, I plan to raise the cap after checking how warm the core gets on a long run.
- At startup the sketch frees a stuck I2C bus and sets an I2C timeout (see problem 2 below).

## Build process

1. **Simulation (Sept 2026).** I checked the MOSFET wiring in Tinkercad before the parts arrived.
2. **Breadboard with an Arduino Uno (Oct–Nov 2026).** I built it in steps: a fade test, then a fade with a hard-coded alarm time, then the LCD, then the IR remote with EEPROM. This version woke me at 04:30.
3. **Perfboard with an Arduino Nano (Dec 2026).** The breadboard wouldn't fit in an enclosure, and its wires pulled out easily. I moved to a Nano on a 70 x 90 mm perfboard, with the modules in sockets and thicker 18 AWG wire for the strip current.
4. **Enclosure.** The OpenSCAD model was generated with Claude from my specs and my caliper measurements of each part. Before printing the full parts, I printed small fit tests: a perfboard clip with slots at three tolerances, the IR receiver pocket, and the front panel for the LCD. I adjusted the model from those, then printed everything in PLA on my Ender 3 Pro. The strip winds around a white core inside a thin diffuser tube.

<p align="center">
  <img src="docs/images/01_breadboard_parallel_lcd.jpg" width="250" alt="Breadboard version with the 16-pin parallel LCD">
  <img src="docs/images/02_breadboard_i2c_lcd_remote.jpg" width="250" alt="Breadboard version with the I2C LCD, setting the wake time">
  <img src="docs/images/04_perfboard_board.jpg" width="250" alt="Finished perfboard with the Nano, RTC and screw terminals">
</p>
<p align="center">
  <img src="docs/images/03_perfboard_soldering.jpg" width="380" alt="Soldering the perfboard">
  <img src="docs/images/05_printing_enclosure.jpg" width="285" alt="Printing an enclosure part on the Ender 3 Pro">
</p>

## Problems I hit and how I fixed them

### 1. The strip stayed dark, the adapter whined, and the Nano froze

At the wake time the LCD showed `Sunrise...`, but the strip stayed dark. The adapter made a high-pitched whine, and the remote stopped responding. I narrowed it down step by step:

- With the strip wired straight to the adapter, it lit. So the strip and the adapter were fine.
- With a blink sketch running and extra 5 V fed onto the MOSFET gate, the strip blinked with the sketch. So the MOSFET could switch.
- I measured voltages with a multimeter while D9 was HIGH. The MOSFET was fully on (0 V from drain to ground), but there was also **0 V across the strip itself**. Both ends of the strip were at the same voltage, so something was shorting them together.

**Cause:** on the underside of the board, the bare end of the strip's negative wire touched the joint of the strip's positive wire. When the MOSFET switched on, current flowed straight through that bridge to ground instead of through the strip. The adapter's overload protection cycled (the whine), and the supply dips froze the Nano.

**Fix:** I resoldered the joints, keeping the bare wire away from the neighbouring joint. **Lesson:** strip only ~3 mm of insulation, and check for bare wire running past other joints before powering up.

### 2. The lamp froze after I unplugged it and plugged it back in

The first power-up worked. After I unplugged it and plugged it back in, the LCD showed a row of blocks (power, but never initialized), and the remote did nothing. An I2C scanner sketch hung before finding any device.

I removed one module at a time. At first I suspected my soldering on the LCD connection, but the fault followed the clock module: the scan froze whenever the RTC was connected, even with the RTC alone on a breadboard. Removing the RTC's coin cell for 30 seconds cleared it.

**Cause (my diagnosis from the symptoms):** the DS3231 keeps running on its coin cell when the lamp is unplugged. The original sketch read the clock nonstop, so an unplug almost always cut a read in half. The RTC was left holding the data line (SDA) low, waiting for clock pulses that never came. At the next power-up, the sketch went straight to initializing the LCD, couldn't use the busy bus, and had no timeout, so it waited forever. The DS3231 datasheet describes this case and suggests clocking SCL until SDA is released.

**Fix:** at startup, the sketch now sends 9 clock pulses and a STOP to free the bus, sets a 25 ms I2C timeout, and reads the RTC only every 200 ms instead of thousands of times a second. After the fix, the lamp came back every time in a repeated unplug/replug test. I'd like to confirm the diagnosis on a logic analyzer.

### 3. My first soldering job broke the LCD

My first LCD was a 16-pin parallel display. It needed about 12 connections and a separate potentiometer for contrast. I soldered its header myself, the first time I'd soldered anything. When I tried to clear extra solder by scraping, some pads lifted and the display stopped working.

**Fix:** I switched to LCDs with an **I2C backpack**: 4 wires (VCC, GND, SDA, SCL), with a contrast trimmer on the backpack. **Lesson:** remove solder with wick or a pump, and never scrape pads.

### Smaller lessons

- **Strip always on:** the strip had leads on both ends, and one negative lead went straight to ground, bypassing the MOSFET.
- **Strip turned on when the LCD was connected:** another wire shared the MOSFET gate's breadboard row. The gate row now holds only the gate and its two resistors.
- **LCD dead and I2C scan hanging:** the breadboard's power rails were split in the middle. Since then, an I2C scan (`firmware/i2c_scanner`) is my first test.
- **Upload failed on the Nano clone:** it needed Tools → Processor → "ATmega328P (Old Bootloader)".
- **Strip too long:** the 5 m strip needed more current than the 3 A adapter supplies and didn't fit the enclosure, so I cut it to 3 m.

Full details of every problem, the parts list and the pin map are in [docs/BUILD_NOTES.md](docs/BUILD_NOTES.md).

## How I worked

This was a learning project. I used Claude (Claude Code) as my coding and debugging assistant: the firmware and the OpenSCAD enclosure model were written with it from my specs. I did the wiring, soldering, measurements, testing and fault isolation, and the printing and assembly.

## Next steps

- **Phone control:** move to an ESP32 to set the wake time from my phone (ordered).
- **A more natural sunrise:** a brightness curve that matches how the eye sees brightness (the current ramp is linear), and full brightness *at* the wake time rather than starting there.
- **Raise the brightness cap** after checking the core's temperature on a long run.
- **Custom PCB** (KiCad) to replace the hand wiring.
- **Logic analyzer:** confirm the I2C diagnosis in problem 2.

## Repository

```
firmware/
  sunrise_alarm_remote/   the lamp's sketch
  set_rtc_time/           sets the DS3231 from the computer's clock
  i2c_scanner/            lists the I2C devices that answer (expect 0x27 and 0x68)
  ir_code_reader/         prints the remote's button codes
  ...                     earlier steps (fade tests, LCD tests), kept for reference
enclosure/
  sunrise_tower.scad      OpenSCAD model (choose the part at the top of the file)
  stl/                    exported parts
docs/
  BUILD_NOTES.md          full engineering notes
  board_guide.html        step-by-step perfboard soldering plan (open in a browser)
  images/
```

### Building it

- **Libraries:** RTClib (Adafruit), LiquidCrystal_I2C, IRremote (v3 or later), plus the built-in Wire and EEPROM.
- **Board:** Arduino Nano, processor "ATmega328P (Old Bootloader)" for most clones.
- **Setting the clock:** upload `set_rtc_time`, check the time in the Serial Monitor, then **re-upload the lamp sketch right away**. Otherwise every reset writes the old compile time to the clock again.
