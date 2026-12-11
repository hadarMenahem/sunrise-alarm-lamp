const int ledPin = 9;

// How long the fade-up takes. Use 20000 (20 seconds) while testing,
// then switch to 20UL * 60 * 1000 for the real 20 minutes.
const unsigned long fadeDuration = 20000;

// How long to stay at full brightness before turning off (milliseconds).
// 0 = turn off right when the fade finishes.
const unsigned long holdDuration = 0;

unsigned long startTime;
bool running = true;

void setup() {
  pinMode(ledPin, OUTPUT);
  Serial.begin(9600);
  startTime = millis();   // remember when we started
  Serial.println("Fade started. Type 0 and press Enter to turn off.");
}

void loop() {
  // 1) Check if you typed something in the Serial Monitor
  if (Serial.available() > 0) {
    char c = Serial.read();
    if (c == '0') {
      analogWrite(ledPin, 0);
      running = false;
      Serial.println("Turned off manually.");
    }
  }

  if (!running) return;   // already finished or turned off: do nothing

  // 2) Work out how much time has passed since the start
  unsigned long elapsed = millis() - startTime;

  if (elapsed < fadeDuration) {
    // Still fading: brightness is the elapsed time scaled to 0-255
    analogWrite(ledPin, map(elapsed, 0, fadeDuration, 0, 255));
  } else if (elapsed < fadeDuration + holdDuration) {
    analogWrite(ledPin, 255);   // holding at full brightness
  } else {
    analogWrite(ledPin, 0);     // done: turn off
    running = false;
    Serial.println("Finished, turned off.");
  }
}
