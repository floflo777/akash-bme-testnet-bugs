#!/bin/bash
# Bug 03: Vault state uact balance does not match module account

NODE="https://testnetrpc.akashnet.net:443"
BME_MODULE="akash1klpwzlvfnw7j8gtdd0cuu9vaw9ermsmd37sg55"

echo "=== Vault state (virtual accounting) ==="
akash query bme vault-state --node "$NODE"

echo ""
echo "=== Module account balance (actual on-chain tokens) ==="
akash query bank balances "$BME_MODULE" --node "$NODE"

echo ""
echo "=== Comparison ==="
VAULT_UACT=$(akash query bme vault-state --node "$NODE" -o json 2>/dev/null | \
  python3 -c "import json,sys; d=json.load(sys.stdin); print([b['amount'] for b in d['vault_state']['balances'] if b['denom']=='uact'][0])" 2>/dev/null)
MODULE_UACT=$(akash query bank balances "$BME_MODULE" --node "$NODE" -o json 2>/dev/null | \
  python3 -c "import json,sys; d=json.load(sys.stdin); print([b['amount'] for b in d['balances'] if b['denom']=='uact'][0])" 2>/dev/null)

echo "vault_state uact:    $VAULT_UACT"
echo "module account uact: $MODULE_UACT"
echo ""
echo "These values should either match or the difference should be"
echo "documented and explained."
