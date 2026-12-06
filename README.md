# VISHVAS — Hardware-Assisted Voting Prototype

This ZIP brings together the HTML prototype you supplied, a Solidity voting contract based on your first contract's design, a Hardhat compile/deploy setup, an RC522 Arduino reader example, and a local serial-to-browser bridge.

## Important: what is and is not integrated

- `frontend/index.html` is your supplied VISHVAS interface, preserved as provided.
- The supplied interface currently records votes in its mock/Firebase flow. Its MetaMask code signs a message; that is **not** a blockchain transaction and does not call `Voting.sol`.
- `contracts/Voting.sol` is a separate working Solidity prototype. It enforces registered-wallet voting, one vote per registered wallet, candidate validation, and election states.
- The Arduino sketch emits RFID UIDs as JSON. The bridge forwards those messages to the browser's existing WebSocket listener.
- The browser app's RFID mapping and its simulated/Windows Hello biometric flow are not a certified fingerprint-reader integration.
- Firebase is optional in the supplied HTML. Without the injected Firebase configuration, the app falls back to in-memory mock mode; votes disappear when the page reloads.

Therefore this is a **ready-to-open development starter ZIP**, not a fully integrated or election-ready system. Do not use it for an actual public election or real voter data.

## Folder structure

```text
VISHVAS-Prototype/
├── frontend/
│   └── index.html              # Your supplied interface
├── contracts/
│   └── Voting.sol              # Solidity contract
├── scripts/
│   └── deploy.js               # Local Hardhat deployment
├── hardware/
│   └── rc522_reader.ino        # RC522 UID reader example
├── bridge/
│   └── bridge.js               # Serial -> WebSocket bridge
├── docs/
├── package.json
├── hardhat.config.js
└── README.md
```

## 1. Open the frontend

1. Extract the ZIP.
2. Open the extracted `VISHVAS-Prototype` folder in VS Code.
3. Open `frontend/index.html` with VS Code Live Server, or run a local static server from the `frontend` folder:

   ```powershell
   npx serve .
   ```

4. Open the local URL shown in the terminal. Chrome or Edge is recommended for Web Serial support.
5. The page can run in mock mode without Firebase. Use only the demo data already present in the HTML.

## 2. Compile and deploy the Solidity contract locally

Install Node.js first. In the VS Code terminal, from the project root:

```powershell
npm install
npm run compile
```

In Terminal 1, start a local blockchain:

```powershell
npm run node
```

In Terminal 2, deploy the contract:

```powershell
npm run deploy:local
```

Copy the contract address printed by the deploy command. This deploys only to your local development blockchain. The local Hardhat accounts and chain are for testing.

### Contract flow

1. The deployer becomes the administrator.
2. Four demonstration candidates are created.
3. The administrator registers wallet addresses while the election is Pending.
4. The administrator starts the election.
5. Each registered wallet can call `vote(candidateId)` once.
6. The administrator ends the election.
7. Candidate vote counts can be read with `getCandidateDetails(candidateId)`.

Candidate IDs start at `0`: Alok Sharma = 0, Bhumi Patel = 1, Chirag Singh = 2, Deepa Verma = 3.

## 3. Test the Solidity contract from a browser

Open `frontend/contract-demo.html` with Live Server. Connect MetaMask to the same local Hardhat network used for deployment, import a local Hardhat test account into MetaMask for development, paste the deployed contract address, and click **Load contract**. Use the deployer account to register voter wallet addresses and start/end the election. Switch MetaMask to a registered voter account to cast one vote. Never import a real wallet or use real funds for this demo.

## 4. Upload the RC522 sketch

1. Open `hardware/rc522_reader.ino` in Arduino IDE.
2. Install the `MFRC522` library through Library Manager.
3. Wire the RC522 to the Arduino using the pin notes at the top of the sketch. The RC522 is a 3.3V module; do not connect its VCC to 5V.
4. Select the correct board and COM port, then upload.
5. Open Serial Monitor at 9600 baud and tap a test card. The sketch prints a JSON line such as `{"cardUID":"346453C7"}`.

## 5. Run the serial bridge (optional)

The bridge requires the Arduino to be connected by USB. From the project root:

```powershell
npm install
$env:SERIAL_PORT="COM3"
npm run bridge
```

Replace `COM3` with the actual port shown in Arduino IDE. Keep the bridge terminal running. The HTML page tries to connect to `ws://localhost:8080` automatically.

## 6. Before connecting the supplied HTML app to the smart contract

The next integration task is to replace the `registerVote()` mock/Firebase write with an ethers.js contract call, add a contract address and ABI configuration, and make the logged-in hardware voter identity securely map to an approved wallet. This ZIP intentionally does not pretend that this integration is already complete.

Do not put private keys, real voter lists, PINs, Firebase service-account keys, or production credentials in GitHub. The demo HTML contains sample voter IDs/PINs and a demo wallet address; remove or replace all demo credentials before sharing the repository.

## Security and privacy limitations

- This is a student prototype for local testing, not a secure election product.
- A public blockchain exposes transaction activity and the candidate selected in this basic contract. It does not provide ballot secrecy.
- The contract has not been independently audited.
- RFID UID alone is not strong identity proof; cards can be copied or UID-cloned.
- Browser WebAuthn/Windows Hello does not guarantee direct access to a specific external fingerprint sensor.
- Firebase mock mode and client-side checks are not trusted election controls.
- Real elections require independent security review, privacy-preserving ballot design, legal/regulatory review, accessibility testing, operational controls, and end-to-end verifiability.
