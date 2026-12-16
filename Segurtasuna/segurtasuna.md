# SEG: Segurtasuna

> **SEG dokumentu osagarriak:**
> - [Kontingentzia plana](kontingentzia_plana.md): enpresaren deskribapena, aktiboak eta arrisku-kasuak
> - [DBLO plana](DBLO_plana.md): datu pertsonalen babesa eta aplikatu beharreko legedia

**1\. Sarea**

Bi Pfsense suebaki ditugu, enpresa bakoitzean bat: 192.168.71.136 eta 192.168.71.137 helbideetan.

![sare eskema](../Irudiak/seg1_sare_eskema.png)

**1.1. Sare-arkitektura, Izendapena eta IP Helbideratzea**

Sare-segmentazio egokia bermatzeko, hiru vlan konfiguratu dira 1.enpresaren kasuan, bakoitzari IP tarte eta atebide (*gateway*) zehatz bat esleituz. Beraz, denetara 4 sare ezberdin ditugu 1.enpresa eta 2.enpresa artean:

-   **WAN:** Kanpo-sarera eta Internetera konektatzen den interfazea. Bere IP helbidea 192.168.71.136 da.

-   **DMZ (192.168.20.0/24):** Kanpotik atzigarriak izan behar duten zerbitzu publikoak isolatzeko eremu desmilitarizatua. Suebakiaren interfazeak .20.254 IPa du. Bertan kokatzen dira:

    -   **WordPress:** 192.168.20.2

    -   **SFTP zerbitzaria:** 192.168.20.3

    -   Enpresako zerbitzu bat imititatzen duen **HoneyPot**-a: 192.168.20.30

-   **INFRAESTRUKTURA (192.168.10.0/24):** Barne-zerbitzu kritikoak biltzen dituen sarea. Suebakiaren atebidea .10.254 da. Bertako zerbitzariak:

    -   **WS_T6 (Windows Server):** 192.168.10.1

    -   **Jitsi:** 192.168.10.3

    -   **Intranet:** 192.168.10.4

    -   **GLPI:** 192.168.10.5

    -   **CUPS (Inprimaketa-zerbitzaria):** 192.168.10.6

    -   **TrueNAS:** 192.168.10.7

-   **LAN (192.168.40.0/24):** Erabiltzaileen ekipo bezeroak (Windows 11) eta sareko inprimagailua (192.168.40.x) hartzen dituen sarea. Atebidea .40.254 da.

-   **VPN Site-to-Site - 2. Enpresa:** Kanpoko egoitzarekin (192.168.30.0/24 sarea, .30.254 atebidearekin) lotura zifratua ezartzen duen tunela. Bere interneterako aterabidea 192.168.71.137 IP helbidea da.

**1.2. Ataken Aukeraketa eta Suebakiaren Arauak**

Suebakiaren funtzionamendua **"lehenetsita ukatu" (*default deny*)** printzipioan oinarritzen da. Soilik beharrezkoak diren ataka eta protokoloak ireki dira:

| **Jatorria** | **Helburua** | **Protokoloa / Ataka** | **Ekintza** | **Justifikazio Teknikoa** |
| --- | --- | --- | --- | --- |
| **WAN (Edozein)** | DMZ (192.168.20.2) | TCP 80, 443 (HTTP/S) | **Baimendu** | Kanpoko erabiltzaileek webgunea (WordPress) kontsultatu ahal izateko (NAT/Port Forward bidez). |
| **WAN (Edozein)** | DMZ (192.168.20.3) | TCP 22 (SFTP) | **Baimendu** | Fitxategien transferentzia segurua kanpotik DMZra ahalbidetzeko. |
| **DMZ** | INFRAESTRUKTURA / LAN | Edozein | **Blokeatu** | DMZko zerbitzari bat erasotua izanez gero, erasotzaileak barne-sarera jauzi egitea eragozteko. |
| **LAN (192.168.40.0/24)** | INFRAESTRUKTURA | TCP/UDP 53, 88, 389, 445 | **Baimendu** | Bezeroek Domeinu Kontrolatzailean (WS_T6) autentifikatzeko eta DNS ebazpena egiteko. |
| **LAN (192.168.40.0/24)** | INFRAESTRUKTURA | TCP 80, 443, 631 | **Baimendu** | Langileek Intranet, GLPI, Jitsi eta CUPS zerbitzuak erabili ahal izateko. |
| **LAN / INFRA** | WAN (Internet) | TCP 80, 443, UDP 53 | **Baimendu** | Interneterako nabigazio segurua eta sistemen eguneraketak bermatzeko. |
| **VPN (2. Enpresa)** | INFRA (192.168.10.0/24) | Beharrezko atakak | **Baimendu** | Bi egoitzen arteko baliabide partekatuak (adib. TrueNAS edo Intranet) modu zifratuan atzitzeko. |

