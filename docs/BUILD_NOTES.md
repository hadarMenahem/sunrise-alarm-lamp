# Sunrise Alarm Lamp: Build Notes

A DIY wake-up light. At a set time, a 12 V COB LED strip fades from off to
full brightness over 20 minutes, holds for 30 minutes, then switches off. The
wake time is set with an IR remote and shown on a 16x2 LCD. A DS3231
real-time clock keeps the time through power cuts.

It was built as a learning project: first a Tinkercad simulation, then a
breadboard with an Arduino Uno, then a soldered perfboard with an Arduino
Nano. These are my detailed engineering notes: parts, wiring, how the code
works, and every problem I hit along the way. The [README](../README.md) has
the short version. Details I haven't verified are marked *(not verified)*.

---

## 1. Parts list

| Part | Exact part used | Notes |
|---|---|---|
| Microcontroller (final) | Arduino Nano clone, ATmega328P, **CH340** USB chip, **USB-C** | Plugs into female header sockets on the perfboard. Upload with Board "Arduino Nano", Processor **"ATmega328P (Old Bootloader)"** |
| Microcontroller (v1) | Arduino Uno | Breadboard version only; retired |
| Real-time clock | **DS3231** module (I2C address **0x68**), with coin cell | Has a 6-pin header (32K, SQW, SCL, SDA, VCC, GND) and a 4-pin header (SCL, SDA, VCC, GND). The coin cell in the photos is a CR2032 *(not verified)* |
| Display | **LCD 1602** (16x2) with **I2C backpack**, address **0x27** | 4 pins: GND, VCC, SDA, SCL. Contrast = blue trimmer on the backpack. Backpack chip assumed PCF8574 *(not verified)*. A spare is on hand |
| Display (v1, retired) | 16-pin parallel LCD 1602 | Damaged while soldering (pads scraped); replaced by the I2C version |
| IR receiver | 3-pin module (−, +, S), about 18 x 15 mm board, right-angle header | Receiver can is marked "1838" in a photo, so likely a VS1838B-type *(not verified)* |
| IR remote | 17-key remote (0–9, *, #, OK, 4 arrows), **CR2025** battery | Codes listed in section 3 |
| LED strip | **12 V COB strip**, cool white, 8 mm wide, sticker **"12VCW50"** | Bought as a **5 m** reel with red/black leads on both ends. **Cut to 3 m** on a marked cut line, fed from one end only. Estimated ~10 W/m: ~50 W / ~4.2 A for 5 m, ~30 W / ~2.5 A for 3 m *(not verified: estimate from the label, not measured)* |
| Switching transistor | **IRLZ44N** logic-level N-channel MOSFET, TO-220 | Low-side switch on the strip's − wire |
| Gate resistor | **220 Ω** | Arduino pin 9 → MOSFET Gate; limits the pin's current when it switches |
| Pull-down resistor | **10 kΩ** | MOSFET Gate → ground; keeps the strip off while the Arduino boots |
| Power supply | **12 V 3 A DC adapter** (Europlug) | Barrel plug cut off; bare red/black wires go into a screw terminal. Cable about 4 mm thick |
| Board | **Perfboard 70 x 90 mm**, plain (every hole separate), blue | About 25 x 31 holes measured from a photo (an earlier note said 24 x 32) *(not verified)* |
| Connectors | Two 2-way screw terminals (12V in, strip), female header strips (2 x 15 for the Nano, 6 for the RTC, 4 for the LCD, 3 for the IR) | LCD and IR are connected by **200 mm male-to-female jumper wires** so they can sit in the front panel |
| Hookup wire | Solid-core: **18 AWG red** for the three strip-current wires, **22 AWG green** for everything else | |
| Libraries | RTClib (Adafruit), LiquidCrystal_I2C, IRremote (uses `IRremote.hpp` / `IrReceiver`, so version 3 or later), EEPROM, Wire | Exact library versions not recorded *(not verified)* |
| Enclosure | 3D printed in PLA on an Ender 3 Pro (OpenSCAD model `sunrise_tower.scad`) | Separate write-up; not covered here |

---

## 2. Pin map and wiring

### Arduino pins

| Arduino pin | Connects to | Purpose |
|---|---|---|
| **D9** (PWM) | 220 Ω → MOSFET **Gate** | Brightness signal (`analogWrite`) |
| **D7** | IR receiver **S** | Remote signal |
| **A4** (SDA) | RTC SDA and LCD SDA | I2C data, shared by both modules |
| **A5** (SCL) | RTC SCL and LCD SCL | I2C clock, shared by both modules |
| **5V** | RTC VCC, LCD VCC, IR + | Powers the three modules |
| **GND** (either GND pin) | RTC GND, LCD GND, IR −, MOSFET Source, 12V − | One common ground for everything |
| **VIN** | +12 V | Runs the Nano from the 12 V adapter (its on-board regulator makes 5 V). Never connect 12 V to the 5V pin |

### Power side

| From | To | Note |
|---|---|---|
| Adapter + (red) | 12V-in terminal + → strip terminal + → Nano VIN | The strip's + is always connected |
| Strip − (black) | MOSFET **Drain** | Never straight to ground, or the MOSFET can't switch the strip off (see problem 1) |
| MOSFET **Source** | Adapter − (black) and Nano GND | |
| MOSFET **Gate** | 220 Ω from D9, and 10 kΩ to ground | Nothing else may share the Gate's connection point (see problem 2) |

IRLZ44N legs, text facing you, legs pointing down: **Gate, Drain, Source**
from left to right.

- **Gate:** the control input from the Arduino.
- **Drain:** current comes in from the strip's − wire.
- **Source:** current leaves to ground.

### Perfboard notes

- The Nano's USB-C and both screw terminals' openings face the same long
  (90 mm) edge, which becomes the back of the lamp.
- The DS3231's 6-pin header leaves the module's edge, so the module stands
  upright in its socket. This makes it the tallest part, about 48 mm above
  the board.
- Wires run on the underside. Three wires carry the strip current and use
  18 AWG red: 12V+ to strip+, 12V− to Source, and strip− to Drain. The
  others use 22 AWG green.

---

## 3. How the code works (`sunrise_alarm_remote.ino`)

### Sunrise ramp

- **Trigger.** Once per day, when the RTC's hour and minute equal the saved
  wake time. `lastTriggerDay` stops it from restarting during the same
  minute. The wake time is when the fade **starts**, not when it reaches
  full brightness.
- **Duration.** `fadeDuration = 20UL * 60 * 1000` (20 minutes). For testing
  it is set to `20000` (20 seconds).
- **Curve: linear.**
  `analogWrite(9, map(elapsed, 0, fadeDuration, 0, maxBrightness))`.
  The first design discussion suggested an exponential curve, because eyes
  see brightness roughly logarithmically, but the code that was built uses
  a straight-line ramp. Pin 9 PWM is switched on and off very fast, and the
  percentage of "on" time sets the brightness.
- **Hold.** At `maxBrightness` for `holdDuration` = 30 minutes, then off.
- **Brightness cap.** `maxBrightness = 180` (about 70%) was added on
  3 Dec 2026, when the strip was still 5 m (~4.2 A) on a 3 A adapter. After
  cutting to 3 m (~2.5 A) the plan was to raise it to 230 for the first long
  run, check the PLA core's temperature, then go to 255. The sketch in this
  repository still uses 180.
- **Turn off early.** The **#** button turns the light off at any time.

### Setting the alarm with the remote

1. Press **OK**. The bottom row shows `Set wake __:__`.
2. Type 4 digits (HHMM, 24-hour clock).
3. Press **OK** to save, and `Saved!` shows for 2 seconds. An impossible time
   such as 2575 shows `Invalid time` and starts over, and fewer than 4 digits
   shows `Type 4 digits`.
4. **\*** cancels typing.

The wake time is written to **EEPROM** (bytes 0 and 1), so it survives power
cuts. An empty EEPROM reads 255, which is ignored, and the default is 06:00.
Held-button repeat signals are ignored.

Remote codes (IRremote `command` values) were read with `ir_code_reader.ino`:

| Key | Code | Key | Code | Key | Code |
|---|---|---|---|---|---|
| 1 | 0x45 | 6 | 0x43 | OK | 0x1C |
| 2 | 0x46 | 7 | 0x07 | * | 0x16 |
| 3 | 0x47 | 8 | 0x15 | # | 0x0D |
| 4 | 0x44 | 9 | 0x09 | up / down | 0x18 / 0x52 |
| 5 | 0x40 | 0 | 0x19 | left / right | 0x08 / 0x5A |

The arrow keys are unused. One idea was to use them to nudge the wake time
by ±5 minutes.

### What the LCD shows

- **Top row:** `Time HH:MM:SS`.
- **Bottom row, in priority order:** a 2-second message (`Saved!`,
  `Cancelled`, `Light off`, `Invalid time`, `Type 4 digits`), then
  `Set wake HH:MM` while typing, then `Sunrise...` during the fade and hold,
  otherwise `Wake HH:MM`.
- The screen refreshes every 200 ms. If the RTC isn't found at startup, it
  shows `RTC not found` and stops.

### Setting the clock (`set_rtc_time.ino`)

The DS3231 keeps time on its coin cell. To set it:

1. Upload `set_rtc_time.ino`, which calls
   `rtc.adjust(DateTime(F(__DATE__), F(__TIME__)))`, the computer's time at
   compile.
2. Then **immediately re-upload the lamp sketch**. Otherwise every restart
   sets the clock back to that compile time.

The RTC does not follow daylight saving, so set it again after a
clock change. Removing the coin cell erases the time.

### Startup safeguards (added 3 Dec 2026, see problem 13)

1. `i2cBusRecover()` sends 9 clock pulses on SCL and then a STOP, before
   `Wire.begin()`.
2. `Wire.setWireTimeout(25000, true)` limits how long an I2C call can wait.
3. `rtc.now()` is read every 200 ms instead of on every pass of `loop()`.

---

## 4. Problems we hit, in order

Problems 1–8 are recorded in the project notes only as one-line lessons, so
their exact narrowing-down steps aren't recorded here. Problems 9
onward come from the full transcript.

### Breadboard + Uno

**1. Strip stayed bright even with pin 9 LOW.**
- Root cause: the strip has leads on both ends, and one of the two black (−)
  wires went straight to ground, so current bypassed the MOSFET.
- Fix: both black wires go to the MOSFET Drain only.

**2. Strip turned on by itself when the LCD was connected.**
- Root cause: something else shared the breadboard row of the MOSFET Gate
  (the LCD backlight's 5 V), which pulled the Gate high.
- Fix: the Gate row holds only the Gate leg, the 220 Ω and the 10 kΩ.

**3. A resistor did nothing.**
- Root cause: both of its legs were in the same breadboard row, which
  short-circuits it.
- Fix: put the legs in different rows.

**4. The 16-pin parallel LCD was damaged while soldering its header.**
- Root cause: pads were scraped with metal while trying to clear solder,
  and some lifted.
- Fix: switched to an LCD with an I2C backpack (4 wires instead of 6+).
  Lesson: remove extra solder with wick or a pump, and never scrape pads.

**5. The RTC time was wrong after setting it from the compile time.**
- Root cause: the Arduino IDE reused a cached build, so `__DATE__` /
  `__TIME__` was older than expected *(details not recorded)*.

**6. The clock reset or the sketch restarted unexpectedly.**
- Root cause: opening the Serial Monitor resets the Uno. With a sketch that
  calls `rtc.adjust()` in `setup()`, each reset writes the old compile time
  to the RTC again *(not verified)*.

**7. The Arduino didn't run from the 12 V adapter.**
- Root cause: a faulty jumper wire that looked fine cut the VIN connection.
- Fix: swapped the wire. Lesson: when in doubt, swap the jumper.

**8. The I2C scan hung and the LCD looked dead.**
- Root cause: the breadboard's power rails were split in the middle, so the
  LCD's ground was on the unconnected half.
- Fix: bridged the rail halves. This is where the I2C scanner sketch
  (`i2c_scanner.ino`) became the standard first test: it lists every
  address that answers.

### Moving to the Nano and the perfboard

**9. Upload failed: "no upload port provided".**
- Narrowing down: unplugging and re-plugging didn't reveal the new port,
  because Windows listed many old COM ports.
- Fix: found the CH340 port under Device Manager → Ports (COM14 on this
  PC).

**10. Upload failed: `avrdude: stk500_getsync() ... not in sync: resp=0x9e`.**
- Root cause: the clone ships with the old Nano bootloader, which runs at a
  different upload speed.
- Fix: Tools → Processor → **ATmega328P (Old Bootloader)**.

**11. Soldering the wires was much harder than soldering parts.**
- Symptom: thick 18 AWG solid wire laid flat on 2.54 mm-pitch pads, with a
  high risk of bridges.
- What helped: tinning the wire and the pad first, flux paste for thick wire
  and reworked joints (the solder's own "Flux 1.8" core burns off within a
  few seconds of heating), less solder, and holding the wire with tweezers.
  Lesson: a custom PCB (EasyEDA or KiCad → Gerbers → JLCPCB or PCBWay) would
  remove all the hand-wired connections. That was noted for a version 2,
  not done.

**12. The multimeter's continuity test did nothing.**
- Symptom: a DT-832 showed "1" in beep mode with the probes apart, but no
  beep and no reading with the tips touching. The 200 Ω range also showed
  "1".
- Root cause: the meter's resistance and continuity functions are faulty.
  The 200 Ω range shows "-1" with the tips touching. Its DC voltage range
  works (checked on a battery on 10 Dec 2026), and voltage readings were used
  instead for problem 14.

**13. On the first USB power-up of the perfboard, the LCD showed a row of
blocks, and later the bus froze again after unplugging.**

This one took the longest. It happened several times.

*Session 1 (3 Dec 2026).*
- Symptom: the LCD backlight was on and the top row showed solid blocks,
  which is what an HD44780 LCD shows when it has power but has never been
  initialized. The Nano's and RTC's power LEDs were on.
- `i2c_scanner` printed nothing at all. A version with progress prints
  showed `start`, `wire started`, `scanning...` and then froze. So the
  first `Wire.endTransmission()` never returned: SDA or SCL was stuck low.
- Narrowing down:
  - Nano alone: `Nothing found`, and the loop kept running. The board's
    wires were OK.
  - RTC only: found `0x68`.
  - LCD only: `Nothing found` (the LCD's cable order was checked and was
    correct).
  - After unplugging and reseating everything: both `0x27` and `0x68`
    found, and the lamp sketch ran.
- At the time this was put down to a loose contact. In hindsight it may
  have been the same RTC lock-up described below *(not verified)*.

*Session 2 (same day).*
- After reseating the strip wires and powering up again, the scan froze
  whenever the RTC was plugged in, even with the RTC alone on a clean
  breadboard with only 4 wires to the Nano.
- **Removing the DS3231's coin cell for 30 seconds fixed it.** The scan
  found `0x68`, and the RTC went back on the perfboard and worked.

*Session 3 (same day), the "worked on first power-up, failed after
replugging" bug.*
- Everything worked. I unplugged USB and the 12 V adapter, plugged
  back in to show someone, and the lamp was frozen again: blocks on the LCD,
  and the scanner hung at `scanning...`.

**Root cause: what was wrong in the code.** This is a diagnosis from the
symptoms. It was not confirmed with a logic analyzer or oscilloscope.

The DS3231 has its own coin cell and keeps running when the lamp is
unplugged. Its datasheet says the I2C interface works whenever either VCC or the
battery is valid, and warns about exactly this case: if the microcontroller
resets in the middle of a read, the two can fall out of sync. Its suggested
recovery is to toggle SCL until SDA goes high, which is what the fix below
does. The Nano and LCD lose power. The
original sketch had three problems that together turned an ordinary unplug
into a lock-up:

1. **It read the RTC continuously.** `DateTime now = rtc.now();` was the
   first line of `loop()`, with no delay. The rest of `loop()` is fast, so
   the I2C bus was busy reading the DS3231 almost all the time, and a power
   cut was very likely to land in the middle of a read.
   - During a read, the DS3231 drives SDA to send its data bits, and the
     Nano provides the SCL clock.
   - If the Nano dies while the DS3231 is outputting a 0 bit, the DS3231,
     still powered by its battery, keeps holding SDA low and waits for
     clock pulses that never come.
   - It stays that way until it gets more clock pulses or loses power
     completely. That is why pulling the coin cell cured it.
2. **`setup()` assumed the bus was idle.** It went straight to `lcd.init()`,
   which starts I2C with `Wire.begin()` and sends commands. The Arduino AVR
   Wire library can't send a START condition while another device holds SDA
   low, and the sketch never tried to free the bus.
3. **There was no I2C timeout.** In the AVR core the Wire timeout is off by
   default [CHECK against the installed core version], so that first I2C
   write waited forever.
   - Because of that, `lcd.init()` never finished, so the LCD was never
     initialized (the row of blocks). The backpack's power-up default left
     the backlight on.
   - `rtc.begin()` was never reached, so even the `RTC not found` message
     couldn't appear.
   - The IR remote, including #, did nothing, because `loop()` never
     started.

This also explains the asymmetry seen while debugging. The fault followed
the RTC, the only battery-backed device on the bus, and not the LCD or the
board's wiring.

**Fix (3 Dec 2026, in `sunrise_alarm_remote.ino`).**
- **`i2cBusRecover()`**, run before `Wire.begin()`. It releases both lines,
  clocks SCL 9 times so a stuck device can finish shifting out its byte and
  release SDA, then sends a STOP (SDA low → high while SCL is high). It
  only ever pulls the lines low or releases them, letting the modules'
  pull-up resistors make them high.
- **`Wire.setWireTimeout(25000, true)`**, so a stuck bus makes the I2C call
  give up after 25 ms instead of hanging forever. `lcd.init()` and
  `rtc.begin()` call `Wire.begin()` again after this line. Whether the
  timeout setting survives those calls in the installed core hasn't been
  checked *(not verified)*.
- **RTC reads limited to every 200 ms** with `millis()`, matching the screen
  refresh rate. This shrinks the chance that an unplug cuts a read in half
  from almost certain to small.

**Status.**
- After uploading the fix on 5 Dec 2026, the lamp started and the LCD showed
  the time. The time was wrong only because the coin cell had been removed
  earlier, and was reset with `set_rtc_time.ino`.
- Replug test (11 Dec 2026): passed. I unplugged and replugged the lamp
  several times, and the time came back on the LCD every time.
- Operating rule: unplug USB and the adapter before removing or inserting
  any module.

**14. The strip stayed dark, the adapter whined, and the Nano froze when
the strip switched on.**

It first appeared on 3 Dec 2026, on the first 12 V test of the perfboard, and
was not solved then. It came back on 10 Dec 2026, after the enclosure was
printed, and was tracked down that day.

- **Symptom:** at the wake time the LCD showed `Sunrise...`, but the strip
  stayed dark. After a few seconds the adapter made a high-pitched whine,
  and **#** on the remote did nothing.
- **Narrowing down, in the order it was done:**
  1. Strip wired straight to the adapter: it **lit**, so the strip and the
     adapter were fine.
  2. Strip's black wire moved into the 12V-in − terminal, which skips the
     MOSFET: it **lit**.
  3. A blink sketch holding pin 9 fully HIGH for 3 s: **dark**.
  4. 5 V fed through a resistor onto the MOSFET Gate while the blink sketch
     ran: the strip followed the sketch's on/off rhythm. So the MOSFET
     switched, and pin 9 could still pull the Gate low.
  5. The adapter's stranded wire ends were frayed, with few strands left and
     one stray strand. They were re-stripped and tinned. That didn't fix it.
  6. Both red wires twisted together into the 12V-in + opening: still dark,
     still whining.
  7. Strip terminal empty, blink sketch: no whine.
  8. A fade-only sketch (no LCD, RTC or IR) on the adapter alone: dark. The
     whine came and went with the fade. The IR module's LED flickered with
     the whine, and the Nano's power LED stayed steady.
  9. Voltage readings (DT-832, DCV 20) while pin 9 was HIGH:
     - 12V-in terminal: about 12 V.
     - Strip terminal − to 12V −: **0 V**, so the MOSFET was fully on.
     - Across the strip's own + and − pads: **0 V**.
     - Strip + pad to ground: about 12 V.

     So both ends of the strip sat at the same voltage. Pressing on the
     strip while probing made it flash.
- **Root cause:** found by eye on the underside. Wire 3 (18 AWG, strip −
  terminal → MOSFET Drain) had a long bare end, and that bare end touched the
  joint where wire 8 leaves the strip + pin. This joined the strip's + and −
  on the board.
  - **MOSFET off:** nothing happens, because no current can flow. So the
    clock, LCD and remote worked normally.
  - **MOSFET on:** 12 V flows + → bridge → MOSFET → ground, bypassing the
    strip. That gave 0 V across the strip (dark) and overloaded the adapter
    (the whine is its overload protection cycling). The supply dips crashed
    or froze the Nano, which explains # not responding.
  - The touch depended on how the board was flexed, which is why results
    changed from test to test. That probably explains why test 7 showed no
    whine *(not verified)*.
- **Fix:** the joints were desoldered and redone, with the bare wire kept
  away from the neighbouring joint. The strip has faded up normally since.
- **Wrong turns along the way:** a loose screw-terminal clamp, a stray strand
  bridging the strip terminal's openings, and the adapter whining at low PWM
  duty. Each was ruled out by the tests above.
- **Lesson:** strip only about 3 mm of insulation off board wires. Before
  power-up, check that no bare wire runs past another net's joint, and
  insulate close spots with tape or hot glue. A 0 V reading across a load
  that should be powered means its two ends are shorted together.
- The 3 Dec occurrence was probably the same bridge *(not verified)*.

**15. Wrong time on the clock.**
- Symptom: the LCD showed about 4 a.m. at 8:51 p.m. (10 Dec 2026).
- Root cause: the DS3231's coin cell had been pulled out during problem 13,
  which erased the time, and the clock had not been set since.
- Fix: upload `set_rtc_time.ino`, check the time in the Serial Monitor, then
  re-upload `sunrise_alarm_remote.ino` straight away. Adding a space to the
  file before uploading forces a fresh build, so a cached old compile time
  isn't written (see problem 5).

**16. Strip too long for the adapter and the enclosure.**
- Root cause: the 5 m strip needs ~4.2 A (estimate) from a 3 A adapter, and
  needed 16 turns on the core.
- Fix: cut to 3 m (~2.5 A, 10 turns) on a marked cut line, with the cut end
  taped. The leftover 2 m keeps its own leads.
- No resistor change was needed. The resistors are on the Gate side, not in
  the strip's current path.

---

## 5. Versions

| Version | Hardware | Software | Status |
|---|---|---|---|
| v0: simulation (Sept 2026) | Tinkercad: Uno, generic nMOS transistor, plain LED on 5 V | Basic PWM fade | Checked the wiring logic before the parts arrived |
| v1: breadboard (Oct–Nov 2026) | **Arduino Uno**, IRLZ44N, 220 Ω + 10 kΩ, DS3231, 12 V 3 A adapter (Uno on VIN), 5 m strip (both ends' leads in parallel) | Stages: `fade_test.ino` → `fade_then_off.ino` (type 0 in Serial Monitor to stop) → `sunrise_alarm.ino` (wake time hard-coded, Serial log) → parallel LCD (`lcd_clock_test.ino`, pins 12, 11, 5, 4, 3, 2) → I2C LCD (`lcd_i2c_clock_test.ino`) → **`sunrise_alarm_remote.ino`** (IR remote on D7, EEPROM) | Worked; woke me at 04:30. A TM1637 7-segment clock (`clock_7seg_test.ino`, pins 8/10) was also tried; whether it was used in the build is unknown *(not verified)*. An ESP32 for phone control is the planned next step |
| v2: perfboard (Dec 2026) | **Arduino Nano clone (CH340, USB-C)** in sockets on a **70 x 90 mm perfboard**; RTC standing upright in a socket; LCD and IR on 200 mm jumper wires to the front panel; two screw terminals; strip cut to **3 m** | Same sketch, plus I2C bus recovery, Wire timeout, 200 ms RTC reads and `maxBrightness` (3 Dec 2026) | Working on the 12 V adapter alone after the fix in problem 14 (10 Dec 2026). Enclosure ("tower", OpenSCAD) printed and assembled (11 Dec 2026). Next step considered: a custom PCB |

---

## Files

| Path | Purpose |
|---|---|
| `firmware/sunrise_alarm_remote/` | Final lamp sketch |
| `firmware/set_rtc_time/` | Sets the DS3231 from the computer's clock; re-upload the lamp sketch afterwards |
| `firmware/i2c_scanner/` | Lists the I2C addresses that answer (expect 0x27 and 0x68) |
| `firmware/ir_code_reader/` | Prints the remote's button codes |
| `firmware/fade_test/`, `fade_then_off/`, `sunrise_alarm/`, `lcd_clock_test/`, `lcd_i2c_clock_test/`, `clock_7seg_test/` | Earlier steps, kept for reference |
| `enclosure/` | OpenSCAD model of the "tower" enclosure (`sunrise_tower.scad`) |
| `docs/images/perfboard_layout.png` | Perfboard layout, parts side and wiring side |
| `docs/board_guide.html` | Step-by-step perfboard soldering guide (open in a browser) |
