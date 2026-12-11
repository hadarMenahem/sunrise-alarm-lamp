#include <Wire.h>
#include <RTClib.h>
#include <LiquidCrystal_I2C.h>

RTC_DS3231 rtc;

// The LCD's I2C address. Most modules use 0x27; some use 0x3F.
// If the screen stays blank (after turning the contrast trimmer), try 0x3F.
LiquidCrystal_I2C lcd(0x27, 16, 2);

void setup() {
  lcd.init();         // start the LCD
  lcd.backlight();    // turn the backlight on

  if (!rtc.begin()) {
    lcd.print("RTC not found");
    while (1);
  }
  lcd.print("LCD works!");
  delay(1500);
  lcd.clear();
}

void loop() {
  DateTime now = rtc.now();

  lcd.setCursor(0, 0);   // column 0, top row
  lcd.print("Time ");
  print2digits(now.hour());
  lcd.print(':');
  print2digits(now.minute());
  lcd.print(':');
  print2digits(now.second());

  delay(200);
}

// Prints a number with a leading zero, so 7 shows as 07
void print2digits(int n) {
  if (n < 10) lcd.print('0');
  lcd.print(n);
}
