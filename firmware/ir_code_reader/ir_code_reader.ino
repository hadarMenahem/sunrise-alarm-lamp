#include <IRremote.hpp>

const int irPin = 7;   // signal pin of the IR receiver module

void setup() {
  Serial.begin(9600);
  IrReceiver.begin(irPin);
  Serial.println("Point the remote at the receiver and press buttons...");
}

void loop() {
  if (IrReceiver.decode()) {
    if (IrReceiver.decodedIRData.protocol != UNKNOWN) {
      Serial.print("Button code: 0x");
      Serial.println(IrReceiver.decodedIRData.command, HEX);
    } else {
      Serial.println("Unknown signal (try again, closer)");
    }
    IrReceiver.resume();   // get ready for the next button press
  }
}
