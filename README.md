# ◈ OPN Stream

> Real-time payment streaming protocol on OPN Chain — stream tokens per-second.

**IOPn Builders Growth Programme · Season 1 · DeFi & Open Finance**

[![Live Demo](https://img.shields.io/badge/demo-live-1aff8c?style=flat-square)](https://opn-stream.vercel.app)
[![OPN Chain](https://img.shields.io/badge/network-OPN%20Testnet-4f8eff?style=flat-square)](https://testnet-explorer.iopn.tech)
[![License: MIT](https://img.shields.io/badge/license-MIT-white?style=flat-square)](LICENSE)

---

## What is OPN Stream?

OPN Stream is the first **real-time payment streaming protocol** on OPN Chain.

Instead of paying salaries or grants in lump sums, senders lock funds in a smart contract that releases them **every second** — continuously, to any wallet. Recipients withdraw their accrued tokens at any time. Senders can cancel and recover unstreamed funds instantly.

**Use cases:**
- DAO contributor payroll — pay per-second instead of monthly
- Freelancer payments — client streams, contractor withdraws as work happens
- Token vesting — linear unlock without a cliff
- Subscription billing — ongoing service payments

---

## How it works

```
Sender → createStream(recipient, duration) + deposit OPN
                ↓
         Contract holds funds
                ↓
    Tokens release per-second to recipient
                ↓
  Recipient → withdraw() anytime
  Sender   → cancel()   anytime (gets unstreamed balance back)
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Smart Contract | Solidity ^0.8.19, deployed on OPN Testnet |
| Frontend | Vanilla HTML/CSS/JS (single file, no build step) |
| Web3 | ethers.js v5 |
| Hosting | Vercel |
| Wallets | MetaMask, Rabby, OKX Wallet |

---

## Smart Contract

**File:** `contracts/OPNStream.sol`

**Functions:**

| Function | Description |
|---|---|
| `createStream(recipient, duration)` | Lock OPN and start streaming. `payable`. |
| `withdraw(streamId)` | Recipient claims accrued tokens. |
| `cancel(streamId)` | Sender cancels; unstreamed tokens refunded. |
| `getStreamedAmount(streamId)` | Total tokens streamed so far (view). |
| `getWithdrawableAmount(streamId)` | Available for recipient to withdraw (view). |
| `getSenderStreams(address)` | All outgoing stream IDs for an address. |
| `getRecipientStreams(address)` | All incoming stream IDs for an address. |
| `getStream(streamId)` | Full stream struct (view). |

**Events:**
- `StreamCreated(streamId, sender, recipient, deposit, startTime, endTime)`
- `Withdrawn(streamId, recipient, amount)`
- `StreamCancelled(streamId, senderRefund, recipientAmount)`

---

## Deploy the Contract (Remix IDE)

1. Open [Remix IDE](https://remix.ethereum.org)
2. Create a new file → paste `contracts/OPNStream.sol`
3. Compile with Solidity **0.8.19**
4. In **Deploy & Run**:
   - Environment: **Injected Provider** (connect MetaMask/Rabby)
   - Switch to **OPN Testnet** (Chain ID: 984, RPC: `https://testnet-rpc.iopn.tech`)
   - Click **Deploy**
5. Copy the deployed contract address
6. In `index.html`, replace `YOUR_CONTRACT_ADDRESS_HERE` with your address

---

## Add OPN Testnet to MetaMask

| Field | Value |
|---|---|
| Network Name | OPN Testnet |
| RPC URL | `https://testnet-rpc.iopn.tech` |
| Chain ID | `984` |
| Symbol | OPN |
| Explorer | `https://testnet-explorer.iopn.tech` |

---

## Run Locally

No build step needed — just open the file:

```bash
git clone https://github.com/marekma65/opn-stream
cd opn-stream
# open index.html in browser
```

Or serve with any static server:
```bash
npx serve .
```

---

## Deploy to Vercel

```bash
npm i -g vercel
vercel --prod
```

---

## Project Structure

```
opn-stream/
├── contracts/
│   └── OPNStream.sol    ← Smart contract
├── index.html            ← Full app (single file)
├── vercel.json           ← Vercel routing
└── README.md
```

---

## Security Notes

- No admin keys, no proxy, no upgradeability — immutable contract
- Integer division dust is refunded to sender on stream creation
- All state changes emit events for full on-chain auditability

---

## Author

**wija_** — [IOPn Builders Profile](https://builders.iopn.tech/b/wija) · [GitHub](https://github.com/marekma65)

Built for **IOPn Builders Growth Programme · Season 1 · DeFi & Open Finance**

---

## License

MIT