**1.3. Segurtasun Planteamenduaren Justifikazioa**

Diseinatutako arkitekturak **defentsa sakonean** (*defense-in-depth*) bermatzen du:

1.  **Isolamendua:** Zerbitzu publikoak (DMZ) eta barneko baliabide sentikorrak (Infraestruktura eta LAN) bereizita egoteak arriskuak mugatzen ditu.

2.  **Trafikoaren kontrol zehatza:** Ataka estandar eta seguruak (HTTPS, SFTP) lehenetsi dira, eta beharrezkoak ez diren konexio guztiak (hala nola DMZtik barne-sareetara doazenak) esplizituki blokeatu dira.

3.  **Konfidentzialtasuna:** Bigarren enpresarekiko komunikazioa VPN tunel baten bidez bideratzen da, datuak Internet publikotik zifratuta bidaiatzen dutela ziurtatuz.


**2\. Segurtasun gehigarria: Suricata IDSa eta OpenCanary Honeypota**

Sarearen segurtasuna indartzeko, Suricata IDS eta OpenCanary honeypot sistemak ezarri ditugu, bakoitzak funtzio desberdin bat izango duelarik. Bi tresnak batera erabilita, kanpoko zein barneko mehatxuen aurrean detekzio-gaitasun handiagoa lortzea da helburua.

**2.1. Suricata IDS**

**Suricata IDS** sareko trafikoa aztertzeko ezarri dugu, konporatmantu sospetxosoen billa (malwarearen patroiak, bot-ena…). Bereziki, WANetik datozen konexioak eta barne-sareetako (infrasetruktura eta bezeroen sarea) komunikazioak monitorizatzeko konfiguratu dugu.

WANeko trafikoa aztertzea interesgarria da Internetetik enpresako zerbitzuetara zuzendutako sare-eskaneoak, eraso-saiakerak eta bestelako jarduera susmagarriak hautemateko balioko baitu.

Bestalde, barne-sareetan Suricata ezartzea ere garrantzitsua da. Izan ere, mehatxu guztiak ez dira Internetetik zuzenean sartzen. Erabiltzaileak phishing-mezuen bidez engainatuta, PDF edo bestelako fitxategi maltzurrak exekuta ditzaten engainatu ditzakete hackerrek, eta horren ondorioz malwarea sarean zabaltzen has daiteke. Suricatak malware horrek sortutako sare-komunikazio susmagarriak, beste ekipo batzuk bilatzeko eskaneo-sahiakerak, mugimendu lateralak eta kanpoko Command and Control (C2) zerbitzariekiko komunikazioak detektatzen lagunduko du.

![sare eskema](../Irudiak/seg2_suricata.png)

Arau hauekin konfiguratu dugu:

| **Arau-fitxategia** | **Zertarako den (Detektatzen duena)** |
| --- | --- |
| **emerging-botcc.rules** | **Botnet Command & Control (C2):** Kutsatutako gailuek (bot-ek) erasotzaileen zerbitzariekin egiten dituzten komunikazioak detektatzen ditu, aginduak jasotzeko edo datuak lapurtzeko. |
| **emerging-exploit.rules** | **Ahultasunen ustiapena (Exploits):** Sistema eragile, sare-zerbitzu edo protokoloetako segurtasun-zuloak (adibidez, buffer overflow, RCE) ustiatzen saiatzen diren erasoak. |
| **emerging-malware.rules** | **Malware orokorra:** Birus, troiar, ransomware edo spyware ezagunen deskargak, instalazioak eta jarduera gaiztoak. |
| **emerging-mobile_malware.rules** | **Gailu mugikorretako malwarea:** Batez ere Android edo iOS sistemetara bideratutako software gaiztoaren trafikoa eta komunikazioak. |
| **emerging-remote_access.rules** | **Urruneko sarbidea (RAT / RMM):** Baimenik gabeko urruneko kontrol-tresnak (Remote Access Trojans) edo urruneko kudeaketa-softwarearen (TeamViewer, AnyDesk, etab.) erabilera susmagarria. |
| **emerging-scan.rules** | **Sareko eskaneatzeak:** Erasotzaileek sistemak aztertzeko egiten dituzten mugimenduak (portu-eskaneatzeak Nmap bezalako tresnekin, zerbitzuen enumerazioa, etab.). |
| **emerging-web_client.rules** | **Web bezeroen aurkako erasoak:** Nabigatzaileei (Chrome, Firefox, Edge...) edo nabigatzaileen gehigarriei zuzendutako erasoak (adibidez, *drive-by downloads* edo webgune gaiztoetatik datozen scriptak). |
| **emerging-web_server.rules** | **Web zerbitzarien aurkako erasoak:** Web aplikazioak eta zerbitzariak (Apache, Nginx, IIS...) babesteko arauak (SQL injekzioak, XSS, path traversal, etab.). |
| **emerging-worm.rules** | **Sareko harrak (Worms):** Sarean zehar bere kabuz hedatzen diren malwareen trafikoa (adibidez, SMB edo bestelako barne-protokoloen bidez alboko mugimenduak egiten dituztenak). |

