[← SEG: Segurtasuna](segurtasuna.md)

**KONTINGENTZIA-PLANA**
=======================

Kontingentzia-plan honen helburua enpresaren sistema informatikoaren erabilgarritasuna, osotasuna eta konfidentzialtasuna bermatzea da, eta gertakari larri baten aurrean zerbitzuak ahalik eta denbora laburrenean berreskuratzea.

**1\. Enpresaren deskribapena eta azpiegitura informatikoa**
------------------------------------------------------------

Core supermerkatu ekologiko bat da, 8 langilez eta lau sailez osatua: IT, Giza Baliabideak, Erosketak eta Finantzak. Erosketen kudeaketa, kontabilitatea, langileen informazioa, barne-komunikazioa eta webgunearen kudeaketa sistema informatikoaren menpe daude. Horregatik, azpiegituraren etenaldi batek enpresaren jarduera arrunta nabarmen kaltetu dezake.

Gure enpresak beste enpresa bat du bereganatuta, hori dela eta, enpresaren azpiegitura bi kokapenetan banatuta dago. Lehenengo kokapenea, 1. enpresan, bertako zerbitzariak eta zerbitzuak (sare baten), webgunea (DMZ sarean), eta inprimagailua eta langileen ordenagailuak ditugu (beste sare baten). Bigarren kokapenak, 2. enpresa, egitura sinpleagoa du; bere suebakia (pf sense), LAN sarea, domeinu-kontrolatzailea eta Windows 11 lanpostuak ditu. Gaur egun ditugun makina guztiak makina birtualak dira.

Bi kokapenen arteko komunikazioa VPN site-to-site konexio baten bidez egiten da. Horri esker, bi sareek modu seguruan komunikatu dezakete Internet sare publikoa erabiliz.

**Lehen kokapena: 1. enpresako azpiegitura**

Hainbat sare ditugu 1.enpresan:

-   **DMZ (192.168.20.0/24):** kanpoko sarbidea behar duten zerbitzuak kokatzen dira hemen. WordPress webgunea eta SFTP zerbitzaria daude, baita honeypot bat ere. Honeypot-a erasotzaile posibleen jarduera detektatzeko eta aztertzeko erabiltzen da, benetako sistemetatik bereizita.

-   **Azpiegitura-sarea (192.168.10.0/24):** enpresaren barneko zerbitzari nagusiak daude bertan: Windows Server, Jitsi, intraneta, GLPI, CUPS eta TrueNAS.

-   **LAN sarea (192.168.40.0/24):** erabiltzaileen ordenagailuak eta inprimagailua konektatzen dira bertara.

-   **Kanpoko konexioa:** Interneteko interfazea, WAN interfazea.

Sare horien arteko komunikazioa pfSense suebakiaren bidez kontrolatzen da. pfSense-ak sare bakoitzaren arteko trafikoa iragazten du, baimendutako komunikazioak soilik onartuz.

Gainera, pfSense-n **Suricata IDS/IPS sistema** instalatuta dago. Sistema horrek sareko trafikoa aztertzen du, jarduera susmagarriak, eraso-saiakerak eta arau gaiztoekin bat datozen konexioak identifikatzeko. Konfigurazioaren arabera, trafikoa blokeatzeko ere erabil daiteke.

**Bigarren kokapena: 2. enpresa**

Bigarren kokapenak bere suebakia eta LAN sare propioa ditu (192.168.30.0/24). Bertan domeinu-kontrolatzailea (DC) eta Windows 11 sistema duten langileak daude.

Bi kokapenen arteko VPN site-to-site konexioak sare pribatuen arteko komunikazioa ahalbidetzen du, Internet bidezko komunikazioa zifratuz eta enpresaren informazioaren segurtasuna babestuz.

### **Azpiegiturako makina eta zerbitzu nagusiak**

