# 2. Erronka: SZI dokumentazioa

T6 taldea. Core enpresa (core.lan / core.eus).

## 1. Zerbitzuen laburpena

| Zerbitzua | Zerbitzaria | IPa | Sarea | Izena |
|---|---|---|---|---|
| DNS eta DHCP | WS_T6 (Windows Server 2019) | 192.168.10.1 | Infraestruktura | ws_t6.core.lan |
| Web: GLPI | GLPI (Ubuntu) | 192.168.10.3 | Infraestruktura | glpi.core.eus |
| Web: intraneta | Intranet-host (Ubuntu) | 192.168.10.7 | Infraestruktura | intranet.core.eus |
| Web: WordPress | US-Wordpress (Ubuntu) | 192.168.20.10 | DMZ | www.core.eus |
| Bideokonferentzia: Jitsi Meet | US-Jitsi (Ubuntu) | 192.168.10.2 | Infraestruktura | jitsi.core.eus |
| Fitxategi-transferentzia: SFTP | US-SFTP (Ubuntu 24.04) | 192.168.20.9 | DMZ | sftp.core.eus |
| Biltegiratzea: NAS | OpenMediaVault (fisikoa) | 192.168.10.8 | Infraestruktura (LAN) | nas.core.lan, nas.core.eus |

Barneko zerbitzariak Infraestruktura sarean daude (192.168.10.0/24), eta kanpotik erabil daitezkeen WordPress eta SFTP DMZn (192.168.20.0/24), barneko saretik bereizita. Langileen ekipoak Intranetan daude (192.168.40.0/24), eta etxetik VPN bidez sartzen dira (10.20.0.0/24). Sare arteko trafikoa pfSense suebakiak kontrolatzen du.

## 2. DNS

### 2.1 Zonak

DNS zerbitzaria WS_T6 da, eta zona guztiak Active Directoryn integratuta daude: domeinu-kontrolatzaile berri bat gehitzen bada, zonak automatikoki erreplikatzen dira eta ez da bigarren mailako zonarik sortu behar.

| Zona | Mota | Zertarako |
|---|---|---|
| `core.lan` | Zuzena | Domeinu barnekoa: domeinu-kontrolatzailea, ekipoak eta AD zerbitzuak (SRV erregistroak). Ekipoek beren erregistroak automatikoki eguneratzen dituzte |
| `_msdcs.core.lan` | Zuzena | Active Directoryk sortzen duen zona, domeinu-kontrolatzaileak aurkitzeko |
| `core.eus` | Zuzena | Erabiltzaileek erabiltzen dituzten zerbitzuen izenak (web, SFTP, bideokonferentzia, NAS) |
| `10.168.192.in-addr.arpa` | Alderantzizkoa | Infraestruktura sareko IPetatik izena lortzeko |
| `20.168.192.in-addr.arpa` | Alderantzizkoa | DMZko IPetatik izena lortzeko |
| `40.168.192.in-addr.arpa` | Alderantzizkoa | Intranetako bezeroen IPetatik izena lortzeko (DHCPak betetzen du automatikoki) |

`core.lan` barneko izena da eta ez da Interneten ateratzen. `core.eus` enpresaren izen publikoa da: barnean DNS zerbitzari honek ebazten du, barneko IPekin, eta horrela langileek izen bera erabiltzen dute bulegoan zein etxetik (VPNak WS_T6 erabiltzen du DNS gisa). Interneterako DNS publikoan DMZko zerbitzuak bakarrik argitaratu beharko lirateke (`www.core.eus` eta `sftp.core.eus`), kanpotik sar daitezkeen bakarrak direlako.

![Zona zuzenak](Irudiak/szi2-02-dns-zona-zuzenak.png)

![Alderantzizko zonak](Irudiak/szi2-04-dns-alderantzizko-zonak.png)

### 2.2 Erregistroak

`core.eus` zonako erregistroak:

| Izena | Mota | IPa | Zerbitzua |
|---|---|---|---|
| (zona) | SOA, NS | ws_t6.core.lan | Zonaren agintaritza |
| glpi.core.eus | A | 192.168.10.3 | GLPI |
| intranet.core.eus | A | 192.168.10.7 | Intraneta |
| jitsi.core.eus | A | 192.168.10.2 | Jitsi Meet |
| www.core.eus | A | 192.168.20.10 | WordPress |
| nas.core.eus | A | 192.168.10.8 | NAS (OpenMediaVault) |
| sftp.core.eus | A | 192.168.20.9 | SFTP |

