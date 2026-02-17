#!/bin/bash
# Bug 08: Closed leases with unspecified close reason

NODE="https://testnetrpc.akashnet.net:443"

echo "=== Step 1: Count close reasons across all closed leases ==="
akash query market lease list --state closed --node "$NODE" -o json --limit 200 2>&1 | \
  python3 -c "
import json,sys
d=json.load(sys.stdin)
leases=d.get('leases',[])
reasons={}
for l in leases:
    r=l.get('lease',{}).get('reason','')
    reasons[r]=reasons.get(r,0)+1
print(f'Total closed leases: {len(leases)}')
for k,v in sorted(reasons.items()):
    print(f'  {k}: {v}')
"

echo ""
echo "=== Step 2: List leases with unspecified reason ==="
akash query market lease list --state closed --node "$NODE" -o json --limit 200 2>&1 | \
  python3 -c "
import json,sys
d=json.load(sys.stdin)
for l in d.get('leases',[]):
    lease=l.get('lease',{})
    if lease.get('reason','')=='lease_closed_reason_unspecified':
        lid=lease.get('id',{})
        print(f'dseq={lid.get(\"dseq\")} owner={lid.get(\"owner\")} created={lease.get(\"created_at\")} closed={lease.get(\"closed_on\")}')
"
