# Bug 05: Oracle price feed config disabled but prices active

## Summary

The oracle price feed configuration for AKT reports `enabled: false` with empty `price_feed_id` and `pyth_contract_address`, yet prices are actively flowing from a registered source. The aggregated price endpoint returns healthy prices with `is_healthy: true`.

## Severity

Medium. The configuration state is inconsistent with actual behavior. While the system works correctly in practice, this inconsistency could cause confusion for operators and monitoring tools.

## Steps to reproduce

```bash
NODE="https://testnetrpc.akashnet.net:443"

# 1. Check the price feed configuration
akash query oracle price-feed-config akt --node "$NODE"

# 2. Check the actual aggregated price (should contradict config)
akash query oracle aggregated-price akt --node "$NODE"

# 3. Check oracle params showing a source is registered
akash query oracle params --node "$NODE"
```

## Expected behavior

If `enabled: false`, the oracle should not be producing prices and `aggregated-price` should return an error or empty result. Alternatively, if prices are intentionally flowing through a non-Pyth mechanism, the `price-feed-config` should reflect `enabled: true`.

## Actual behavior

Price feed config:
```yaml
enabled: false
price_feed_id: ""
pyth_contract_address: ""
```

Aggregated price (working):
```yaml
aggregated_price:
  denom: akt
  median_price: "0.335301240000000000"
  num_sources: 1
  twap: "0.335390081739130435"
price_health:
  is_healthy: true
  has_min_sources: true
  total_healthy_sources: 1
```

The `feed_contracts_params` in oracle params does reference a Pyth feed ID, despite the config saying disabled:
```yaml
feed_contracts_params:
- '@type': /akash.oracle.v1.PythContractParams
  akt_price_feed_id: 0x4ea5bb4d2f5900cc2e97ba534240950740b4d3b89fe712a94a7304fd2fd92702
```

## Impact

- Monitoring systems checking `price-feed-config` may incorrectly report the oracle as offline
- Inconsistent configuration makes it harder to audit the oracle setup
- The actual source of prices is unclear from the configuration alone