![core.eus zonaren erregistroak](Irudiak/szi2-03-dns-core-eus.png)

Alderantzizko zonetan zerbitzari bakoitzaren PTR erregistroa dago, izen osoarekin (`ws_t6.core.lan.`, `jitsi.core.eus.`, `glpi.core.eus.`, `intranet.core.eus.`, `nas.core.lan.`, `www.core.eus.`, `sftp.core.eus.`). `core.lan` zonan `nas.core.lan` erregistroa ere badago (192.168.10.8), NASa domeinuko izenarekin ere aurkitzeko. PTR erregistroek IP batetik izena lortzeko balio dute: adibidez, logetan IPen ordez izenak ikusteko, eta posta-zerbitzari batzuek ere egiaztatzen dute.

![10.168.192.in-addr.arpa zonako PTR erregistroak](Irudiak/szi2-05-dns-ptr-10.png)

![20.168.192.in-addr.arpa zonako PTR erregistroak](Irudiak/szi2-06-dns-ptr-20.png)

### 2.3 Optimizazioa eta segurtasuna

| Ezarpena | Zertarako |
|---|---|
| Zona guztiak AD-n integratuta | Erreplikazio automatikoa beste domeinu-kontrolatzaileekin, eta zona-transferentziarik gabe |
| Eguneraketa dinamiko **seguruak bakarrik** (`Secure`) | Domeinuko ekipoek bakarrik erregistra ditzakete beren izenak (Kerberos bidez autentifikatuta); kanpoko ekipo batek ezin du erregistro bat ordezkatu |
| *Scavenging* (7 egunero) | Erregistro dinamiko zaharrak automatikoki ezabatzen dira (adibidez sarera gehiago konektatzen ez den ekipo batena); erregistro finkoak (zerbitzariak) ez dira ukitzen |
| `40.168.192.in-addr.arpa` zona | Intranetako bezeroek ere PTR erregistroa dute, DHCPak sortua |

Aldaketak [`szi-aplikatu.sh`](scripts/szi-aplikatu.sh) script-arekin aplikatu ditugu (`ws` modua), WinRM bidez WS_T6-ra konektatuta. Probak WS_T6 DNS zerbitzariari zuzenean eginda:

![DNS probak: PTR erregistroak, nas.core.lan/nas.core.eus eta 40.x zona](Irudiak/szi2-19-dns-probak.png)

### 2.4 Baldintzapeko birbidaltzailea

2. enpresaren domeinuko izenak ebazteko, `sirena.lan` zonarako baldintzapeko birbidaltzaile bat dugu, WS-Sirena zerbitzarira (192.168.30.1) zuzendua, IPsec VPNaren bidez. Xehetasunak SEA dokumentazioan.

## 3. DHCP

DHCP zerbitzaria WS_T6 da, eta bi esparru ditu:

| Esparrua | Sarea | Tartea | Atebidea (003) | DNS (006) | Domeinua (015) |
|---|---|---|---|---|---|
| `dhcp` | 192.168.10.0/24 (Infraestruktura) | 192.168.10.51 – 192.168.10.250 | 192.168.10.254 | 192.168.10.1 | core.lan |
| `Vlan40` | 192.168.40.0/24 (Intraneta) | 192.168.40.50 – 192.168.40.250 | 192.168.40.254 | 192.168.10.1 | core.lan |

DHCP zerbitzari bakarra erabiltzen dugu sare guztietarako, esleipen guztiak leku bakarrean ikusteko eta DNS dinamikoa domeinuarekin integratzeko. Intranetako ekipoak beste sare batean daudenez, pfSense-k DHCP eskaerak WS_T6 zerbitzarira birbidaltzen ditu (DHCP relay). Esparru bakoitzak bere sareko atebidea ematen du (pfSense-ren interfazea), eta DNS gisa beti WS_T6, domeinuko izenak ebazteko.

Zerbitzariek (GLPI, intraneta, Jitsi, SFTP, WordPress) IP finkoa dute, haien IPa DNS erregistroetan eta suebakiaren arauetan erabiltzen delako.

![DHCP esparruak WS_T6 zerbitzarian](Irudiak/szi2-07-dhcp-esparruak.png)

![Vlan40 esparruaren helbide-tartea](Irudiak/szi2-08-dhcp-tartea-40.png)

![Vlan40 esparruaren aukerak](Irudiak/szi2-09-dhcp-aukerak-40.png)

### 3.1 Konfigurazio aurreratua

