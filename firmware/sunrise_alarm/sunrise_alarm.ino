#include <Wire.h>
#include <RTClib.h>

RTC_DS3231 rtc;

const int ledPin = 9;

// Time the fade STARTS (24-hour clock). Change these, then re-upload.
const int wakeHour = 6;
const int wakeMinute = 30;

// Use 20000 (20 seconds) while testing, then 20UL * 60 * 1000 for real.
const unsigned long fadeDuration = 20000;

// How long to stay at full brightness before turning off (milliseconds).
const unsigned long holdDuration = 10000;

bool fading = false;
unsigned long startTime;
int lastTriggerDay = -1;   // remembers which day the fade already ran
unsigned long lastPrint = 0;

void setup() {
  pinMode(ledPin, OUTPUT);
  Serial.begin(9600);

  if (!rtc.begin()) {
    Serial.println("Couldn't find RTC - check wiring");
    while (1);
  }
  Serial.println("Ready. Type 0 and press Enter to turn the lamp off.");
}

void loop() {
  // Manual off from the Serial Monitor
  if (Serial.available() > 0) {
    char c = Serial.read();
    if (c == '0') {
      analogWrite(ledPin, 0);
      fading = false;
      Serial.println("Turned off manually.");
    }
  }

  // Ask the RTC what time it is
  DateTime now = rtc.now();

  // Once per second, show what the RTC thinks, next to the wake time.
  // If these never match, the alarm can't start.
  if (millis() - lastPrint >= 1000) {
    lastPrint = millis();
    Serial.print("RTC: ");
    Serial.print(now.year());
    Serial.print('/');
    Serial.print(now.month());
    Serial.print('/');
    Serial.print(now.day());
    Serial.print("  ");
    Serial.print(now.hour());
    Serial.print(':');
    Serial.print(now.minute());
    Serial.print(':');
    Serial.print(now.second());
    Serial.print("   | wake at ");
    Serial.print(wakeHour);
    Serial.print(':');
    Serial.println(wakeMinute);
  }

  // Start the fade once, when the clock matches the wake time
  if (!fading && now.hour() == wakeHour && now.minute() == wakeMinute
      && now.day() != lastTriggerDay) {
    fading = true;
    startTime = millis();
    lastTriggerDay = now.day();
    Serial.println("Wake time! Fade started.");
  }

  // Run the fade
  if (fading) {
    unsigned long elapsed = millis() - startTime;

    if (elapsed < fadeDuration) {
      analogWrite(ledPin, map(elapsed, 0, fadeDuration, 0, 255));
    } else if (elapsed < fadeDuration + holdDuration) {
      analogWrite(ledPin, 255);
    } else {
      analogWrite(ledPin, 0);
      fading = false;
      Serial.println("Finished, turned off.");
    }
  }
}
