# Bug 08: Closed leases with unspecified close reason

## Summary

9 out of 132 closed leases have `reason: lease_closed_reason_unspecified` instead of a meaningful close reason. Every lease closure should record why it was closed (owner request, insufficient funds, manifest timeout, etc.). The `unspecified` value is the protobuf zero-value default, indicating the reason was never set during the close operation.

## Severity

Medium. While the leases are correctly closed, the missing close reason makes it impossible to audit why they were terminated. This affects chain observability and debugging.

## Steps to reproduce

```bash
NODE="https://testnetrpc.akashnet.net:443"

# List closed leases and filter for unspecified reason
akash query market lease list --state closed --node "$NODE" -o json --limit 200 | \
  python3 -c "
import json,sys
d=json.load(sys.stdin)
for l in d.get('leases',[]):
    r=l.get('lease',{}).get('reason','')
    if r=='lease_closed_reason_unspecified':
        lid=l.get('lease',{}).get('id',{})
        print(f'dseq={lid.get(\"dseq\")} owner={lid.get(\"owner\")} closed={l.get(\"lease\",{}).get(\"closed_on\")}')
"
```

## Expected behavior

Every lease closure should set a specific reason:
- `lease_closed_owner` when the tenant closes their deployment
- `lease_closed_reason_manifest_timeout` when the manifest was never sent
- `lease_closed_insufficient_funds` when escrow is depleted
- Other specific reasons as applicable

## Actual behavior

Close reason distribution across 132 closed leases:
```
lease_closed_owner: 118
lease_closed_reason_manifest_timeout: 5
lease_closed_reason_unspecified: 9
```

All 9 unspecified leases share these characteristics:
- All serviced by the same provider (`akash1wr4663g2kydjw4vmwtqsy8f4fevnvntuuhyusn`)
- All closed within a narrow block range (124917 to 125980)
- 5 of 9 belong to the same owner (`akash17l8jv6gc73xhdk9hwfqyk6t3k8axw9fph35x9z`)
- One has an anomalous dseq value (1771299081878), far outside the normal range

The clustering suggests these leases were closed by a batch operation or state migration that did not populate the reason field.

## Impact

- Lease closure auditing is incomplete
- Root cause analysis of lease terminations is not possible for these 9 leases
- The batch closure pattern suggests a code path that bypasses reason assignment
