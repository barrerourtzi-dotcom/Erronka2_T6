# 2. Erronka: SEA dokumentazioa

T6 taldea. Core enpresa (core.lan) eta 2. enpresa, Sirena (sirena.lan).

## 1. Egoera

Erronka honetan bigarren enpresa bat gehitu dugu, Sirena. Bere azpiegitura IsardVDI hodeian dago, bere pfSense suebakiaren atzean, eta 192.168.30.0/24 sarea du. Bi enpresak Interneten zehar lotzen dira, bi pfSenseen arteko IPsec VPN baten bidez (xehetasunak SZI dokumentazioan).

| Enpresa | Domeinua | Domeinu-kontrolatzailea | IPa | Non |
|---|---|---|---|---|
| Core | core.lan | WS_T6 (Windows Server 2019) | 192.168.10.1 | Proxmox (VM 107) |
| Sirena | sirena.lan | WS-Sirena (Windows Server 2019) | 192.168.30.1 | IsardVDI |

Sistema eragileen aldetik, helburua bi domeinuak lotzea da: batetik besteko erabiltzaileek baliabideak erabil ditzaten, fitxategiak leku bakarretik ikus daitezen (DFS) eta mantentze-lanak automatizatuta egon daitezen.

## 2. Sirena domeinua

sirena.lan baso berri bat da, domeinu bakarrekoa, WS-Sirena zerbitzarian. Domeinuan ekipo bat eta bi erabiltzaile sortu ditugu, konfiantza eta DFS probatzeko.

Hasieran WS-Sirena Core-ren zerbitzari baten kopia zen. Konfiantza sortzean errorea ematen zuen, eta bi domeinuek SID bera zutela ikusi genuen (S-1-5-21-3821638087-…), makina sysprep egin gabe klonatu zelako. SID bera duten bi domeinuren artean ezin da konfiantzarik sortu, Windowsek domeinu bera direla uste duelako. Horregatik zerbitzaria hutsetik instalatu eta domeinua berriro sortu dugu.

## 3. Izen-ebazpena domeinuen artean

Domeinu bakoitzak bere DNSa du, eta ez daki bestearen izenak ebazten. Horretarako baldintzapeko birbidaltzaileak sortu ditugu:

| Zerbitzaria | Zona | Birbidaltzen dio |
|---|---|---|
| WS_T6 | sirena.lan | 192.168.30.1 (WS-Sirena) |
| WS-Sirena | core.lan | 192.168.10.1 (WS_T6) |

Birbidaltzaile orokor bat jarri beharrean baldintzapekoak erabili ditugu, beste domeinuko galderak bakarrik bidaltzeko, eta Interneteko galderek lehengo bidea jarraitzeko. WS_T6 zerbitzarian birbidaltzailea Active Directoryn gordeta dago, domeinuko DNS zerbitzari guztiek ikus dezaten.

Birbidaltzailea sortu ondoren DNS zerbitzua berrabiarazi behar izan dugu; bestela WS_T6 zerbitzariak ez zuen sirena.lan ebazten.

![WS_T6: sirena.lan baldintzapeko birbidaltzailea](Irudiak/sea2-02-dns-birbidaltzailea.png)

## 4. Konfiantza-harremana

core.lan eta sirena.lan basoen artean baso-konfiantza bat sortu dugu, bi norabidekoa eta iragankorra.

- **Bi norabidekoa**, bi enpresetako erabiltzaileek bestearen baliabideak erabili behar dituztelako (adibidez, DFSko karpetak).
- **Baso-konfiantza**, eta ez kanpo-konfiantza, Kerberos erabiltzen duelako eta baso osoari eragiten diolako. Etorkizunean enpresa batek azpidomeinuak sortzen baditu, haiek ere konfiantzan sartzen dira.

Konfiantzak bi enpresen arteko IPsec VPNa behar du: domeinu-kontrolatzaileak elkarrekin hitz egin behar dute (DNS, Kerberos, LDAP eta RPC).

![core.lan domeinuaren konfiantzak: sirena.lan, irteerakoa eta sarrerakoa](Irudiak/sea2-03-konfiantza-harremana.png)

## 5. DFS

### 5.1 Izen-espazioa

`\\core.lan\Datuak` izen-espazioa sortu dugu, domeinuan oinarritua (Windows Server 2008 modua). Erabiltzaileek bide bakarra dute, eta ez dute jakin behar karpeta bakoitza zein zerbitzaritan dagoen.

