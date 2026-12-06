# Integration status

| Component | Included | Connected end-to-end? |
|---|---:|---:|
| Supplied HTML interface | Yes | Standalone; mock/Firebase vote storage |
| MetaMask wallet connection | Yes, in supplied HTML | Message signing only; no contract call |
| Solidity voting contract | Yes | Separate local Hardhat project |
| RFID RC522 sketch | Yes, example | Emits UID JSON over USB serial |
| Serial WebSocket bridge | Yes | Forwards UID JSON to browser listener |
| Fingerprint reader | No dedicated hardware driver | Existing UI uses browser WebAuthn/Windows Hello flow |
| HTML-to-Solidity voting transaction | Not yet | Must be implemented and tested |
| Quantum-resistant encryption | No | Not part of this package |

This status table is deliberately explicit so the prototype's current capabilities are not mistaken for a completed secure voting system.
