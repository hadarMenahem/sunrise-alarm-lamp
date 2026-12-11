#include <Wire.h>

void setup() {
  Serial.begin(9600);
  Wire.begin();
  Serial.println("Scanning the I2C bus...");
}

void loop() {
  int found = 0;

  // Try every possible address and see who answers
  for (byte address = 1; address < 127; address++) {
    Wire.beginTransmission(address);
    if (Wire.endTransmission() == 0) {
      Serial.print("Found a device at 0x");
      if (address < 16) Serial.print('0');
      Serial.println(address, HEX);
      found++;
    }
  }

  if (found == 0) {
    Serial.println("No devices found - check SDA/SCL/VCC/GND wiring");
  }
  Serial.println("---");
  delay(3000);
}