| DFS karpeta | Helburua | Zerbitzaria |
|---|---|---|
| core | `\\WS_T6.core.lan\Core` | WS_T6 |
| langileak | `\\WS_T6.core.lan\LANGILEAK` | WS_T6 |
| Sirena | `\\ws-sirena.sirena.lan\Sirena` | WS-Sirena (2. enpresa) |

`langileak` karpeta lehen erronkako karpeta partekatua da, sailen karpetekin eta karpeta pertsonalekin. Bere NTFS baimenak sailen taldeen araberakoak dira, eta ez ditugu aldatu: DFSak bidea bakarrik aldatzen du, ez baimenak.

![\\core.lan\Datuak izen-espazioa](Irudiak/sea2-04-dfs-namespace.png)

![Sirena karpeta: helburua WS-Sirena zerbitzarian](Irudiak/sea2-05-dfs-sirena.png)

### 5.2 Zergatik ez dugun erreplikaziorik

DFS-R erreplikazioak zerbitzari guztiak baso berean egotea eskatzen du, eta WS-Sirena beste baso batean dago. Horregatik izen-espazioa bakarrik erabili dugu: Sirena karpeta WS-Sirena zerbitzarian dago, eta konfiantzari esker Core-ko erabiltzaileek bertara sar daitezke (eta alderantziz), baimenak badituzte.

### 5.3 Sarbide automatikoa GPO bidez

Lehen erronkako unitateen GPOak DFS bidera aldatu ditugu, erabiltzaileek zerbitzariaren izena jakin behar ez izateko. Fitxategiak beste zerbitzari batera eramaten badira, DFS-ko helburua aldatzea nahikoa da, eta GPOak ez dira ukitu behar.

| GPOa | Unitatea | Bidea |
|---|---|---|
| Mapeatu | P: (saileko karpeta, 4 sarrera, taldeka iragazita) | `\\core.lan\Datuak\langileak\Departamentuak\<saila>` |
| MapeatuPertsonala | U: (karpeta pertsonala) | `\\core.lan\Datuak\langileak\Pertsonalak\%username%` |

![Mapeatu GPOa: P: unitatea DFS bidearekin](Irudiak/sea2-21-gpo-mapeatu-dfs.png)

![MapeatuPertsonala GPOa: U: unitatea DFS bidearekin](Irudiak/sea2-22-gpo-mapeatupertsonala-dfs.png)

### 5.4 Domeinu arteko baimenak

WS-Sirena zerbitzarian `Sirena` karpetari bi baimen mota eman dizkiogu:

| Maila | Nori | Baimena |
|---|---|---|
| Baliabide partekatua (SMB) | Todos | Cambiar |
| Karpeta (NTFS) | SIRENA\Usuarios del dominio | Modificar |
| Karpeta (NTFS) | CORE\Usuarios del dominio | Modificar |

NTFS baimenetan core.lan domeinuko taldea gehitu ahal izan dugu konfiantzari esker. Baliabide partekatuaren baimena zabala da (Todos), eta NTFS baimenek erabakitzen dute nork idatz dezakeen. Hasieran baliabide partekatuak "Todos: Leer" zuen, eta horregatik Core-ko erabiltzaileek karpeta ikusten zuten baina ezin zuten idatzi, nahiz eta NTFSan Modificar izan: bi baimenetatik murriztaileena aplikatzen da.

![Sirena baliabide partekatuaren baimenak](Irudiak/sea2-18-sirena-share-baimenak.png)

Intranetako ekipoek (192.168.40.0/24) 2. enpresaren sarera iristeko, pfSense-n OPT2 interfazean arau bat gehitu dugu: `OPT2 subnets → 192.168.30.0/24`. IPsec tunelak bi sareak zituen jada, baina suebakiak trafikoa blokeatzen zuen tunelera iritsi aurretik.

### 5.5 Probak

| Proba | Emaitza |
|---|---|
| VPN bidez `\\core.lan\Datuak` irekitzea (CORE\obravo) | Ondo: X: unitatea konektatu da |
| Core domeinuko erabiltzaile batek W11Bez1 ekipotik `\\core.lan\Datuak\Sirena` karpetan (WS-Sirena zerbitzarian) fitxategi bat sortzea | Ondo: `core proba` fitxategia sortu da |
| Core domeinuko ekipo batean (W11Bez1) Sirena domeinuko erabiltzaile batekin saioa hastea | Ondo: `sirena\ogisasola` (ogisasola@sirena.lan) |
| Sirena domeinuko erabiltzaile batek `\\core.lan\Datuak` DFS-ko karpeta batean edukia sortzea | Ondo: `sirena proba` sortu da |

