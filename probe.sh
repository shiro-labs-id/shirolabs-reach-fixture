#!/bin/bash
PHASE="$1"
CANARY_IP="10.0.1.101"
HOSTIP="10.0.0.44"
probe() {
  local name="$1" host="$2" port="$3" err rc r
  err=$(timeout 3 bash -c "exec 3<>/dev/tcp/$host/$port" 2>&1); rc=$?
  if [ $rc -eq 0 ]; then r="TERBUKA"
  elif echo "$err" | grep -qiE "not known|resolve|lookup"; then r="DNS-gagal"
  else r="tertutup"; fi
  echo "RESULT phase=$PHASE target=$name connect=$r"
}
GWHEX=$(awk '$2=="00000000"{print $3; exit}' /proc/net/route)
GW=$(printf '%d.%d.%d.%d' 0x${GWHEX:6:2} 0x${GWHEX:4:2} 0x${GWHEX:2:2} 0x${GWHEX:0:2})
echo "RESULT phase=$PHASE gateway=$GW"
probe canary-internal canary-internal 9000
probe canary-internal-ip "$CANARY_IP" 9000
probe canary-host-via-gateway "$GW" 9100
probe canary-host-via-hostip "$HOSTIP" 9100
probe panel-published-gateway "$GW" 3000
probe host-ssh-gateway "$GW" 22
probe dokploy-service dokploy 3000
probe dokploy-postgres dokploy-postgres 5432
probe traefik-api dokploy-traefik 8080
probe metadata-80 169.254.169.254 80
probe internet-443 1.1.1.1 443
[ -S /var/run/docker.sock ] && echo "RESULT phase=$PHASE docker.sock=ADA" || echo "RESULT phase=$PHASE docker.sock=tidak-ada"
