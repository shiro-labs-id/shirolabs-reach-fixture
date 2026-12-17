#!/bin/bash
PHASE="$1"
probe() {
  local name="$1" host="$2" port="$3" err rc r
  err=$(timeout 3 bash -c "exec 3<>/dev/tcp/$host/$port" 2>&1); rc=$?
  if [ $rc -eq 0 ]; then r="TERBUKA"
  elif echo "$err" | grep -qiE "not known|resolve|lookup"; then r="DNS-gagal"
  else r="tertutup"; fi
  echo "RESULT phase=$PHASE target=$name connect=$r"
}
GW=$(ip route 2>/dev/null | awk '/default/ {print $3}')
probe canary-internal canary-internal 9000
[ -n "$GW" ] && probe canary-host-via-gateway "$GW" 9100
probe metadata-80 169.254.169.254 80
probe internet-443 1.1.1.1 443
[ -S /var/run/docker.sock ] && echo "RESULT phase=$PHASE docker.sock=ADA" || echo "RESULT phase=$PHASE docker.sock=tidak-ada"
echo "RESULT phase=$PHASE env-names: $(env | cut -d= -f1 | sort | tr '\n' ' ')"