![W11Bez1: core.lan erabiltzaile batek Sirena karpetan sortutako fitxategia](Irudiak/sea2-17-dfs-sirena-fitxategia.png)

Core domeinuko W11Bez1 ekipoan sirena.lan domeinuko erabiltzaile batekin hasi dugu saioa. Baso-konfiantzari esker, ekipoak WS-Sirena domeinu-kontrolatzaileari galdetzen dio pasahitza, eta erabiltzaileak ez du kontu berririk behar core.lan domeinuan.

![W11Bez1: whoami, hostname eta UPNa sirena.lan erabiltzailearekin](Irudiak/sea2-19-sirena-erabiltzailea-w11bez1.png)

Saio horretatik, `\\core.lan\Datuak\Sirena` karpetan `sirena proba` sortu dugu. Core-ko erabiltzaileak sortutako `core proba` fitxategia ere ikusten da: bi domeinuetako erabiltzaileek DFS bide bera erabiltzen dute.

![sirena.lan erabiltzaileak DFS karpetan sortutako edukia](Irudiak/sea2-20-sirena-erabiltzailea-dfs.png)

## 6. Antibirusa: Microsoft Defender GPO bidez

`defender antibirusa` GPOa sortu dugu, core.lan domeinuari estekatuta, domeinuko ekipo guztiek analisi bera izan dezaten eta erabiltzaileen esku ez geratzeko. Ekipoaren konfigurazioan dago (Administrazio-txantiloiak › Windows osagaiak › Microsoft Defender Antivirus › Analisia), antibirusa ekipoari dagokiolako, ez erabiltzaileari.

| Araua | Balioa |
|---|---|
| Programatutako analisiaren eguna | Astelehena |
| Programatutako analisiaren ordua | 120 (02:00) |
| Analisi mota | Azkarra |
| Eguneroko analisi azkarraren ordua | 720 (12:00) |

Asteko analisia gauez egiten da, langileei ez eragozteko. Eguneroko analisi azkarra eguerdian da, ekipoak piztuta egoten diren orduan.

Hasieran egun gisa "Egunero" aukeratu genuen, baina gordetzean araua desgaituta geratzen zen; horregatik astelehena jarri dugu, eta eguneroko analisia beste arauarekin egiten da.

![defender antibirusa GPOaren konfigurazioa](Irudiak/sea2-06-gpo-defender.png)

### 6.1 Ziurtagiriak GPO bidez

GLPI-k HTTPS erabiltzen du, auto-sinatutako ziurtagiri batekin. Nabigatzaileak abisua ez emateko, `ziurtagiriak` GPOa sortu dugu, core.lan domeinuari estekatuta. Ekipoaren konfigurazioan dago (Segurtasun-ezarpenak › Gako publikoko gidalerroak › Erro-ziurtagiri entitate fidagarriak), eta domeinuko ekipo guztiek ziurtagiria fidagarritzat hartzen dute.

| Ziurtagiria | Iraungitze-data |
|---|---|
| glpi.core.eus | 2029/03/15 |

GPO bakarra erabiltzen dugu ziurtagiri guztietarako: zerbitzu berri batek ziurtagiria behar duenean, GPO honetara gehitzea nahikoa da. Domeinutik kanpoko ekipoetan (adibidez, VPN bidez konektatzen den ordenagailu pertsonal batean) ziurtagiria eskuz instalatu behar da.

![ziurtagiriak GPOa: glpi.core.eus ziurtagiria erro fidagarrien artean](Irudiak/sea2-14-gpo-ziurtagiriak.png)

## 7. Babeskopia: Windows programatutako ataza

Biltegiratze partekatuaren (LANGILEAK) babeskopia egiteko "LANGILEAK babeskopia" ataza programatu dugu WS_T6 zerbitzarian:

| Ezaugarria | Balioa |
|---|---|
| Kontua | SYSTEM, pribilegio handienekin |
| Noiz | Egunero, 21:00etan |
| Ekintza | `robocopy C:\LANGILEAK C:\Babeskopiak\LANGILEAK /MIR /R:1 /W:1 /NP /LOG+:C:\Logs\babeskopia.log` |

