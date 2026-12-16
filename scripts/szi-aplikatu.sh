#!/bin/bash
# SZI: DNS eta DHCP (WS_T6) eta Apache-ren optimizazioa (GLPI, intraneta, WordPress).
# pve1-en exekutatzen da:   ... | bash -s ws    (DNS eta DHCP, WinRM bidez)
#                           ... | bash -s web   (Apache, SSH bidez)
# pve1-i aldi baterako IP bat jartzen dio vmbr1-en (LAN 192.168.10.0/24) eta amaieran kentzen du.

main() {
MODUA="${1:-}"
LANIP=""

hasi_sarea() {
  for c in 250 249 248; do
    if ! arping -q -c2 -i vmbr1 -S 0.0.0.0 192.168.10.$c >/dev/null 2>&1; then LANIP=192.168.10.$c; break; fi
  done
  [ -z "$LANIP" ] && { echo "Ez dago IP librerik vmbr1-en"; exit 1; }
  echo ">> pve1-en aldi baterako IPa: $LANIP (vmbr1)"
  ip route del 192.168.10.0/24 via 192.168.71.136 2>/dev/null
  ip addr add "$LANIP/24" dev vmbr1
  ip route replace 192.168.20.0/24 via 192.168.10.254
  trap amaitu_sarea EXIT
}

amaitu_sarea() {
  ip route del 192.168.20.0/24 via 192.168.10.254 2>/dev/null
  ip addr del "$LANIP/24" dev vmbr1 2>/dev/null
  ip route replace 192.168.10.0/24 via 192.168.71.136
  echo ">> pve1-en sarea lehengoratuta (aldi baterako IPa kenduta)"
}

ws() {
  python3 -c 'import winrm' 2>/dev/null || { echo ">> python3-winrm instalatzen..."; apt-get install -y -qq python3-winrm >/dev/null; }
  timeout 3 bash -c '</dev/tcp/192.168.10.1/5985' 2>/dev/null || { echo "WS_T6: 5985 portua (WinRM) itxita"; return 1; }
  python3 - <<'PY'
import base64, getpass, hashlib, html, re, struct, sys

# OpenSSL 3-k MD4 desgaituta du, eta NTLM-k behar du: Python hutsezko MD4 bat (prozesu honetarako bakarrik)
def _md4(data):
    rol = lambda x, n: ((x << n) | (x >> (32 - n))) & 0xffffffff
    m = bytearray(data) + b'\x80'
    m += b'\x00' * ((56 - len(m) % 64) % 64)
    m += struct.pack('<Q', (len(data) * 8) & 0xffffffffffffffff)
    h = [0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476]
    for o in range(0, len(m), 64):
        X = struct.unpack('<16I', bytes(m[o:o + 64]))
        a, b, c, d = h
        for i in range(16):
            t = (a + ((b & c) | (~b & d)) + X[i]) & 0xffffffff
            a, b, c, d = d, rol(t, (3, 7, 11, 19)[i % 4]), b, c
        for i in range(16):
            t = (a + ((b & c) | (b & d) | (c & d)) + X[(i % 4) * 4 + i // 4] + 0x5a827999) & 0xffffffff
            a, b, c, d = d, rol(t, (3, 5, 9, 13)[i % 4]), b, c
        for i in range(16):
            k = (0, 8, 4, 12, 2, 10, 6, 14, 1, 9, 5, 13, 3, 11, 7, 15)[i]
            t = (a + (b ^ c ^ d) + X[k] + 0x6ed9eba1) & 0xffffffff
            a, b, c, d = d, rol(t, (3, 9, 11, 15)[i % 4]), b, c
        h = [(x + y) & 0xffffffff for x, y in zip(h, (a, b, c, d))]
    return struct.pack('<4I', *h)

if _md4(b'').hex() != '31d6cfe0d16ae931b73c59d7e0c089c0' or _md4(b'abc').hex() != 'a448017aaf21d8525fc10ae87aa6729d':
    sys.exit('MD4 inplementazioak huts egin du')

class _M4:
    def __init__(self, d=b''): self.d = bytes(d)
    def update(self, d): self.d += bytes(d)
    def digest(self): return _md4(self.d)
    def hexdigest(self): return self.digest().hex()

_jatorrizkoa = hashlib.new
def _new(name, data=b'', **kw):
    if name.lower() == 'md4':
        try:
            return _jatorrizkoa(name, data, **kw)
        except ValueError:
            return _M4(data)
    return _jatorrizkoa(name, data, **kw)
hashlib.new = _new

import winrm

DNS = r'''
$fqdn = ([System.Net.Dns]::GetHostByName($env:COMPUTERNAME)).HostName
function Ptr($zona,$izena,$helburua){
  if(-not (Get-DnsServerResourceRecord -ZoneName $zona -Name $izena -RRType Ptr -EA SilentlyContinue)){
    Add-DnsServerResourceRecordPtr -ZoneName $zona -Name $izena -PtrDomainName $helburua; "PTR gehituta: $izena.$zona -> $helburua"
  } else { "PTR badago: $izena.$zona" } }
if(-not (Get-DnsServerZone -Name '40.168.192.in-addr.arpa' -EA SilentlyContinue)){
  Add-DnsServerPrimaryZone -NetworkId '192.168.40.0/24' -ReplicationScope Forest -DynamicUpdate Secure; 'Eremua sortuta: 40.168.192.in-addr.arpa'
} else { 'Eremua badago: 40.168.192.in-addr.arpa' }
Ptr '10.168.192.in-addr.arpa' '1' ($fqdn + '.')
if(-not (Get-DnsServerResourceRecord -ZoneName core.lan -Name nas -RRType A -EA SilentlyContinue)){
  Add-DnsServerResourceRecordA -ZoneName core.lan -Name nas -IPv4Address 192.168.10.8; 'A gehituta: nas.core.lan -> 192.168.10.8'
} else { 'A badago: nas.core.lan' }
Ptr '10.168.192.in-addr.arpa' '8' 'nas.core.lan.'
$a = @(Get-DnsServerResourceRecord -ZoneName core.eus -Name nas -RRType A -EA SilentlyContinue)[0]
if($a -and "$($a.RecordData.IPv4Address)" -ne '192.168.10.8'){
  $b = $a.Clone(); $b.RecordData.IPv4Address = [System.Net.IPAddress]'192.168.10.8'
  Set-DnsServerResourceRecord -ZoneName core.eus -OldInputObject $a -NewInputObject $b; 'A eguneratuta: nas.core.eus -> 192.168.10.8'
} elseif($a) { 'A zuzena: nas.core.eus -> 192.168.10.8' }
foreach($z in 'core.lan','10.168.192.in-addr.arpa','20.168.192.in-addr.arpa','40.168.192.in-addr.arpa'){
  if(Get-DnsServerZone -Name $z -EA SilentlyContinue){ Set-DnsServerPrimaryZone -Name $z -DynamicUpdate Secure -EA SilentlyContinue } }
Set-DnsServerScavenging -ScavengingState $true -ScavengingInterval 7.00:00:00 -RefreshInterval 7.00:00:00 -NoRefreshInterval 7.00:00:00 -ApplyOnAllZones
'--- EMAITZA ---'
Get-DnsServerZone | ? { -not $_.IsAutoCreated -and $_.ZoneName -ne 'TrustAnchors' } | Select ZoneName,ZoneType,IsReverseLookupZone,DynamicUpdate,@{n='Aging';e={(Get-DnsServerZoneAging $_.ZoneName -EA SilentlyContinue).AgingEnabled}} | Format-Table -AutoSize | Out-String -Width 150
'Scavenging: ' + (Get-DnsServerScavenging).ScavengingState + ' (' + (Get-DnsServerScavenging).ScavengingInterval + ')'
'--- PTR 10.168.192 ---'
Get-DnsServerResourceRecord -ZoneName 10.168.192.in-addr.arpa -RRType Ptr | % { '192.168.10.' + $_.HostName + ' -> ' + $_.RecordData.PtrDomainName }
'--- Probak ---'
'192.168.10.1 -> ' + (Resolve-DnsName 192.168.10.1 -Server 127.0.0.1 -EA SilentlyContinue).NameHost
'192.168.10.8 -> ' + (Resolve-DnsName 192.168.10.8 -Server 127.0.0.1 -EA SilentlyContinue).NameHost
'nas.core.lan -> ' + (Resolve-DnsName nas.core.lan -Server 127.0.0.1 -EA SilentlyContinue).IPAddress
'nas.core.eus -> ' + (Resolve-DnsName nas.core.eus -Server 127.0.0.1 -EA SilentlyContinue).IPAddress
'''

DHCP = r'''
function IpZ($ip){ $b=([System.Net.IPAddress]"$ip").GetAddressBytes(); [Array]::Reverse($b); [BitConverter]::ToUInt32($b,0) }
$s10 = Get-DhcpServerv4Scope | ? { "$($_.ScopeId)" -eq '192.168.10.0' }
if($s10){
  foreach($ip in '192.168.10.1','192.168.10.2','192.168.10.3','192.168.10.6','192.168.10.7','192.168.10.8','192.168.10.254'){
    $n = IpZ $ip
    if($n -lt (IpZ $s10.StartRange) -or $n -gt (IpZ $s10.EndRange)){ "Tartetik kanpo (ez da behar): $ip"; continue }
    $excl = Get-DhcpServerv4ExclusionRange -ScopeId 192.168.10.0 -EA SilentlyContinue
    if($excl | ? { $n -ge (IpZ $_.StartRange) -and $n -le (IpZ $_.EndRange) }){ "Baztertuta jada: $ip"; continue }
    Add-DhcpServerv4ExclusionRange -ScopeId 192.168.10.0 -StartRange $ip -EndRange $ip; "Bazterketa gehituta: $ip"
  }
}
foreach($r in @(@('192.168.40.50','bc-24-11-05-9c-25','W11Bez1'),@('192.168.40.51','bc-24-11-32-58-02','W11Bez2'))){
  if(Get-DhcpServerv4Reservation -ScopeId 192.168.40.0 -EA SilentlyContinue | ? { $_.ClientId -eq $r[1] -or "$($_.IPAddress)" -eq $r[0] }){ "Erreserba badago: $($r[2])"; continue }
  Add-DhcpServerv4Reservation -ScopeId 192.168.40.0 -IPAddress $r[0] -ClientId $r[1] -Name $r[2] -Description 'Intranetako bezeroa'; "Erreserba gehituta: $($r[2]) -> $($r[0])"
}
Set-DhcpServerv4DnsSetting -DynamicUpdates Always -DeleteDnsRROnLeaseExpiry $true -UpdateDnsRRForOlderClients $true
'--- EMAITZA ---'
Get-DhcpServerv4Scope | % {
  "$($_.ScopeId) '$($_.Name)' $($_.StartRange) - $($_.EndRange)"
  '  Bazterketak: ' + ((Get-DhcpServerv4ExclusionRange -ScopeId $_.ScopeId -EA SilentlyContinue | % { "$($_.StartRange)-$($_.EndRange)" }) -join ', ')
  '  Erreserbak:  ' + ((Get-DhcpServerv4Reservation -ScopeId $_.ScopeId -EA SilentlyContinue | % { "$($_.IPAddress)=$($_.Name)" }) -join ', ')
  '  Aukerak:     ' + ((Get-DhcpServerv4OptionValue -ScopeId $_.ScopeId -EA SilentlyContinue | % { "$($_.OptionId)=$($_.Value -join '/')" }) -join ', ')
}
Get-DhcpServerv4DnsSetting | Select DynamicUpdates,DeleteDnsRROnLeaseExpiry,UpdateDnsRRForOlderClients | Format-List | Out-String
'''

GLPI = r'''
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dom = (Get-ADDomain).DNSRoot; $dn = (Get-ADDomain).DistinguishedName
$dir = "C:\Windows\SYSVOL\sysvol\$dom\scripts\glpi"
New-Item $dir -ItemType Directory -Force | Out-Null
if(-not (Test-Path "$dir\glpi-agent.msi")){
  $rel = Invoke-RestMethod -UseBasicParsing https://api.github.com/repos/glpi-project/glpi-agent/releases/latest
  $a = $rel.assets | ? { $_.name -match '^GLPI-Agent-[\d\.]+-x64\.msi$' } | Select -First 1
  Invoke-WebRequest -UseBasicParsing $a.browser_download_url -OutFile "$dir\glpi-agent.msi"
  "MSI deskargatuta: $($a.name)"
} else { 'MSI badago' }
$cmd = @"
@echo off
rem GLPI Agent: instalatu (behin) eta astero inbentarioa bidali
if not exist "C:\Program Files\GLPI-Agent\glpi-agent.bat" msiexec /i "\\$dom\SYSVOL\$dom\scripts\glpi\glpi-agent.msi" /quiet SERVER=https://glpi.core.eus/front/inventory.php EXECMODE=3 NO_SSL_CHECK=1 RUNNOW=1
schtasks /create /tn "GLPI inbentarioa" /tr "\"C:\Program Files\GLPI-Agent\glpi-agent.bat\"" /sc weekly /d MON /st 10:00 /ru SYSTEM /rl HIGHEST /f >nul
"@
Set-Content "$dir\glpi-agent.cmd" -Value $cmd -Encoding Ascii
'glpi-agent.cmd sortuta'
'''

GLPI2 = r'''
$ErrorActionPreference = 'Continue'
$dom = (Get-ADDomain).DNSRoot; $dn = (Get-ADDomain).DistinguishedName
$dir = "C:\Windows\SYSVOL\sysvol\$dom\scripts\glpi"
Import-Module GroupPolicy
$gpo = Get-GPO -Name 'GLPI Agent' -EA SilentlyContinue
if(-not $gpo){ $gpo = New-GPO -Name 'GLPI Agent' -Comment 'GLPI Agent instalatu eta astero inbentarioa (astelehenetan 10:00)'; 'GPO sortuta: GLPI Agent' } else { 'GPO badago: GLPI Agent' }
if(-not ((Get-GPInheritance -Target $dn).GpoLinks.DisplayName -contains 'GLPI Agent')){ New-GPLink -Name 'GLPI Agent' -Target $dn | Out-Null; "GPO lotuta: $dn" }
$id = $gpo.Id.ToString('B').ToUpper()
$pol = "C:\Windows\SYSVOL\sysvol\$dom\Policies\$id"
New-Item "$pol\Machine\Scripts\Startup" -ItemType Directory -Force | Out-Null
Copy-Item "$dir\glpi-agent.cmd" "$pol\Machine\Scripts\Startup\glpi-agent.cmd" -Force
Set-Content "$pol\Machine\Scripts\scripts.ini" -Encoding Unicode -Value "`r`n[Startup]`r`n0CmdLine=glpi-agent.cmd`r`n0Parameters=`r`n"
$de = [ADSI]"LDAP://CN=$id,CN=Policies,CN=System,$dn"
$ext = '[{42B5FAAE-6536-11D2-AE5A-0000F87571E3}{40B6664F-4972-11D1-A7CA-0000F87571E3}]'
if("$($de.gPCMachineExtensionNames)" -notlike '*42B5FAAE*'){ $de.Put('gPCMachineExtensionNames', "$($de.gPCMachineExtensionNames)$ext") }
$v = [int]"$($de.versionNumber)" + 1; $de.Put('versionNumber', $v); $de.SetInfo()
(Get-Content "$pol\GPT.INI") -replace '^Version=.*', "Version=$v" | Set-Content "$pol\GPT.INI" -Encoding Ascii
"GPO abioko script-a: glpi-agent.cmd (bertsioa $v)"
'--- WS_T6-n bertan exekutatu (inbentarioa orain) ---'
cmd /c "$dir\glpi-agent.cmd"
Start-Sleep 5
if(Test-Path 'C:\Program Files\GLPI-Agent\glpi-agent.bat'){ 'GLPI Agent instalatuta WS_T6-n' } else { 'ADI: ez da instalatu' }
schtasks /query /tn "GLPI inbentarioa" /fo LIST | Select-String 'TaskName|Next Run|Siguiente|Status|Estado'
Get-GPO -Name 'GLPI Agent' | Select DisplayName,GpoStatus,@{n='Ordenagailua';e={$_.Computer.DSVersion}} | Format-List | Out-String
'''

tty = open('/dev/tty')
print('WS_T6-ko administratzailea [CORE\\Administrador]: ', end='', flush=True)
erab = tty.readline().strip() or 'CORE\\Administrador'
pasa = getpass.getpass('Pasahitza: ')
s = winrm.Session('http://192.168.10.1:5985/wsman', auth=(erab, pasa), transport='ntlm')
for izena, ps in (('DNS', DNS), ('DHCP', DHCP), ('GLPI Agent: MSIa', GLPI), ('GLPI Agent: GPOa', GLPI2)):
    print('===== WS_T6: ' + izena + ' =====', flush=True)
    # run_ps-k akats bat du Python 3-rekin (CLIXML garbitzean); komandoa guk kodetzen dugu
    b64 = base64.b64encode(('$ProgressPreference = "SilentlyContinue"\n' + ps).encode('utf_16_le')).decode('ascii')
    r = s.run_cmd('powershell', ['-NoProfile', '-NonInteractive', '-EncodedCommand', b64])
    print(r.std_out.decode('utf-8', 'replace'), flush=True)
    err = r.std_err.decode('utf-8', 'replace')
    if err.startswith('#< CLIXML'):
        err = '\n'.join(html.unescape(m).replace('_x000D__x000A_', '') for m in re.findall(r'<S S="Error">(.*?)</S>', err))
    if err.strip():
        print('ERROREAK:', err[:3000], flush=True)
PY
}

APACHE_B64=$(base64 -w0 <<'EOS'
echo ">> $(hostname)"
B=/root/apache2.bak-$(date +%F-%H%M%S)
cp -a /etc/apache2 "$B"
cat > /etc/apache2/conf-available/segurtasuna.conf <<'EOF'
# SZI: Apache-ren segurtasun-ezarpenak
ServerTokens Prod
ServerSignature Off
TraceEnable Off
<IfModule mod_ssl.c>
    SSLProtocol -all +TLSv1.2 +TLSv1.3
    SSLHonorCipherOrder on
</IfModule>
<IfModule mod_headers.c>
    Header always set X-Content-Type-Options "nosniff"
    Header always set X-Frame-Options "SAMEORIGIN"
    Header always set Referrer-Policy "strict-origin-when-cross-origin"
</IfModule>
EOF
a2enmod -q headers >/dev/null 2>&1
a2enconf -q segurtasuna >/dev/null 2>&1
for f in /etc/apache2/sites-enabled/*; do
  grep -qi '<VirtualHost \*:80>' "$f" || continue
  grep -qiE '^\s*(Redirect|RewriteRule)' "$f" && continue
  sn=$(grep -iE '^\s*ServerName' "$f" | head -1 | awk '{print $2}')
  [ -n "$sn" ] || continue
  sed -i "/<VirtualHost \*:80>/a\    Redirect permanent / https://$sn/" "$f"
  echo "Birbideraketa gehituta: $f -> https://$sn/"
done
if apache2ctl configtest 2>&1 | grep -q 'Syntax OK'; then
  systemctl reload apache2 && echo "Konfigurazioa zuzena, Apache birkargatuta (babeskopia: $B)"
else
  echo "ERROREA konfigurazioan, aldaketak desegiten:"; apache2ctl configtest
  rm -rf /etc/apache2 && cp -a "$B" /etc/apache2 && systemctl reload apache2
fi
sleep 1
echo "--- http";  curl -sI  http://localhost  | grep -iE '^(HTTP|Server|Location)'
echo "--- https"; curl -skI https://localhost | grep -iE '^(HTTP|Server|X-Frame|X-Content|Referrer)'
echo "--- TLS 1.1 (ukatu behar da)"; openssl s_client -connect localhost:443 -tls1_1 </dev/null 2>&1 | grep -iE 'alert|no protocols|wrong version|Protocol  *:' | head -2
echo "--- TLS 1.2"; openssl s_client -connect localhost:443 -tls1_2 </dev/null 2>&1 | grep -E 'Protocol  *:' | head -1
EOS
)

web() {
  for h in "GLPI 192.168.10.3" "Intraneta 192.168.10.7" "WordPress 192.168.20.10"; do
    set -- $h; izena=$1; ip=$2
    echo "===== $izena ($ip) ====="
    timeout 3 bash -c "</dev/tcp/$ip/22" 2>/dev/null || { echo "SSH (22) ez dago eskuragarri $ip-n"; continue; }
    read -r -p "$izena-ko erabiltzailea [administrador]: " u </dev/tty; u=${u:-administrador}
    ssh -t -o StrictHostKeyChecking=accept-new "$u@$ip" "echo $APACHE_B64 | base64 -d > /tmp/szi-apache.sh && sudo bash /tmp/szi-apache.sh; rm -f /tmp/szi-apache.sh" </dev/tty
  done
}

INTRA_B64=$(base64 -w0 <<'EOS'
echo ">> $(hostname)"
echo "--- vhost-ak (apache2ctl -S)"; apache2ctl -S 2>&1 | grep -E "namevhost|port [0-9]+ " | sed "s/^ *//"
FB=$(grep -rhiE '^\s*ServerName' /etc/apache2/sites-enabled/ | awk '{print $2}' | grep -i intranet | head -1); FB=${FB:-intranet.core.eus}
B=/root/apache2.bak-intra-$(date +%F-%H%M%S); cp -a /etc/apache2 "$B"
for f in $(readlink -f /etc/apache2/sites-enabled/*); do
  grep -qiE '<virtualhost[^>]*:80>' "$f" || continue
  echo "--- $f (aurretik, 80 portua)"; awk 'tolower($0) ~ /<virtualhost[^>]*:80>/ {p=1} p {print} tolower($0) ~ /<\/virtualhost>/ {p=0}' "$f" | grep -vE '^\s*(#|$)'
  awk -v fb="$FB" '
    { l=tolower($0) }
    !in80 && l ~ /<virtualhost[^>]*:80>/ { in80=1; n=0; red=0; sn=""; open=$0; next }
    in80 {
      buf[++n]=$0
      if (l ~ /^[ \t]*(redirect|rewriterule)[^#]*https:/) red=1
      if (l ~ /^[ \t]*servername[ \t]/) sn=$2
      if (l ~ /<\/virtualhost>/) {
        print open
        if (!red) { if (sn=="") sn=fb
          print "    # SZI: HTTP -> HTTPS"
          print "    RewriteEngine On"
          print "    RewriteRule ^ https://" sn "%{REQUEST_URI} [R=301,L]"
          print "aldatua" > "/tmp/szi-aldatua" }
        for (i=1;i<=n;i++) print buf[i]
        in80=0 }
      next }
    { print }' "$f" > "$f.szi" && mv "$f.szi" "$f"
done
if [ -f /tmp/szi-aldatua ]; then rm -f /tmp/szi-aldatua; a2enmod -q rewrite >/dev/null 2>&1; echo ">> Birbideraketa gehituta ($FB)"; else echo ">> Ez da aldaketarik egin"; fi
if apache2ctl configtest 2>&1 | grep -q 'Syntax OK'; then
  systemctl reload apache2 && echo "Konfigurazioa zuzena, Apache birkargatuta (babeskopia: $B)"
else
  echo "ERROREA konfigurazioan, aldaketak desegiten:"; apache2ctl configtest
  rm -rf /etc/apache2 && cp -a "$B" /etc/apache2 && systemctl reload apache2
fi
sleep 1
echo "--- http://localhost";   curl -sI http://localhost | grep -iE '^(HTTP|Location)'
echo "--- http://$FB";         curl -sI -H "Host: $FB" http://localhost | grep -iE '^(HTTP|Location)'
echo "--- https://$FB";        curl -skI -H "Host: $FB" https://localhost | grep -iE '^(HTTP|Server)'
echo "--- TLS 1.1 (zerbitzariak ukatu behar du)"; openssl s_client -connect localhost:443 -tls1_1 -cipher 'DEFAULT@SECLEVEL=0' </dev/null 2>&1 | grep -iE 'alert|Protocol  *:|Cipher is' | head -3
EOS
)

intra() {
  echo "===== Intraneta (192.168.10.7) ====="
  read -r -p "Intraneta-ko erabiltzailea [administrador]: " u </dev/tty; u=${u:-administrador}
  ssh -t -o StrictHostKeyChecking=accept-new "$u@192.168.10.7" "echo $INTRA_B64 | base64 -d > /tmp/szi-intra.sh && sudo bash /tmp/szi-intra.sh; rm -f /tmp/szi-intra.sh" </dev/tty
}

case "$MODUA" in
  ws)    hasi_sarea; ws ;;
  web)   hasi_sarea; web ;;
  intra) hasi_sarea; intra ;;
  *)   echo "Erabilera: ... | bash -s ws (DNS eta DHCP) | web (Apache) | intra (intranetaren birbideraketa)" ;;
esac
}
main "$@"