**2.2. OpenCanary Honeypot**

**OpenCanary honeypota-ren** bidez, bertan jarritako zerbitzu faltsuen aurkako (zerbitzari faltsu bat izatea simulatuko dugu) interakzio susmagarriak detektatzeko erabiliko dugu.

DMZko azpisarean kokatu dugu, WordPress zerbitzariaren ondoan baina makina birtual independente batean (proxmoxen jarritako ubuntu VM bat). Helburua da erasotzaile batek DMZra sartzea lortzen badu edo bertako beste zerbitzu batzuk aztertzen hasten bada, honeypotak eskaintzen dituen zerbitzu faltsuen aurkako konexio-saiakerak detektatzea. Hacker batek gure sare horretan sartzea lortuko balu, SFTP zerbitzaria izatea emulatzen duen gure Honeypot-a ikusiko luke. Hackerrentzat makina erakargarria izateko, 22 ssh, 80 http, 445 smb eta 21 ftp portuak zabalik dituen makina bat konfiguratu dugu.

Horrez gain, azpiegituraren azpisarean bigarren OpenCanary makina bat ezartzea aurreikusten da, bertako zerbitzarietara zuzendutako baimenik gabeko konexio-saiakerak eta barneko mugimendu susmagarriak hautemateko.


**3\. VPN**

**3.1. Etxetik enpresara tunela**

Enpresako langileak beraien etxeetatik enpresako sarera era seguruan konektatzeko **OpenVPN** aukeratu dugu, informazioaren konfidentzialtasuna nahiz osotasuna bermatzeko irtenbide aproposena dela uste baitugu.

Software hau kode irekikoa da eta etengabe ikuskatzen da, horrek segurtasun-maila oso altua ziurtatzen duelarik. Gainera, OpenSSL liburutegia eta TLS protokoloa erabiltzen ditu trafiko guztia zifratzeko, baita ziurtagiri digitalen bidezko autentifikazio sendoa ere, baimenik gabeko sarbideak saihestuz.

Azkenik, sareko diseinuari dagokionez, OpenVPN oso malgua da eta sistema eragile guztietan funtzionatzen du. Enpresako suebakian (firewall) erraz integra daiteke eta TCP/UDP portuen bidez lan egiten duenez, langileak edozein etxeko konexiotatik arazo teknikorik gabe lan egitea ahalbidetzen du, sarbide-kontrol egokia mantenduz.

![sare eskema](../Irudiak/seg3_openVPN.png)

Langileak enpresara konektatu ahal izateko, bertako Active Direcoryko erabiltzaileak erabiliz sartu ahal izateko konfiguratu dugu.

**3.2. 1.enpresatik 2.enpresara tunela**

Lehenengo eta bigarren enpresen arteko lotura segurua ezartzeko **IPsec** protokoloa aukeratu dugu, *Site-to-Site* (egoitzatik egoitzara) konexioetarako estandarrik sendoena eta eraginkorrena delako, enpresaren segurtasun-planak eskatzen dituen bermeak betez.

IPsec sare-geruzan (3. geruzan) lan egiten duen protokoloa denez, bi enpresetako bideratzaileen (router) edo suebakien (firewall) artean tunel zifratu iraunkor bat sortzen du. Horri esker, erabiltzaileek ez dute euren gailuetan inolako bezero-softwarerik instalatu edo konfiguratu beharrik; bi sare lokalen arteko komunikazioa guztiz gardena eta automatikoa da.

Segurtasunari dagokionez, ESP (*Encapsulating Security Payload*) eta AH (*Authentication Header*) protokoloen bidez, pakete guztien zifratzea, autentifikazioa eta osotasuna ziurtatzen ditu. Gainera, hardware mailako azelerazioa onartzen duenez, errendimendu oso altua eta latentzia baxua eskaintzen ditu, enpresa arteko datu-trafiko jarraitua eta bolumen handikoa kudeatzeko aukera ezin hobea izanik.

![sare eskema](../Irudiak/seg4_IPsec.png)
