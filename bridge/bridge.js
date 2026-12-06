// Local development bridge: Arduino sends one JSON object per line, e.g.
// {"cardUID":"346453C7"}
// This forwards the same JSON to the browser app at ws://localhost:8080.
const { SerialPort } = require("serialport");
const { ReadlineParser } = require("@serialport/parser-readline");
const WebSocket = require("ws");

const PORT_PATH = process.env.SERIAL_PORT;
const BAUD_RATE = Number(process.env.BAUD_RATE || 9600);
const WS_PORT = Number(process.env.WS_PORT || 8080);

if (!PORT_PATH) {
  console.error("Set SERIAL_PORT first. Example PowerShell: $env:SERIAL_PORT='COM3'");
  process.exit(1);
}

const wss = new WebSocket.Server({ port: WS_PORT });
wss.on("listening", () => console.log(`Browser bridge listening on ws://localhost:${WS_PORT}`));
wss.on("connection", () => console.log("Browser connected to RFID bridge"));

const serial = new SerialPort({ path: PORT_PATH, baudRate: BAUD_RATE });
const parser = serial.pipe(new ReadlineParser({ delimiter: "\n" }));
serial.on("open", () => console.log(`Arduino serial connected: ${PORT_PATH} @ ${BAUD_RATE}`));
serial.on("error", (err) => console.error("Serial error:", err.message));
parser.on("data", (line) => {
  try {
    const payload = JSON.parse(line.trim());
    if (!payload.cardUID) return;
    const message = JSON.stringify({ cardUID: String(payload.cardUID).replace(/\s+/g, "").toUpperCase() });
    for (const client of wss.clients) {
      if (client.readyState === WebSocket.OPEN) client.send(message);
    }
    console.log("RFID:", message);
  } catch {
    console.warn("Ignored non-JSON serial line:", line);
  }
});
