#include <Wire.h>
#include <RTClib.h>
#include <LiquidCrystal_I2C.h>
#include <IRremote.hpp>
#include <EEPROM.h>

RTC_DS3231 rtc;
LiquidCrystal_I2C lcd(0x27, 16, 2);

const int ledPin = 9;   // MOSFET gate (through the 220 ohm resistor)
const int irPin  = 7;   // IR receiver "S" pin

// ---- Your remote's button codes ----
const uint8_t BTN_0 = 0x19, BTN_1 = 0x45, BTN_2 = 0x46, BTN_3 = 0x47, BTN_4 = 0x44;
const uint8_t BTN_5 = 0x40, BTN_6 = 0x43, BTN_7 = 0x07, BTN_8 = 0x15, BTN_9 = 0x09;
const uint8_t BTN_OK = 0x1C;
const uint8_t BTN_STAR = 0x16;   // * = cancel typing
const uint8_t BTN_HASH = 0x0D;   // # = turn the light off now

// ---- Fade settings ----
// For a quick test, change fadeDuration to 20000 (20 seconds).
const unsigned long fadeDuration = 20UL * 60 * 1000;   // 20 minutes to full brightness
const unsigned long holdDuration = 30UL * 60 * 1000;   // then stay on 30 minutes

// Brightness cap: 255 = 100%. 180 is about 70%, so the full 5 m strip
// (about 4.2 A) stays within the 3 A adapter. If you cut the strip to
// about 3 m, you can raise this to 255.
const int maxBrightness = 180;

// ---- State ----
int wakeHour = 6;        // when the fade STARTS (24-hour clock)
int wakeMinute = 0;

bool fading = false;
unsigned long startTime;
int lastTriggerDay = -1; // so the fade starts only once per day

bool editing = false;    // true while you are typing a new wake time
int typed[4];
int typedCount = 0;

char message[17] = "";   // short message shown for 2 seconds
unsigned long messageUntil = 0;
unsigned long lastScreen = 0;

// Turns a button code into a digit 0-9, or -1 if it isn't a number button
int digitFromCode(uint8_t code) {
  switch (code) {
    case BTN_0: return 0;  case BTN_1: return 1;  case BTN_2: return 2;
    case BTN_3: return 3;  case BTN_4: return 4;  case BTN_5: return 5;
    case BTN_6: return 6;  case BTN_7: return 7;  case BTN_8: return 8;
    case BTN_9: return 9;
  }
  return -1;
}

void showMessage(const char *text) {
  strncpy(message, text, 16);
  message[16] = '\0';
  messageUntil = millis() + 2000;
}

// EEPROM keeps its contents with the power off, so the wake time survives unplugging
void loadWakeTime() {
  int h = EEPROM.read(0);
  int m = EEPROM.read(1);
  if (h < 24 && m < 60) {   // an empty EEPROM reads 255, so ignore that
    wakeHour = h;
    wakeMinute = m;
  }
}

void saveWakeTime() {
  EEPROM.update(0, wakeHour);
  EEPROM.update(1, wakeMinute);
}

void handleRemote() {
  if (!IrReceiver.decode()) return;

  bool isRepeat = IrReceiver.decodedIRData.flags & IRDATA_FLAGS_IS_REPEAT;
  uint8_t code = IrReceiver.decodedIRData.command;
  IrReceiver.resume();          // ready for the next press
  if (isRepeat) return;         // ignore the "button still held" signal

  // # turns the light off at any time
  if (code == BTN_HASH) {
    analogWrite(ledPin, 0);
    fading = false;
    showMessage("Light off");
    return;
  }

  // Not typing yet: OK starts typing a new wake time
  if (!editing) {
    if (code == BTN_OK) {
      editing = true;
      typedCount = 0;
    }
    return;
  }

  // While typing:
  if (code == BTN_STAR) {
    editing = false;
    showMessage("Cancelled");
    return;
  }

  int d = digitFromCode(code);
  if (d >= 0) {
    if (typedCount < 4) typed[typedCount++] = d;
    return;
  }

  if (code == BTN_OK) {
    if (typedCount < 4) {
      showMessage("Type 4 digits");
      return;
    }
    int h = typed[0] * 10 + typed[1];
    int m = typed[2] * 10 + typed[3];
    if (h < 24 && m < 60) {
      wakeHour = h;
      wakeMinute = m;
      saveWakeTime();
      lastTriggerDay = -1;      // allow the new time to work today too
      showMessage("Saved!");
      editing = false;
    } else {
      showMessage("Invalid time");
      typedCount = 0;           // stay in typing mode, start over
    }
  }
}