| Ezarpena | Zer egiten du |
|---|---|
| Tarteak IP finkoetatik kanpo | `dhcp` esparruaren tartea .51–.250 da: zerbitzarien IP finkoak (.1–.8) eta pfSense (.254) tartetik kanpo daude, eta beraz ez da bazterketarik behar. Script-ak egiaztatu egiten du, eta tarte barruan legokeen IP finko bakoitzarentzat bazterketa sortuko luke |
| Erreserbak | Intranetako bezeroek beti IP bera jasotzen dute, MAC helbidearen arabera: **W11Bez1** → 192.168.40.50 (`BC:24:11:05:9C:25`) eta **W11Bez2** → 192.168.40.51 (`BC:24:11:32:58:02`). Suebakiaren arauetan eta GLPI-n ekipo bakoitza beti IP berean aurkitzen da |
| Esleipen-iraupena | Infraestruktura: 1 egun (86400 s, 051 aukera). Intraneta: 10 ordu (36000 s), lanaldi bat |
| DNS dinamikoa | DHCPak bezeroen A eta PTR erregistroak sortzen ditu DNSan (`DynamicUpdates: Always`), DNS dinamikoa onartzen ez duten bezeroentzat ere (`UpdateDnsRRForOlderClients`), eta esleipena iraungitzean ezabatzen ditu (`DeleteDnsRROnLeaseExpiry`) |
| DHCP relay | pfSense-k Intranetako eskaerak WS_T6-ra birbidaltzen ditu, zerbitzari bakarrak bi sareak kudeatzeko |

![DHCP: erreserbak, aukerak eta DNS dinamikoa](Irudiak/szi2-20-dhcp-erreserbak.jpg)

Intranetako bi bezeroek esparru honetatik hartu dute IPa:

![Vlan40 esparruko esleipenak: W11Bez1 eta W11Bez2](Irudiak/szi2-10-dhcp-esleipenak-40.png)

## 4. Web zerbitzariak

### 4.1 Ostalari birtualak

Web zerbitzu guztiak Apache-rekin daude, eta bakoitzak bere ostalari birtuala du, izenaren arabera (`ServerName`). Guztiek HTTPS erabiltzen dute. GLPI-n eta WordPress-en 80 portura sartzen denari 443ra birbideratzen zaio.

| Izena | Zerbitzaria | DocumentRoot | 80 portua | 443 portua | Ziurtagiria |
|---|---|---|---|---|---|
| www.core.eus | US-Wordpress | `/srv/www/wordpress` | `wordpress.conf` | `wordpress-ssl.conf` | Auto-sinatua (`www.core.eus`, `core.eus`) |
| glpi.core.eus | GLPI | `/var/www/glpi/public` | `glpi.conf` (birbideraketa) | `glpi-ssl.conf` | Auto-sinatua (`glpi.core.eus`) |
| intranet.core.eus | Intranet-host | `/var/www/html/Intranet` | `intranet.conf` | `intranet-ssl.conf` | Auto-sinatua (`intranet.core.eus`) |

Ziurtagiriak `openssl`-rekin sortu ditugu, RSA 2048 gakoarekin eta izena `subjectAltName` eremuan, nabigatzaile modernoek eremu hori eskatzen dutelako. Gako pribatuak `/etc/ssl/private/` karpetan daude, root-ek bakarrik irakur ditzan (600 baimenak).

### 4.2 WordPress (www.core.eus)

WordPress DMZn dago, Internetetik sar daitekeen zerbitzu bakarra delako: erasoren bat jasoz gero, ez du barneko sarera zuzenean sartzerik.

- Apache-ren 443 ostalari birtualak hasieran `/var/www/html` zuen DocumentRoot gisa, eta Apache-ren lehenetsitako orria erakusten zuen; `/srv/www/wordpress` jarri dugu, `Require all granted` eta `AllowOverride All` aukerekin (WordPress-en `.htaccess` fitxategiak funtzionatzeko).
- WordPress-en `siteurl` eta `home` aukerak `https://www.core.eus` gisa jarri ditugu. Lehen IPa zuten, eta nabigatzaileak IPra birbideratzen zuen izenarekin sartzean.
- `ssl` modulua gaitu dugu (`a2enmod ssl`).

Proba: `http://www.core.eus` irekitzean nabigatzaileak `https://www.core.eus`-ra birbideratzen du. Domeinutik kanpoko ekipo batean nabigatzaileak abisua erakusten du, ziurtagiria auto-sinatua delako eta ekipo horrek ez duelako fidagarritzat hartzen.