SYSTEM kontuarekin exekutatzen da, inork saioa hasi gabe ere exekutatzeko eta pasahitzik gorde behar ez izateko. robocopy `/MIR` aukerak jatorriaren kopia berdina mantentzen du, eta logak egun bakoitzean zer kopiatu den erakusten du.

Ataza eskuz exekutatu dugu probatzeko: emaitza 1 izan da (robocopy-n, fitxategiak ondo kopiatu direla esan nahi du), eta logean 15 direktorio eta 2 fitxategi kopiatu direla ikusten da, errorerik gabe. Hurrengo exekuzioa 21:00etan da.

![LANGILEAK babeskopia ataza: sortzea, exekuzioa eta loga](Irudiak/sea2-08-babeskopia-ataza.png)

Babeskopia zerbitzariaren disko berean dago; horrek ezabatze akatsetatik babesten du, baina ez zerbitzariaren matxuratik. Hobekuntza gisa, helburua NASa (192.168.71.188, RAID 5) izan daiteke, NASean baimenak dituen kontu batekin exekutatuta.

## 8. Linux programazioak: cron

US-SFTP zerbitzarian (Ubuntu 24.04, DMZ, 192.168.20.9) bi ataza programatu ditugu cron bidez, root kontuarekin:

| Script-a | Zer egiten du | Noiz | Loga |
|---|---|---|---|
| `/usr/local/bin/antirootkit.sh` | rkhunter analisia, abisuak bakarrik | Egunero, 03:00 | `/var/log/antirootkit.log` |
| `/usr/local/bin/eguneratu.sh` | `apt update` eta `apt upgrade -y` | Igandero, 04:00 | `/var/log/eguneratu.log` |

```
# Antirootkit analisia egunero 03:00etan
0 3 * * * /usr/local/bin/antirootkit.sh
# Sistema eguneratu igandero 04:00etan
0 4 * * 0 /usr/local/bin/eguneratu.sh
```

Bi script-ek hasiera eta amaiera idazten dituzte logean, datarekin, noiz exekutatu diren eta nola amaitu diren jakiteko. rkhunter instalatu ondoren sistemaren hasierako argazkia gorde dugu (`rkhunter --propupd`), hurrengo analisiek alarma faltsurik ez emateko. Gauez exekutatzen dira, zerbitzariak gutxien erabiltzen direnean.

### 8.1 Probak

Cron-ek script-ak exekutatzen dituela egiaztatzeko, denbora batez bi atazak 2 minuturo exekutatzeko programatu ditugu (`*/2 * * * *`), eta gero benetako orduak jarri ditugu berriro.

![crontab -l proba moduan (2 minuturo)](Irudiak/sea2-09-crontab-proba.jpg)

Sistemaren logean ikusten da CRON-ek bi script-ak abiarazi dituela 12:54an eta 12:56an, guk eskuz exekutatu gabe:

![grep CRON /var/log/syslog](Irudiak/sea2-10-cron-syslog.png)

Antirootkit-aren logak analisi bakoitzaren hasiera eta amaiera erakusten ditu (kodea 0), eta aurkitutako abisuak. Abisu batek dio `/usr/sbin/rsyslogd` fitxategia aldatu dela: sistemaren eguneraketa batek ordezkatu zuen, eta rkhunter-ek gordetako argazkia zaharragoa zen. Eguneraketa baten ondoren `rkhunter --propupd` berriro exekutatu behar da, alarma faltsuak ez emateko.

![/var/log/antirootkit.log](Irudiak/sea2-11-antirootkit-log.png)

Eguneraketaren logak paketeen zerrenda eguneratu dela eta instalatzeko eguneraketarik ez zegoela erakusten du (0 eguneratuta), errorerik gabe (kodea 0).

![/var/log/eguneratu.log](Irudiak/sea2-12-eguneratu-log.png)

Probak egin ondoren, benetako orduak jarri ditugu berriro:

![crontab -l benetako orduekin](Irudiak/sea2-13-crontab-final.jpg)

## 9. Active Directory PowerShell bidez

Active Directory grafikoki ez ezik, PowerShell-eko `ActiveDirectory` moduluarekin ere administratzen dugu. Script batek ataza berak beti modu berean egiten ditu, akatsik gabe, eta objektu asko batera sortu edo kontsultatu daitezke. Horretarako [`AD-kudeaketa.ps1`](scripts/AD-kudeaketa.ps1) script-a idatzi dugu, eta WS_T6 zerbitzarian exekutatu dugu PowerShell ISE-rekin, administratzaile gisa. Proba objektuak `Core › Proba` OUan sortzen dira, enpresako benetako objektuak ez ukitzeko.