void updateScreen(DateTime now) {
  char line[17];

  // Top row: current time
  snprintf(line, sizeof(line), "Time %02d:%02d:%02d   ",
           now.hour(), now.minute(), now.second());
  lcd.setCursor(0, 0);
  lcd.print(line);

  // Bottom row: a message, the typing view, or the wake time
  if (millis() < messageUntil) {
    snprintf(line, sizeof(line), "%-16s", message);
  } else if (editing) {
    char c[4];
    for (int i = 0; i < 4; i++) c[i] = (i < typedCount) ? ('0' + typed[i]) : '_';
    snprintf(line, sizeof(line), "Set wake %c%c:%c%c   ", c[0], c[1], c[2], c[3]);
  } else if (fading) {
    snprintf(line, sizeof(line), "Sunrise...      ");
  } else {
    snprintf(line, sizeof(line), "Wake %02d:%02d      ", wakeHour, wakeMinute);
  }
  lcd.setCursor(0, 1);
  lcd.print(line);
}

// Frees the I2C wires if the RTC got stuck.
// The RTC runs on its coin battery when the lamp is unplugged. If the power
// is cut while the Nano is in the middle of reading the time, the RTC keeps
// holding the data wire (SDA) low, waiting for the rest of the message, and
// everything on the I2C wires freezes. Sending it 9 clock ticks lets it
// finish, and a STOP signal tells it the message is over.
void i2cBusRecover() {
  const byte sdaPin = A4, sclPin = A5;
  // A wire is "high" when we let go of it (the modules' resistors pull it up)
  // and "low" when the Nano pulls it to ground. We never push it high.
  digitalWrite(sdaPin, LOW);
  digitalWrite(sclPin, LOW);
  pinMode(sdaPin, INPUT);
  pinMode(sclPin, INPUT);
  for (byte i = 0; i < 9; i++) {
    pinMode(sclPin, OUTPUT); delayMicroseconds(5);   // clock low
    pinMode(sclPin, INPUT);  delayMicroseconds(5);   // clock high
  }
  pinMode(sdaPin, OUTPUT); delayMicroseconds(5);     // data low...
  pinMode(sdaPin, INPUT);  delayMicroseconds(5);     // ...then released = STOP
}

void setup() {
  pinMode(ledPin, OUTPUT);
  analogWrite(ledPin, 0);

  i2cBusRecover();
  Wire.begin();
  Wire.setWireTimeout(25000, true);   // never wait forever on the I2C wires

  lcd.init();
  lcd.backlight();

  if (!rtc.begin()) {
    lcd.print("RTC not found");
    while (1);
  }

  IrReceiver.begin(irPin);
  loadWakeTime();
}

void loop() {
  handleRemote();

  // Read the clock 5 times a second instead of thousands of times,
  // so unplugging is much less likely to cut a reading in half.
  static DateTime now = rtc.now();
  static unsigned long lastRead = 0;
  if (millis() - lastRead >= 200) {
    lastRead = millis();
    now = rtc.now();
  }

  // Start the fade once, when the clock reaches the wake time
  if (!fading && now.hour() == wakeHour && now.minute() == wakeMinute
      && now.day() != lastTriggerDay) {
    fading = true;
    startTime = millis();
    lastTriggerDay = now.day();
  }

  // Run the fade
  if (fading) {
    unsigned long elapsed = millis() - startTime;
    if (elapsed < fadeDuration) {
      analogWrite(ledPin, map(elapsed, 0, fadeDuration, 0, maxBrightness));
    } else if (elapsed < fadeDuration + holdDuration) {
      analogWrite(ledPin, maxBrightness);
    } else {
      analogWrite(ledPin, 0);
      fading = false;
    }
  }

  // Refresh the screen 5 times a second
  if (millis() - lastScreen >= 200) {
    lastScreen = millis();
    updateScreen(now);
  }
}