| **Makina / Sistema** | **Sistema eragilea edo plataforma** | **Zerbitzua** | **IP helbidea** |
| --- | --- | --- | --- |
| Proxmox | Proxmox VE 8.4.0 | Hipervisorea eta makina birtualen kudeaketa | 192.168.71.185 |
| pfSense | pfSense 2.7.2 | Lehen kokapeneko suebakia, sareen arteko bideraketa eta Suricata | Sare-interfaze bakoitzean .254 |
| WS_T6 | Windows Server | AD, DNS, DHCP, fitxategiak eta erabiltzaileen kudeaketa | 192.168.10.1 |
| WordPress | Ubuntu Server | Webgunea ([www.core.eus](http://www.core.eus)) | 192.168.20.2 |
| SFTP | Ubuntu Server | Fitxategien transferentzia segurua | 192.168.20.3 |
| Honeypot | Sistema birtualizatua | Eraso-saiakerak eta jarduera susmagarriak detektatzea | DMZ sarean |
| Jitsi | Ubuntu Server | Bideo-deiak (jitsi.core.eus) | 192.168.10.3 |
| Intranet | Zerbitzaria | Barne-komunikazioa eta informazioa | 192.168.10.4 |
| GLPI | Ubuntu Server | Intzidentzien kudeaketa eta inbentarioa | 192.168.10.5 |
| CUPS | Ubuntu Server | Inprimagailuen partekatzea | 192.168.10.6 |
| TrueNAS | TrueNAS | Biltegiratzea eta datuen kopiak | 192.168.10.7 |
| Bigarren suebakia | Firewall | Bigarren kokapeneko sarearen babesa eta VPN konexioa | 192.168.30.254 |
| DC | Windows Server | Bigarren kokapeneko domeinu-kontrolatzailea | 192.168.30.1 |
| WIN11BEZ1 / WIN11BEZ2 | Windows 11 | Bigarren kokapeneko lanpostuak | 192.168.30.0/24 |

Lehen kokapeneko LAN sarean Windows 11 ordenagailuak eta sareko inprimagailua ere badaude, 192.168.40.0/24 azpisarean.



**2\. Aktiboen azterketa**
--------------------------

Aktiboen azterketa MAGERIT metodologian oinarrituta egin da, PILAR tresnaren ikuspegia erabiliz. Arriskuen balorazioa INCIBEk enpresa txikientzat proposatzen duen 1etik 3rako eskalan egin da.

Aktibo bakoitza hiru segurtasun-irizpideren arabera aztertu da:

-   **D – Erabilgarritasuna:** informazioa edo zerbitzua behar denean eskuragarri egotea.

-   **I – Osotasuna:** informazioa baimenik gabe aldatua edo hondatua ez izatea.

-   **C – Konfidentzialtasuna:** informazioa baimendutako pertsonek soilik eskuratu ahal izatea.

Guztira, 15 aktibo identifikatu dira, zerbitzuak, hardwarea, komunikazioak, datuak eta pertsonak barne.

Kritikotasun handiena duten aktiboak hauek dira:

-   **pfSense-ak:** sareen arteko komunikazioa eta kanpoko sarbideen segurtasuna kontrolatzen dituztelako.

-   **Windows Server eta Active Directory:** erabiltzaileen autentifikazioa, domeinua eta sareko hainbat zerbitzu kudeatzen dituztelako.

-   **TrueNAS eta enpresaren datuak:** informazioaren biltegiratzea eta berreskurapena bermatzen dituztelako.

-   **Sare-azpiegitura eta VPN:** bi kokapenen arteko eta barneko komunikazioa ahalbidetzen dutelako.

-   **Kredentzialak:** erabiltzaileen eta administratzaileen kontuetarako sarbidea ematen dutelako.

-   **Langileen, finantzen eta hornitzaileen datuak:** informazio konfidentziala eta negozioaren jarduerarako funtsezkoa delako.

Segurtasun-azpiegituran Suricata eta honeypot-a ere aktibo garrantzitsuak dira. Suricata-k sareko jarduera susmagarriak detektatzen laguntzen du, eta honeypot-ak eraso-saiakerak aztertzeko informazioa eskaintzen du.

### **Arrisku nagusien identifikazioa eta balorazioa**

Arriskua kalkulatzeko probabilitatea eta eragina biderkatu dira:

**Arriskua = Probabilitatea × Eragina**

| **Kodea** | **Arriskua** | **P** | **E** | **Maila** | **Tratamendua** |
| --- | --- | --- | --- | --- | --- |
| R2 | Phishinga eta kredentzial-lapurreta | 3 | 3 | 9 – Altua | Murriztu (K6) |
| R1 | Ransomwarea eta malwarea | 2 | 3 | 6 – Altua | Murriztu (K1) |
| R3 | Giza akatsaren ondoriozko datu-galera | 2 | 3 | 6 – Altua | Murriztu (segurtasun-kopiak) |
| R4 | Domeinu-kontrolatzailearen erorketa | 2 | 3 | 6 – Altua | Murriztu (K2) |
| R5 | Internet edo VPN konexioaren etena | 2 | 3 | 6 – Altua | Murriztu edo transferitu (K3) |
| R6 | Proxmox hipervisorearen matxura | 2 | 2 | 4 – Ertaina | Murriztu (K4) |
| R7 | WordPress webgunearen aurkako erasoa | 2 | 2 | 4 – Ertaina | Murriztu (K5) |
| R8 | Suebakiaren matxura edo konfigurazio okerra | 1 | 3 | 3 – Ertaina | Murriztu |
| R9 | Suricata-ren hutsegitea edo detekzio-galera | 1 | 2 | 2 – Baxua | Murriztu |
| R10 | Honeypot-aren konpromisoa edo erabilgarritasun-galera | 1 | 2 | 2 – Baxua | Murriztu |
| R11 | Inprimaketa-zerbitzuaren erorketa | 2 | 1 | 2 – Baxua | Onartu |
| R12 | Jitsi bideo-deien zerbitzuaren erorketa | 2 | 1 | 2 – Baxua | Onartu |

Arrisku nagusien artean, bereziki nabarmentzen dira ransomwarea, phishinga, datu-galera, domeinu-kontrolatzailearen erorketa eta Internet edo VPN konexioaren etena. Arrisku horiek enpresaren eguneroko jardueran eragin handia izan dezakete.

Horregatik, lehenengo neurri gisa 3-2-1 segurtasun-kopien estrategia (3 segurtasun kopia 2 euskarri desberdinetan gordeta eta horietako bat kanpoko kokapen baten gordeta) ezartzea aurreikusi da, TrueNAS erabiliz biltegiratze-sistema gisa eta kopia gehigarriak beste euskarri batean gordez. Horrez gain, autentifikazio sendoa, VPN konexioaren segurtasuna, pfSense-ren arau egokiak, Suricata-ren monitorizazioa eta langileen segurtasun-kontzientziazioa sustatu beharko lirateke.

**3\. Arrisku-kasuak eta erantzun-prozedurak**
----------------------------------------------

Arrisku altu eta ertain nagusientzat erantzun-fitxa bana prestatu da. Fitxa bakoitzean egoeraren deskribapena, detekzio-metodoak, erantzun-urratsak, berreskuratze-prozedurak, arduradunak eta RTO/RPO helburuak zehazten dira.

| **Fitxa** | **Arrisku-kasua** | **RTO** | **RPO** |
| --- | --- | --- | --- |
| K1 | Ransomware-erasoa | 8 ordu | 24 ordu |
| K2 | Domeinu-kontrolatzailearen erorketa | 4 ordu | 24 ordu |
| K3 | Cloud hornitzailearen edo Internet/VPN konexioaren etena | Hornitzailearen araberakoa | — |
| K4 | Proxmox hipervisorearen matxura | 24 ordu | 24 ordu |
| K5 | WordPress webgunearen aurkako erasoa | 24 ordu | 24 ordu |
| K6 | Phishinga eta kredentzial-lapurreta | Kontua ordubetean blokeatzea | — |

**RTO (Recovery Time Objective):** zerbitzua berrezartzeko gehienezko helburuko denbora.

**RPO (Recovery Point Objective):** berreskurapenean onar daitekeen datu-galera maximoa, denboran neurtuta.

### **Zerbitzuen berreskuratze-lehentasuna**

Zerbitzu bat baino gehiago aldi berean erortzen badira, berreskurapena lehentasun-ordena honen arabera egingo da:

1.  **Suebakiak eta sare-komunikazioak:** pfSense, bigarren suebakia eta VPN site-to-site konexioa berrezartzea. Sareen arteko komunikazioa eta Interneteko sarbidea bermatzea.

2.  **Domeinu-kontrolatzailea:** Active Directory, DNS eta DHCP zerbitzuak berrezartzea.

3.  **Datuak eta biltegiratzea:** TrueNAS eta enpresaren fitxategiak berreskuratzea.

4.  **Barneko zerbitzuak:** intraneta eta GLPI berrezartzea.

5.  **Webgunea:** WordPress zerbitzua berreskuratzea eta haren funtzionamendua egiaztatzea.

6.  **Komunikazio-zerbitzuak:** Jitsi berrezartzea.

7.  **Inprimaketa-zerbitzua:** CUPS eta sareko inprimagailuak berrezartzea.

8.  **Segurtasun-monitorizazioa:** Suricata eta honeypot-aren funtzionamendua egiaztatzea eta berriz aktibatzea.

Berreskuratze-prozesuan, zerbitzu bakoitzaren menpekotasunak kontuan hartuko dira. Bereziki, bi kokapenen arteko VPN konexioa egiaztatu beharko da bigarren enpresako erabiltzaileek lehen kokapeneko zerbitzuak berriro erabil ditzaten.

**4\. Larrialdi-kudeaketa eta kanpoko kontaktuak**
--------------------------------------------------

Larrialdi bat gertatzen denean, IT arduradunak gertakaria identifikatu, haren larritasuna baloratu eta beharrezko neurriak aktibatuko ditu. Gertakariaren arabera, sistemak isolatu, sareko konexioak eten, segurtasun-kopiak babestu eta zerbitzuen berreskurapena antolatuko da.

Kanpoko laguntza behar denean, honako erakunde hauek erabiliko dira:

-   **INCIBE 017:** zibersegurtasuneko laguntza eta aholkularitza.

-   **AEPD:** datu pertsonalen segurtasun-urraketa gertatuz gero, jakinarazpen-betebeharrak betetzeko. Jakinarazpena beharrezkoa den kasuetan, gehienez 72 orduko epea hartuko da kontuan.

-   **Ertzaintza:** zibereraso edo delitu informatiko baten aurrean, salaketa eta ikerketa eskatzeko.

**5\. Planaren probak eta mantentze-lanak**
-------------------------------------------

Kontingentzia-plana ez da dokumentu estatiko bat izango. Aldian-aldian berrikusi eta probatu egingo da, benetako larrialdi batean eraginkorra dela ziurtatzeko.

Horretarako, honako probak egingo dira:

-   TrueNAS-en eta kanpoko euskarrietan gordetako segurtasun-kopien berreskurapena egiaztatzea.

-   Birtualizatutako makina birtualen babeskopiak eta Proxmox-en berreskuratze-prozedurak probatzea.

-   pfSense-ren firewall-arauak eta Suricata-ren alertak egiaztatzea.

-   Honeypot-aren isolamendua eta erregistroen bilketa aztertzea.

-   Bi kokapenen arteko VPN konexioaren funtzionamendua probatzea.

-   Domeinu-kontrolatzailearen eta sare-zerbitzuen berreskurapena simulatzea.

-   Langileei phishingaren eta segurtasun-jardunbide egokien inguruko prestakuntza ematea.

Proben emaitzak dokumentatu egingo dira, eta aurkitutako gabeziak zuzentzeko neurriak hartuko dira. Azpiegituran aldaketa esanguratsuren bat egiten den bakoitzean, kontingentzia-plana eguneratu beharko da.