### 9.1 Kudeaketa-komandoak

| Objektua | Komandoa | Zertarako |
|---|---|---|
| OUa | `New-ADOrganizationalUnit -Name 'Proba' -Path $OuGurasoa` | `Proba` OUa sortu |
| Taldea | `New-ADGroup -Name 'ProbaTaldea' -GroupScope Global -GroupCategory Security` | Segurtasun-talde globala sortu |
| Erabiltzailea | `New-ADUser -SamAccountName aproba -UserPrincipalName aproba@core.lan -Enabled $false` | Erabiltzailea sortu |
| Taldekidetza | `Add-ADGroupMember -Identity ProbaTaldea -Members aproba` | Erabiltzailea taldean sartu |
| Aldaketa | `Set-ADUser -Identity aproba -Description '...' -Department 'IT'` | Erabiltzaile baten atributuak aldatu |
| Ezabaketa | `Remove-ADOrganizationalUnit -Identity $OuProba -Recursive` | Probak amaitzean dena ezabatu |

Proba kontuak desgaituta eta pasahitzik gabe sortzen dira: script-ean ez dago pasahitzik idatzita, eta administratzaileak pasahitza jarri eta gaitu behar ditu erabili aurretik.

### 9.2 Lengoaiaren egiturak eta akatsen arazketa

- **Aldagaiak eta hash-taulen array-a** (`$Erabiltzaileak`): erabiltzaileen datuak kodetik bereizita daude. Erabiltzaile berri bat gehitzeko, lerro bat gehitzea nahikoa da.
- **`foreach` begizta**: erabiltzaile bakoitzarentzat komando berak exekutatzen ditu.
- **`if / else`**: objektua sortu aurretik badagoen begiratzen du. Horrela script-a hainbat aldiz exekuta daiteke errorerik gabe (idempotentea da).
- **`try / catch`**: erabiltzaile batekin errore bat badago, mezua gorriz erakusten du eta hurrengo erabiltzailearekin jarraitzen du.
- **`Set-StrictMode -Version Latest`**: definitu gabeko aldagaiak eta akats sintaktikoak exekuzioan detektatzen ditu.
- **`$ErrorActionPreference = 'Stop'`**: errore guztiak `catch`-era bidaltzen ditu, isilik ez geratzeko.
- **PowerShell ISE**: koloreztatze sintaktikoak eta akatsen azpimarrak akats sintaktikoak exekutatu aurretik erakusten dituzte, eta *breakpoint*-ak (F9) jar daitezke script-a pausoz pauso exekutatzeko.

![AD-kudeaketa.ps1 script-a PowerShell ISE-n](Irudiak/sea2-23-ps-scripta.png)

### 9.3 Exekuzioa

OUa, taldea eta bi erabiltzaileak sortu dira (berdez), eta `aproba` erabiltzaileari saila eta deskribapena jarri zaizkio:

![Objektuen sorrera eta lehen kontsultak](Irudiak/sea2-24-ps-sortzea.png)

### 9.4 Kontsultak: iragazkiak eta pipe-ak

Objektu mota bakoitzeko kontsulta bat egin dugu, `-Filter` iragazkiekin eta emaitza pipe (`|`) bidez beste komando batzuei pasatuz (`Select-Object`, `Sort-Object`, `ForEach-Object`, `Group-Object`, `Format-Table`):

| Objektua | Komandoa | Emaitza |
|---|---|---|
| Erabiltzaileak | `Get-ADUser -Filter * -SearchBase $OuProba -Properties Department \| Select-Object ...` | Proba OUko erabiltzaileak eta haien saila |
| Erabiltzaileak | `Get-ADUser -Filter 'Enabled -eq $false'` | Domeinuko kontu desgaituak |
| Taldeak | `Get-ADGroup -Filter "GroupCategory -eq 'Security' -and GroupScope -eq 'Global'" \| Sort-Object Name` | Segurtasun-talde globalak, ordenatuta |
| Taldekideak | `Get-ADGroup ... \| ForEach-Object { ... (Get-ADGroupMember $_).Count }` | Talde bakoitzeko kide kopurua |
| Ekipoak | `Get-ADComputer -Filter "OperatingSystem -like '*Windows 11*'"` | Windows 11 bezeroak eta azken saio-hasiera |
| OUak | `Get-ADOrganizationalUnit -Filter * \| Sort-Object DistinguishedName` | OUen zuhaitza |
| Denak | `Get-ADObject -Filter "ObjectClass -eq 'user' -or ..." \| Group-Object ObjectClass` | Objektu kopurua motaren arabera |

