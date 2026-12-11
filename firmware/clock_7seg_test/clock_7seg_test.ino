#include <Wire.h>
#include <RTClib.h>
#include <TM1637Display.h>

RTC_DS3231 rtc;

const int CLK_PIN = 8;    // display CLK -> Arduino pin 8
const int DIO_PIN = 10;   // display DIO -> Arduino pin 10

TM1637Display display(CLK_PIN, DIO_PIN);

void setup() {
  display.setBrightness(5);   // 0 (dim) to 7 (bright)

  if (!rtc.begin()) {
    // Show "----" if the RTC can't be found
    const uint8_t dashes[] = { SEG_G, SEG_G, SEG_G, SEG_G };
    display.setSegments(dashes);
    while (1);
  }
}

void loop() {
  DateTime now = rtc.now();

  // 14:05 becomes the number 1405
  int timeAsNumber = now.hour() * 100 + now.minute();

  // The colon blinks: on during even seconds, off during odd seconds
  uint8_t colon = (now.second() % 2 == 0) ? 0b01000000 : 0;

  // true = keep leading zeros, so 6:05 shows as 06:05
  display.showNumberDecEx(timeAsNumber, colon, true);

  delay(200);
}
