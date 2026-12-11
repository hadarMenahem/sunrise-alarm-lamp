#include <Wire.h>
#include <RTClib.h>
#include <LiquidCrystal.h>

RTC_DS3231 rtc;

// LCD pins: RS, E, D4, D5, D6, D7
LiquidCrystal lcd(12, 11, 5, 4, 3, 2);

void setup() {
  lcd.begin(16, 2);          // 16 columns, 2 rows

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

  lcd.setCursor(0, 0);       // column 0, top row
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
