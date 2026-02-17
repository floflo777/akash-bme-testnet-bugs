# Bug 03: Vault state uact balance does not match module account

## Summary

The BME vault state reports holding ~7 billion uact in its `balances` field, but the actual on-chain balance of the BME module account holds only ~346K uact. The uakt balances match correctly. This creates a misleading picture of the vault's actual collateralization.

## Severity

High. The `balances` field in vault state uses the same name for two semantically different values: for uakt it reflects actual holdings (matches the module bank balance), while for uact it reflects net outstanding supply (total_minted minus total_burned). This inconsistency makes the vault state confusing to interpret and could lead auditors or tooling to draw wrong conclusions about the vault's actual token holdings.

## Steps to reproduce

```bash
NODE="https://testnetrpc.akashnet.net:443"

# 1. Query the vault state (virtual accounting)
akash query bme vault-state --node "$NODE"

# 2. Query the actual module account balance
# The BME module account is: akash1klpwzlvfnw7j8gtdd0cuu9vaw9ermsmd37sg55
akash query bank balances akash1klpwzlvfnw7j8gtdd0cuu9vaw9ermsmd37sg55 --node "$NODE"

# 3. Compare the uact values
```

## Expected behavior

The vault state `balances` should reflect the actual token holdings of the module account, or the documentation should clearly explain what the vault state balances represent if they are intentionally different from actual holdings.

## Actual behavior

As of block ~129700:

```
                  vault-state       module account      total supply
uact              7,232,296,449     345,771             7,232,296,449
uakt              21,755,031,057    21,755,031,057      100,269,950,804,946
```

The vault state `balances.uact` matches `total_supply` of uact exactly, confirming it tracks net ACT in circulation (total_minted minus total_burned = 14,420,448,514 - 7,188,152,065 = 7,232,296,449).

The vault state `balances.uakt` matches the module's actual bank balance.

So the same field (`balances`) means "actual tokens held" for uakt and "net tokens outstanding" for uact. These are fundamentally different concepts (asset vs liability) exposed through the same field name.

## Impact

- The field `balances` has inconsistent semantics depending on the denom
- For uakt: reflects actual collateral held by the vault (asset)
- For uact: reflects total ACT in circulation across all user accounts (liability)
- Any tooling, dashboard, or auditor reading `vault_state.balances` without understanding this distinction will misinterpret the vault's actual holdings
- The collateral ratio computation may rely on this field, and the meaning should be unambiguous
