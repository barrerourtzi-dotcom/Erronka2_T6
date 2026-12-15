#!/bin/bash
# SZI: DNS, DHCP eta Apache-ren egoera egiaztatu (irakurtzeko bakarrik, ez du ezer aldatzen).
# pve1-en exekutatzen da. QEMU Guest Agent bidez makinen barruan komandoak exekutatzen ditu.

main() {
  # Guest agent-aren JSON irteeratik testua atera
  irteera() { python3 -c '
import sys, json
raw = sys.stdin.read()
try:
    d = json.loads(raw)
    print((d.get("out-data") or "") + (d.get("err-data") or ""), end="")
except Exception:
    print(raw, end="")'; }

  # Linux makina batean bash komandoak
  lx() { local id=$1; shift; printf '%s\n' "$*" | qm guest exec "$id" --pass-stdin 1 --timeout 90 -- bash 2>&1 | irteera; }

  # Windows makina batean PowerShell komandoak
  pw() { local id=$1; shift; local b; b=$(printf '%s' "$*" | iconv -t UTF-16LE | base64 -w0)
         qm guest exec "$id" --timeout 120 -- powershell.exe -NoProfile -NonInteractive -EncodedCommand "$b" 2>&1 | irteera; }

  echo "===== 1. GUEST AGENT ====="
  for i in 100 107 110 111; do
    printf '%s %-16s ' "$i" "$(qm config $i | sed -n 's/^name: //p')"
    if qm agent "$i" ping >/dev/null 2>&1; then echo AGENTE_OK; else echo AGENTE_EZ; fi
  done

  echo "===== 2. BEZEROEN MAC-ak (DHCP erreserbetarako) ====="
  for i in 108 109; do printf '%s %s: ' "$i" "$(qm config $i | sed -n 's/^name: //p')"; qm config $i | grep -E '^net[0-9]' | tr '\n' ' '; echo; done

  if qm agent 107 ping >/dev/null 2>&1; then
    echo "===== 3. WS_T6: DNS ====="
    pw 107 '
Get-DnsServerZone | Select ZoneName,ZoneType,IsDsIntegrated,IsReverseLookupZone,DynamicUpdate | Format-Table -AutoSize | Out-String -Width 160
"Scavenging: " + (Get-DnsServerScavenging).ScavengingState + " / " + (Get-DnsServerScavenging).ScavengingInterval
"--- PTR 10.168.192 ---"
Get-DnsServerResourceRecord -ZoneName 10.168.192.in-addr.arpa -RRType Ptr -EA SilentlyContinue | % { $_.HostName + " -> " + $_.RecordData.PtrDomainName }
"--- PTR 20.168.192 ---"
Get-DnsServerResourceRecord -ZoneName 20.168.192.in-addr.arpa -RRType Ptr -EA SilentlyContinue | % { $_.HostName + " -> " + $_.RecordData.PtrDomainName }
"--- A core.lan ---"
Get-DnsServerResourceRecord -ZoneName core.lan -RRType A | % { $_.HostName + " -> " + $_.RecordData.IPv4Address }
'
    echo "===== 4. WS_T6: DHCP ====="
    pw 107 '
Get-DhcpServerv4Scope | Format-Table ScopeId,Name,StartRange,EndRange,State,LeaseDuration -AutoSize | Out-String -Width 160
foreach ($s in Get-DhcpServerv4Scope) {
  "--- " + $s.ScopeId + " ---"
  "Exclusiones: " + ((Get-DhcpServerv4ExclusionRange -ScopeId $s.ScopeId -EA SilentlyContinue | % { "$($_.StartRange)-$($_.EndRange)" }) -join ", ")
  "Reservas: " + ((Get-DhcpServerv4Reservation -ScopeId $s.ScopeId -EA SilentlyContinue | % { "$($_.IPAddress)=$($_.ClientId)" }) -join ", ")
  "Opciones: " + ((Get-DhcpServerv4OptionValue -ScopeId $s.ScopeId -EA SilentlyContinue | % { "$($_.OptionId)=$($_.Value -join "/")" }) -join ", ")
  "Concesiones: " + ((Get-DhcpServerv4Lease -ScopeId $s.ScopeId -EA SilentlyContinue | % { "$($_.IPAddress)=$($_.HostName)" }) -join ", ")
}
"--- DNS dinamikoa ---"
Get-DhcpServerv4DnsSetting | Select DynamicUpdates,DeleteDnsRROnLeaseExpiry,UpdateDnsRRForOlderClients | Format-List | Out-String
'
  else
    echo "===== 3-4. WS_T6: ez dago guest agent-ik ====="
  fi

  for i in 100 111 110; do
    echo "===== 5. APACHE $i $(qm config $i | sed -n 's/^name: //p') ====="
    if ! qm agent "$i" ping >/dev/null 2>&1; then echo "Ez dago guest agent-ik"; continue; fi
    lx "$i" '
hostname; apache2 -v 2>/dev/null | head -1
apache2ctl -S 2>&1 | grep -E "namevhost|port [0-9]+ " | sed "s/^ *//"
echo "sites: $(ls /etc/apache2/sites-enabled | tr "\n" " ")"
echo "conf:  $(ls /etc/apache2/conf-enabled | tr "\n" " ")"
grep -rhiE "^\s*(ServerTokens|ServerSignature|SSLProtocol|TraceEnable|Header\s+always|Redirect|RewriteRule)" /etc/apache2/ 2>/dev/null | sed "s/^ *//" | sort | uniq -c
for f in $(apache2ctl -S 2>/dev/null | awk "/port 80 namevhost/ {print \$NF}" | tr -d "()" | cut -d: -f1 | sort -u); do echo "--- $f"; grep -vE "^\s*(#|$)" "$f"; done
echo "--- curl http";  curl -sI http://localhost  | grep -iE "^(HTTP|Server|Location)"
echo "--- curl https"; curl -skI https://localhost | grep -iE "^(HTTP|Server|Strict|X-)"
'
  done
  echo "===== AMAIERA ====="
}
main "$@"
