// VISHVAS RC522 reader test sketch for Arduino Uno/Nano.
// Wiring (SPI): SDA/SS -> D10, SCK -> D13, MOSI -> D11, MISO -> D12,
// RST -> D9, 3.3V -> 3.3V, GND -> GND. Do NOT power RC522 with 5V.
// Install the MFRC522 library from Arduino Library Manager.
#include <SPI.h>
#include <MFRC522.h>

#define SS_PIN 10
#define RST_PIN 9
MFRC522 rfid(SS_PIN, RST_PIN);

void setup() {
  Serial.begin(9600);
  SPI.begin();
  rfid.PCD_Init();
  delay(100);
  Serial.println("VISHVAS RFID reader ready");
}

void loop() {
  if (!rfid.PICC_IsNewCardPresent() || !rfid.PICC_ReadCardSerial()) return;

  String uid = "";
  for (byte i = 0; i < rfid.uid.size; i++) {
    if (rfid.uid.uidByte[i] < 0x10) uid += "0";
    uid += String(rfid.uid.uidByte[i], HEX);
  }
  uid.toUpperCase();
  Serial.print("{\"cardUID\":\"");
  Serial.print(uid);
  Serial.println("\"}");

  rfid.PICC_HaltA();
  rfid.PCD_StopCrypto1();
  delay(800);
}
