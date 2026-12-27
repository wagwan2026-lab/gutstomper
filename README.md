# Gutstomper on Sui

A 3D pixel-art mech arena shooter with a testnet leaderboard and a victory badge.

- `index.html` is the whole game. It plays offline; only the Leaderboard screen uses the network.
- `arena.move` is the Move contract: a shared top-10 `Leaderboard` and a `KeepBreaker` badge.

## Live on Sui testnet

- Package: `0xf8a4dd583103303ec6e983c853e043a7331d9910071cfbb58efdffbf0167563a`
- Leaderboard (shared): `0x29d986d033074b9d355965802a32d07b5b0103ca6621759f4825a1a3d459c26e`
- Publish transaction: `DWdHmzwM6bsVp2LiXNyRHg3V6xNBQungTsEW6Twugd5M`

The IDs are set in `SUI_CONFIG` inside `index.html`.

## Play with a wallet

On a phone, open the hosted link inside the Slush app's browser. On desktop,
install the Slush extension. Set the wallet to **Testnet** and get test SUI
from the faucet.

## Known limit

Scores are reported by the browser, so someone can fake one. The contract only
rejects impossible values. A cheat-proof board needs a server that checks runs.