### 4.3 GLPI (glpi.core.eus)

- GLPI 10.0.18 bertsioak `public` karpeta erabiltzea gomendatzen du DocumentRoot gisa, `config/` eta `files/` karpetak webetik ez ikusteko. Horregatik `/var/www/glpi/public` jarri dugu, `RewriteEngine` arauekin (eskaera guztiak `index.php`-ra).
- 80 portuko ostalariak `Redirect permanent` egiten du `https://glpi.core.eus/`-ra.
- PHP-n `session.cookie_secure = On` eta `session.cookie_httponly = On` jarri ditugu: saio-cookiea HTTPS bidez bakarrik bidaltzen da eta JavaScript-ek ezin du irakurri. GLPI-k abisua ematen zuen aukera hori gabe.
- GLPI-ren konfigurazioan aplikazioaren URLa `https://glpi.core.eus` da, jakinarazpenetako estekak izen horrekin sortzeko.
- Ziurtagiria domeinuko ekipoetara GPO bidez banatu dugu (`ziurtagiriak` GPOa, ikus SEA dokumentazioa), nabigatzaileak abisurik ez emateko.

![https://glpi.core.eus: GLPIren saio-hasiera, core.lan LDAP jatorriarekin](Irudiak/szi2-15-https-glpi.jpg)

### 4.4 Intraneta (intranet.core.eus)

- Intraneta HTML, CSS, JavaScript eta PHP-z egindako web aplikazioa da, eta MariaDB datu-basea erabiltzen du (zerbitzari berean, `127.0.0.1:3306`, kanpotik sartu ezin dena).
- Hasieran `000-default.conf` ostalariak zerbitzatzen zuen 80 portuan. Desgaitu egin dugu, eta `intranet.conf` (80) eta `intranet-ssl.conf` (443) sortu ditugu.
- Intranetaren saio-hasiera `https://intranet.core.eus` helbidean zerbitzatzen da.

![https://intranet.core.eus: intranetaren saio-hasiera](Irudiak/szi2-16-https-intranet.jpg)

### 4.5 Segurtasuna eta optimizazioa

Hiru Apache zerbitzarietan (GLPI, intraneta eta WordPress) konfigurazio berbera aplikatu dugu, `/etc/apache2/conf-available/segurtasuna.conf` fitxategian (`a2enconf segurtasuna`), ostalari birtual guztiei eragiten diena:

| Ezarpena | Zertarako |
|---|---|
| `ServerTokens Prod` eta `ServerSignature Off` | Apache-k ez du bere bertsioa erakusten (`Server: Apache` bakarrik), erasotzaileek ahultasun ezagunak bilatzeko informazio gutxiago izan dezaten |
| `TraceEnable Off` | TRACE metodoa desgaitzen du (*Cross-Site Tracing* erasoak) |
| `SSLProtocol -all +TLSv1.2 +TLSv1.3` | TLS 1.2 eta 1.3 bakarrik onartzen dira; SSLv3, TLS 1.0 eta 1.1 zaharrak eta ahulak dira |
| `SSLHonorCipherOrder on` | Zerbitzariak aukeratzen du zifratze-algoritmoa, sendoenak lehenetsiz |
| `X-Content-Type-Options: nosniff` | Nabigatzaileak ez du fitxategi-mota asmatzen (MIME *sniffing*) |
| `X-Frame-Options: SAMEORIGIN` | Orriak ezin dira beste webgune baten barruan txertatu (*clickjacking*) |
| `Referrer-Policy: strict-origin-when-cross-origin` | Beste guneetara joatean ez da URL osoa bidaltzen |

`headers` modulua gaitu dugu (`a2enmod headers`). Aldaketak script batekin aplikatu ditugu ([`szi-aplikatu.sh`](scripts/szi-aplikatu.sh), `web` modua): `/etc/apache2` karpetaren babeskopia egiten du, `apache2ctl configtest` bidez konfigurazioa egiaztatzen du eta, zuzena bada bakarrik, Apache birkargatzen du; bestela babeskopia berrezartzen du.

HSTS (`Strict-Transport-Security`) ez dugu gaitu nahita: ziurtagiriak auto-sinatuak dira, eta nabigatzaile batek ziurtagiria fidagarritzat hartzen ez badu, HSTS-k orrira sartzea erabat eragozten du ("Jarraitu" aukerarik gabe).

Probak (`curl -I` eta `openssl s_client` zerbitzari bakoitzean):

| Zerbitzaria | `Server` goiburua | Segurtasun goiburuak | HTTPS | TLS 1.2 |
|---|---|---|---|---|
| GLPI | `Apache` (bertsiorik gabe) | Bai | 200 OK | Onartua |
| Intraneta | `Apache` (bertsiorik gabe) | Bai | 200 OK | Onartua |
| WordPress | `Apache` (bertsiorik gabe) | Bai | 301 (`https://www.core.eus/`) | Onartua |

![Apache-ren optimizazioa: GLPI eta intraneta](Irudiak/szi2-17-apache-glpi-intranet.png)

![Apache-ren optimizazioa: intraneta eta WordPress](Irudiak/szi2-18-apache-wordpress.png)

### 4.6 Jitsi Meet

Jitsi Meet 1. erronkan instalatu genuen (nginx + HTTPS). Xehetasunak 1. erronkako SZI dokumentazioan.

### 4.7 Suebakia

| Nondik | Nora | Portuak | Zergatik |
|---|---|---|---|
| Intraneta (OPT2) | Edozein | TCP 80, 443 | Langileek web zerbitzuak erabiltzeko |
| VPN (10.20.0.0/24) | Infraestruktura (LAN) | TCP 80, 443 | Etxetik GLPI, intraneta eta Jitsi |
| VPN (10.20.0.0/24) | DMZ (OPT1) | TCP 80, 443 | Etxetik WordPress |

## 5. Fitxategi-transferentzia: SFTP

### 5.1 Zerbitzua

Langileek fitxategiak modu seguruan igo eta jaisteko SFTP zerbitzari bat jarri dugu, OpenSSH-rekin, US-SFTP zerbitzarian (Ubuntu Server 24.04, 192.168.20.9).

Zerbitzaria DMZn dago, ez Infraestruktura sarean. SFTPa kanpotik ere erabil daitekeen zerbitzua da (langileak, bezeroak edo hornitzaileak), eta barneko saretik bereizita egotea komeni da: zerbitzari horri eraso bat eginez gero, erasotzaileak ez du barneko zerbitzarietara zuzeneko sarbiderik izan behar. Hasieran Infraestruktura sarean (192.168.10.4) instalatu genuen, eta gero DMZra eraman genuen.

SFTP aukeratu dugu, FTP beharrean, SSH gainean doalako: pasahitzak eta fitxategiak zifratuta bidaltzen dira (FTPk testu arruntean bidaltzen ditu), eta portu bakarra behar du (TCP 22). Ez dago zerbitzu gehigarririk instalatu beharrik: OpenSSH-ren barneko `internal-sftp` erabiltzen da.

### 5.2 Konfigurazioa

`sftpusers` taldeko erabiltzaileak euren karpetan itxita daude (chroot) eta SFTP bakarrik erabil dezakete, ez kontsola:

```
Subsystem   sftp    internal-sftp

Match Group sftpusers
    ChrootDirectory /sftp/%u
    ForceCommand internal-sftp
    PasswordAuthentication yes
    AllowTcpForwarding no
    X11Forwarding no
```

- **internal-sftp**: OpenSSH-ren barneko SFTPa; ez du chroot barruan programarik behar.
- **ChrootDirectory /sftp/%u**: erabiltzaile bakoitzak bere karpeta ikusten du sistemaren erro gisa, eta ezin du beste inoren karpetarik ikusi.
- **ForceCommand internal-sftp**: SSH bidez sartzen saiatzen bada ere, ez du kontsolarik lortzen.
- **AllowTcpForwarding eta X11Forwarding no**: zerbitzaria beste sareetara iristeko tunel gisa ez erabiltzeko.

![US-SFTP: sshd_config fitxategiko Match Group sftpusers blokea](Irudiak/szi2-01-sftp-sshd-config.png)

Karpeten egitura:

| Karpeta | Jabea | Baimenak | Zergatik |
|---|---|---|---|
| `/sftp` | root | 755 | OpenSSH-k chroot-eko bide osoa root-ena izatea eskatzen du |
| `/sftp/<erabiltzailea>` | root | 755 | Bera da chroot-a; erabiltzaileak ezin du bertan idatzi |
| `/sftp/<erabiltzailea>/fitxategiak` | erabiltzailea | 700 | Erabiltzaileak hemen igotzen ditu fitxategiak |

Ubuntu 24.04-n SSH socket bidez abiarazten da (`ssh.socket`), eta konfigurazioa aldatu ondoren zerbitzuak ez zuen aldaketa hartzen: erabiltzaileak "Received message too long" errorea jasotzen zuen, ForceCommand aplikatzen ez zelako eta saioak testua idazten zuelako. `ssh.socket` desgaitu eta `ssh` zerbitzua bakarrik utzi dugu.

### 5.3 Erabiltzaileak eta taldeak

Sail bakoitzak bere taldea du, eta erabiltzaile bakoitzak bi karpeta ditu bere chroot-aren barruan: pribatua (`fitxategiak`) eta bere sailarena (`saila`). Erabiltzaile guztiak `sftpusers` taldean ere badaude, `Match Group` blokea haiei aplikatzeko.

| Erabiltzailea | Taldeak | `fitxategiak` (pribatua) | `saila` (partekatua) |
|---|---|---|---|
| obravo | sftpusers, sftp-it | Bera bakarrik (700) | IT sailekoak (`sftp-it`) |
| jlopez | sftpusers, sftp-finantzak | Bera bakarrik (700) | Finantzak sailekoak (`sftp-finantzak`) |
| iherran | sftpusers, sftp-erosketak | Bera bakarrik (700) | Erosketak sailekoak (`sftp-erosketak`) |

Sailen karpetak `/srv/sftp-sailak/<saila>` direktorioan daude, `root:sftp-<saila>` jabearekin eta **2770** baimenekin: taldekoek bakarrik irakurri eta idatz dezakete, eta *setgid* bitari esker sortzen diren fitxategiak taldearenak dira, sailekide guztiek erabil ditzaten. Erabiltzaileak chroot-ean itxita daudenez, sailaren karpeta haien `/sftp/<erabiltzailea>/saila` karpetan muntatzen da (*bind mount*), eta `/etc/fstab` fitxategian gordeta dago zerbitzaria berrabiaraztean berriro muntatzeko.

Erabiltzaileak eta taldeak [`sftp-sailak.sh`](scripts/sftp-sailak.sh) script-arekin sortu ditugu: zerrenda batetik (`erabiltzailea:saila`) taldeak, karpetak, baimenak eta muntaketak sortzen ditu, eta `/var/log/sftp-sailak.log` fitxategian idazten du. Erabiltzaile edo sail berri bat gehitzeko, zerrendan lerro bat gehitu eta script-a berriro exekutatzea nahikoa da. Erabiltzaileek ez dute kontsolarik (`/usr/sbin/nologin`).

![Taldeak eta karpeten baimenak](Irudiak/szi2-11-sftp-taldeak-karpetak.jpg)

### 5.4 Sarbidea

Zerbitzarira TCP 22 portutik sare hauetatik bakarrik sar daiteke. Zerbitzariko suebakiak (`ufw`) eta pfSense-k (DMZko zerbitzarirako arauak) mugatzen dute:

| Sarea | Zergatik |
|---|---|
| 192.168.10.0/24 (Infraestruktura) | Administrazioa |
| 192.168.40.0/24 (Intraneta) | Langileen ekipoak |
| 10.20.0.0/24 (OpenVPN) | Etxetik lan egiten duten langileak |

![ufw arauak eta sailen karpeten muntaketak](Irudiak/szi2-12-sftp-ufw-muntaiak.png)

Langileek komando bidez (`sftp`) edo programa grafiko batekin (WinSCP, FileZilla) konekta daitezke, `sftp.core.eus` izenarekin eta 22 portuarekin.

### 5.5 Probak

| Proba | Emaitza |
|---|---|
| `sftp obravo@sftp.core.eus` etxetik, VPN bidez | Ondo: saioa hasi da (DNSak 192.168.20.9 ebazten du) |
| `pwd` | `/`: erabiltzailea bere chroot-ean dago |
| `ls` | `fitxategiak` eta `saila` bakarrik ikusten ditu |
| `put` `saila/it-proba.txt` eta `fitxategiak/pribatua.txt` | Ondo: bi fitxategiak igo dira |
| `cd ../jlopez` | Ukatua: ezin da chroot-etik atera |
| `jlopez` erabiltzailearekin `ls saila` | Hutsik: ez du IT sailaren `it-proba.txt` ikusten, bere saila Finantzak delako |
| `ssh obravo@sftp.core.eus` | Ukatua: "This service allows sftp connections only" (ForceCommand) |

![SFTP probak: obravo eta jlopez](Irudiak/szi2-13-sftp-probak.png)

![SSH ukatuta: SFTP bakarrik onartzen da](Irudiak/szi2-14-sftp-ssh-ukatuta.png)
