# Akash BME Testnet Bug Reports

Bug reports for the Akash BME (Burn-Mint Equilibrium) incentivized testnet.

- Chain: `testnet-8`
- RPC: `https://testnetrpc.akashnet.net:443`
- Akash version: `v2.1.0-a17`
- Testing date: 2026-02-17
- Tester wallet: `akash17swj98mahz4m6602ckj8qsawrjreda9gm8glg9`

## Bugs

| # | Title | Severity |
|---|-------|----------|
| 01 | [Dust mints permanently stuck in pending](01-dust-mints-stuck-pending/) | Critical |
| 02 | [Zero-amount ledger record stuck since block 18383](02-zero-amount-ledger-record/) | High |
| 03 | [Vault state uact balance does not match module account](03-vault-uact-balance-mismatch/) | High |
| 04 | [All active leases have contradictory state](04-lease-state-inconsistency/) | High |
| 05 | [Oracle price feed config disabled but prices active](05-price-feed-config-mismatch/) | Medium |
| 06 | [Escrow payments open with zero balance](06-escrow-zero-balance-open-state/) | High |
| 07 | [Orders permanently stuck in open state](07-orders-stuck-open-state/) | High |
| 08 | [Closed leases with unspecified close reason](08-lease-close-reason-unspecified/) | Medium |

## Reproduction

Each directory contains:
- `README.md` with a description of the bug and expected vs actual behavior
- `reproduce.sh` with commands to reproduce the issue
- `evidence/` with raw query outputs captured during testing

All commands use the standard `akash` CLI and target the public testnet RPC.