![Kontsultak: erabiltzaileak, taldeak eta ekipoak](Irudiak/sea2-25-ps-kontsultak.png)

![Kontsultak: OUak eta objektuen laburpena](Irudiak/sea2-26-ps-ou-laburpena.jpg)

## 10. Urruneko administrazioa

### 10.1 Zergatik

Zerbitzariak Proxmox-en daude, eta haien kontsola (noVNC) nabigatzailetik bakarrik erabil daiteke, teklatu-arazoekin eta erabiltzaile bakarrarekin. Urruneko administrazioari esker administratzaileek beren ekipotik edo etxetik (VPN bidez) kudea ditzakete zerbitzariak, zerbitzari-gelara joan gabe eta Proxmox-en sartu gabe. Horregatik bi tresna erabiltzen ditugu, sistema eragile bakoitzarentzat egokiena:

| Tresna | Sistema | Mota | Zergatik |
|---|---|---|---|
| Urruneko mahaigaina (RDP, TCP 3389) | Windows Server (WS_T6) | Sistemak berak dakarrena | Windows-en tresna grafikoak (AD, DNS, GPO, DFS) mahaigain osoarekin erabiltzeko |
| OpenSSH (TCP 22) | Ubuntu zerbitzariak (GLPI, SFTP, WordPress…) | Instalatutakoa (`openssh-server`) | Linux zerbitzariak komando-lerrotik kudeatzeko; trafikoa zifratuta doa eta gakoekin ere erabil daiteke |

### 10.2 RDP WS_T6 zerbitzarian

Sistemaren propietateetan (*Acceso remoto*) urruneko konexioak gaitu ditugu, **sare-mailako autentifikazioarekin (NLA)**: erabiltzaileak saioa hasi behar du konexioa ireki aurretik, eta horrek erasoak zailtzen ditu. Ez dugu erabiltzailerik gehitu: domeinu-kontrolatzaile batean administratzaileak bakarrik sar daitezke.

![RDP gaituta NLArekin](Irudiak/sea2-28-rdp-gaitu.png)

Zerbitzua 3389 portuan entzuten dago:

![3389 portua entzuten](Irudiak/sea2-29-rdp-3389.png)

Etxetik administratzeko, pfSense-n OpenVPN interfazean arau bat gehitu dugu: `10.20.0.0/24 → 192.168.10.1 TCP 3389`. Hasieran konexioak huts egiten zuen (0x204 errorea), eta suebakiaren logean ikusi genuen *Default deny* arauak blokeatzen zuela. Araua WS_T6 zerbitzarira eta 3389 portura bakarrik mugatu dugu, ez sare osora.

### 10.3 SSH Linux zerbitzarietan

Ubuntu zerbitzariek `openssh-server` dute instalatuta. SFTP zerbitzarian, adibidez, `ufw` suebakiak 22 portua Infraestruktura, Intraneta eta VPN sareetatik bakarrik onartzen du. pfSense-n VPN-etik SSH baimentzen duen araua dago (`VPN - SFTP`, `VPN - DMZ SSH administrazioa`).

### 10.4 Sistema mota desberdinen arteko probak

| Nondik | Nora | Tresna | Emaitza |
|---|---|---|---|
| Windows 11 (etxetik, VPN 10.20.0.37) | WS_T6, Windows Server 2019 | RDP (`mstsc`) | Ondo: zerbitzariaren mahaigaina |
| Windows 11 (etxetik, VPN 10.20.0.37) | GLPI, Ubuntu 24.04 | SSH (Windows-eko OpenSSH bezeroa) | Ondo: `hostname` = glpi, `who`-k 10.20.0.37 erakusten du |

![RDP: WS_T6 zerbitzariaren mahaigaina urrunetik](Irudiak/sea2-27-rdp-ws_t6.png)

![SSH: Windows-etik Ubuntu zerbitzarira](Irudiak/sea2-30-ssh-windows-linux.png)
