const int ledPin = 9;

// Using 20 seconds for now so testing is fast.
// Once this looks right, change this to 20UL * 60 * 1000 for the real 20-minute fade.
const unsigned long fadeDuration = 20000;

void setup() {
  pinMode(ledPin, OUTPUT);
}

void loop() {
  unsigned long stepDelay = fadeDuration / 255;

  // Ramp brightness from fully off to fully on, one step at a time.
  for (int brightness = 0; brightness <= 255; brightness++) {
    analogWrite(ledPin, brightness);
    delay(stepDelay);
  }

  delay(5000);           // stay at full brightness for a bit, just so you can see it
  analogWrite(ledPin, 0); // reset off before repeating, so you can watch it fade again
  delay(2000);
}
