#!/bin/bash
# Bug 05: Oracle price feed config disabled but prices active

NODE="https://testnetrpc.akashnet.net:443"

echo "=== Price feed config (says disabled) ==="
akash query oracle price-feed-config akt --node "$NODE"

echo ""
echo "=== Aggregated price (working despite config) ==="
akash query oracle aggregated-price akt --node "$NODE"

echo ""
echo "=== Oracle params (source registered) ==="
akash query oracle params --node "$NODE"
