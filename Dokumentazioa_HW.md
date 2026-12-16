# Aurrekostua

T6 taldea. Prezioak 2026ko urriaren 13an begiratu ditugu, Espainiako dendetan, eta BEZa barne dute. Proxmox kluster berriaren eta lanpostu egokituaren prezioak 2026ko abenduaren 14an begiratu ditugu.

## 1. Zer erosi behar den

Hamazazpi ekipo fisiko behar dira: Windows Server-entzako zerbitzari bat, Proxmox-entzako zerbitzari bat, Ubuntu-rentzako bi zerbitzari, Proxmox klusterrerako hiru zerbitzari berri eta Windows 11 duten hamar bezero. Domeinuan 10 erabiltzaile daude, beraz bakoitzak bere ordenagailua du. Horietako batek ikusmen arazoak ditu, eta haren lanpostua egokitu egin behar da: pantaila handia, teklatu berezia eta pantaila-irakurgailua.

## 2. Hardwarea

| Ekipoa                      | Eredua                                                              | Kopurua     | Prezioa     | Guztira     |
|-----------------------------|---------------------------------------------------------------------|-------------|-------------|-------------|
| Windows Server zerbitzaria  | Dell PowerEdge T160, Xeon 6315P, 32 GB RAM, 2 TB                    | 1           | 1.974,25 €  | 1.974,25 €  |
| Proxmox zerbitzaria         | Dell PowerEdge T160, Xeon 6315P, 32 GB RAM, 2 TB                    | 1           | 1.974,25 €  | 1.974,25 €  |
| Ubuntu zerbitzaria          | Dell PowerEdge T160, Xeon 6315P, 32 GB RAM, 2 TB                    | 2           | 1.974,25 €  | 3.948,50 €  |
| Windows 11 bezeroa          | Dell Pro QCM1250, Core i5-14500T, 16 GB RAM, 512 GB SSD             | 10          | 849,00 €    | 8.490,00 €  |
| Proxmox kluster nodoa       | Dell PowerEdge T160, Xeon 6315P, 32 GB RAM, 2 TB                    | 3           | 1.974,25 €  | 5.922,75 €  |
| Pantaila, lanpostu egokitua | Samsung 32" QHD 100 Hz IPS, altuera eta biraketa doigarriak         | 1           | 264,99 €    | 264,99 €    |
| Teklatua, lanpostu egokitua | Ceratech Accuratus Monster 2, tekla eta letra handiak, horia/beltza | 1           | 73,04 €     | 73,04 €     |

Hardwarea guztira: 22.647,78 €

Zazpi zerbitzarietarako eredu bera aukeratu dugu. Begiratu ditugun zerbitzarien artean merkeena da, eta denak berdinak izanda ordezko piezak eta mantentze-lana berdinak dira guztietan. Dorre formatukoa da, enpresak ez duelako rack armairurik.

32 GB RAM nahikoa dira Windows Server-ek dituen roletarako (Active Directory, DNS, DHCP, fitxategiak eta inprimaketa) eta Proxmox-en makina birtual batzuk izateko.

Bezeroetarako ordenagailu txikiak aukeratu ditugu, bulegoko lanerako nahikoa direlako eta Windows 11 Pro instalatuta dakartelako.

Proxmox klusterrerako hiru zerbitzari berri erosiko ditugu. Hiru nodo dira quorum-a modu seguruan mantentzeko gutxienekoa: nodo bat erortzen bada, beste biek gehiengoa dute eta makina birtualak automatikoki pizten dira beste nodo batean (ikus SB dokumentazioa). Gainerako zerbitzarien eredu bera aukeratu dugu, nodo guztiak berdinak izateak makinak nodo batetik bestera mugitzea errazten duelako.

Ikusmen arazoak dituen langilearentzat 32 hazbeteko pantaila bat aukeratu dugu, testua eta ikonoak handiago ikusteko. Altuera eta biraketa doigarriak ditu, langileak bere begietara egokitu dezan. Teklatuak tekla handiak eta letra beltz handiak ditu atzealde horian, kontraste handiarekin. Ordenagailua beste bezeroen bera da (Dell Pro QCM1250), ez baitu potentzia gehiagorik behar. Teklatua QWERTY (AEB) banaketakoa da; erosi aurretik egiaztatu behar da espainiar banaketakoa dagoen.

## 3. Lizentziak

| Lizentzia                                            | Kopurua     | Prezioa                 | Guztira     |
|------------------------------------------------------|-------------|-------------------------|-------------|
| Windows Server 2025 Standard, 16 nukleo              | 1           | 1.359,63 €              | 1.359,63 €  |
| Windows Server 2025 erabiltzaile CALak, 5eko paketea | 2           | 276,59 €                | 553,18 €    |
| Windows 11 Pro                                       | 10          | Ordenagailuarekin dator | 0,00 €      |
| Proxmox VE                                           | 1           | Doakoa                  | 0,00 €      |
| Ubuntu Server                                        | 2           | Doakoa                  | 0,00 €      |
| Proxmox VE Basic harpidetza, socket 1, urtebete      | 3           | 447,70 €                | 1.343,10 €  |
| NVDA pantaila-irakurgailua                           | 1           | Doakoa                  | 0,00 €      |

Lizentziak guztira: 3.255,91 €

Windows Server Standard edizioa aukeratu dugu, Datacenter edizioa garestiagoa delako eta makina birtual asko dituzten zerbitzarientzat delako. Lizentzia zerbitzariaren nukleoen arabera erosten da eta gutxienekoa 16 nukleo da, zerbitzariak gutxiago izan arren.

CALak beharrezkoak dira zerbitzarira konektatzen den erabiltzaile bakoitzeko. Domeinuan 10 erabiltzaile ditugu, beraz 5eko bi pakete behar dira. Erabiltzaile CALak hartu ditugu eta ez gailu CALak, erabiltzaile bat ordenagailu batean baino gehiagotan sar daitekeelako.

Windows 11k Pro edizioa izan behar du, Home edizioa ezin delako domeinuan sartu.

Proxmox VE eta Ubuntu Server software librea dira eta ez dute lizentziarik behar. Proxmox zerbitzari bakarrean ordainpeko harpidetza aukerakoa da eta ez dugu sartu.

Kluster berrian, ordea, Basic harpidetza sartu dugu. Proxmox-ek prozesadore-socket bakoitzeko kobratzen du, eta zerbitzari bakoitzak prozesadore bakarra du, beraz hiru harpidetza behar dira. Klusterreko nodo guztiek maila bereko harpidetza izan behar dute. Basic-ek eguneratze egonkorren biltegia (Enterprise Repository) eta urtean 3 laguntza-txartel ematen ditu. Community merkeagoa da (120 € socket bakoitzeko), baina Proxmox-ek produkziorik gabeko inguruneetarako gomendatzen du eta ez du laguntzarik ematen. Harpidetza urtekoa da: 370 € gehi BEZa socket bakoitzeko, urtero berritu behar da.

Pantaila-irakurgailurako NVDA aukeratu dugu: software librea eta doakoa da, eta Windows 11ren Lupa eta kontraste handiko moduarekin batera erabil daiteke.

## 4. Guztira

| Atala               | Zenbatekoa     |
|---------------------|----------------|
| Hardwarea           | 22.647,78 €    |
| Lizentziak          | 3.255,91 €     |
| Guztira, BEZa barne | 25.903,69 €    |

Zenbateko horretatik 21.408,01 € oinarria da eta 4.495,68 € BEZa (%21). Proxmox harpidetzak (1.343,10 €) urtero ordaindu behar dira.

## 5. Aurrekostutik kanpo utzi duguna

Bezeroen pantailak, teklatuak eta saguak ez ditugu sartu, ikusmen arazoak dituen langilearen pantaila eta teklatua izan ezik. Sareko kableak eta switch-a ere ez.

Zerbitzari bakoitzak disko bakarra dakar. Disko hori hondatzen bada zerbitzari horretako dena galtzen da, beraz bigarren disko bat erostea eta biak ispiluan jartzea komeni da. Segurtasun-kopietarako kanpoko disko bat edo NAS bat ere beharko litzateke.

Proxmox zerbitzari bakarraren harpidetza ez dugu sartu (Community harpidetzak 120 € balio du urtean prozesadore bakoitzeko). Kluster nodoetarako sare-txartel gehigarriak (Ceph eta Corosync sare bereizietan joateko) eta Ceph-erako disko bereiziak ere ez ditugu sartu.

## 6. Inbentarioa

Aurrekostu honetako ekipo eta software guztien inbentarioa da: erosketa egin ondoren enpresak izango duena. Ekipo bakoitzak kode bat du, etiketan jartzeko eta GLPIn erregistratzeko.

### 6.1 Hardwarea

| Kodea           | Ekipoa                             | Eredua                                                    | Sistema eragilea             | IPa / sarea           | Oharrak            |
|-----------------|------------------------------------|-----------------------------------------------------------|------------------------------|-----------------------|--------------------|
| ZRB-01          | Windows Server zerbitzaria (WS_T6) | Dell PowerEdge T160                                       | Windows Server 2025 Standard | 192.168.10.1          | AD, DNS, DHCP, DFS |
| ZRB-02          | Proxmox zerbitzaria                | Dell PowerEdge T160                                       | Proxmox VE                   | —                     | Harpidetzarik gabe |
| ZRB-03          | Ubuntu zerbitzaria 1               | Dell PowerEdge T160                                       | Ubuntu Server                | —                     |                    |
| ZRB-04          | Ubuntu zerbitzaria 2               | Dell PowerEdge T160                                       | Ubuntu Server                | —                     |                    |
| ZRB-05          | Kluster nodoa (pve1)               | Dell PowerEdge T160                                       | Proxmox VE                   | 192.168.71.185        | Berria, Basic      |
| ZRB-06          | Kluster nodoa (pve2)               | Dell PowerEdge T160                                       | Proxmox VE                   | 192.168.71.190        | Berria, Basic      |
| ZRB-07          | Kluster nodoa (pve3)               | Dell PowerEdge T160                                       | Proxmox VE                   | 192.168.71.184        | Berria, Basic      |
| NAS-01          | NAS biltegia                       | Lehendik dagoena, RAID 5                                  | OpenMediaVault               | 192.168.10.8          | Babeskopiak        |
| BEZ-01 – BEZ-09 | Bezeroa (9)                        | Dell Pro QCM1250                                          | Windows 11 Pro               | DHCP, 192.168.40.0/24 | Lanpostu arrunta   |
| BEZ-10          | Bezeroa, lanpostu egokitua         | Dell Pro QCM1250, Samsung 32" pantaila, Ceratech teklatua | Windows 11 Pro               | DHCP, 192.168.40.0/24 | Ikusmen arazoak    |

### 6.2 Softwarea

| Softwarea                    | Bertsioa     | Non                     | Lizentzia                                    | Kop.     |
|------------------------------|--------------|-------------------------|----------------------------------------------|----------|
| Windows Server 2025 Standard | 2025         | ZRB-01                  | Ordainpekoa, 16 nukleo + 10 erabiltzaile CAL | 1        |
| Windows 11 Pro               | 11           | BEZ-01 – BEZ-10         | OEM, ordenagailuarekin dator                 | 10       |
| Proxmox VE                   | 8.4          | ZRB-02, ZRB-05 – ZRB-07 | Librea (AGPL); klusterrean Basic harpidetza  | 4        |
| Ubuntu Server                | 24.04 LTS    | ZRB-03, ZRB-04 eta MVak | Librea                                       | 2+       |
| pfSense CE                   | —            | MV (suebakia)           | Librea                                       | 1        |
| OpenMediaVault               | —            | NAS-01                  | Librea (GPL)                                 | 1        |
| GLPI                         | —            | MV, 192.168.10.3        | Librea (GPL)                                 | 1        |
| WordPress + UpdraftPlus      | 7.1          | MV US-Wordpress         | Librea (GPL)                                 | 1        |
| Jitsi Meet                   | —            | MV US-Jitsi             | Librea (Apache 2.0)                          | 1        |
| MariaDB                      | 10.11        | MV Intranet-host        | Librea (GPL)                                 | 1        |
| MongoDB Community            | —            | 105\. MV                | Doakoa (SSPL)                                | 1        |
| NVDA                         | —            | BEZ-10                  | Librea (GPL)                                 | 1        |

Inbentarioa GLPIn kudeatuko da: ekipo bakoitzean GLPI Agent instalatuko da, eta astero bidaliko du bere hardware eta software zerrenda zerbitzarira. Horrela aldaketak automatikoki jasotzen dira, ekipoz ekipo ibili gabe.

## 7. Arduinoa: atearen sarbide-kontrola eta sentsoreak

### 7.1 Zertarako den

Arduino Mega 2560 bat dago dendako atean. Atearen aurrean norbait dagoenean ultrasoinu-sentsoreak detektatzen du, eta langileak 4x4 teklatuan sarbide-kodea sartu behar du. Pantailak (LCD 16x2) egoera eta tenperatura eta hezetasuna erakusten ditu, eta LEDek eta buzzerrak kodea zuzena edo okerra den adierazten dute.

Horrez gain, Arduinoak 3 segundoan behin sentsoreen datuak bidaltzen ditu USB bidez ordenagailura. Ordenagailuan `arduino_a_mongodb.py` programak datuak jaso eta MongoDB-n gordetzen ditu (Core datu-basea, Sentsoreak bilduma, 192.168.71.136:27017).

### 7.2 Osagaiak eta konexioak

| Osagaia                      | Pinak                                      | Zertarako                                                          | Mota      |
|------------------------------|--------------------------------------------|--------------------------------------------------------------------|-----------|
| Arduino Mega 2560            | USB (COM5, 9600 baud)                      | Kontrolagailua; datuak ordenagailura bidaltzen ditu                | Benetakoa |
| HC-SR04 ultrasoinu-sentsorea | Trig 10, Echo 13                           | Atearen aurrean norbait dagoen detektatzen du (15 cm edo gutxiago) | Benetakoa |
| 4x4 teklatua                 | Errenkadak 9, 8, 7, 6; zutabeak 5, 4, 3, 2 | Sarbide-kodea sartzeko: \# baieztatu, \* ezabatu                   | Benetakoa |
| LCD 16x2 pantaila            | RS A1, E A2, D4–D7 A3, A4, A5, 22          | Mezuak eta tenperatura/hezetasuna erakusteko                       | Benetakoa |
| LED berdea eta gorria        | 11 eta 12                                  | Sarbidea onartua (berdea) edo ukatua (gorria)                      | Benetakoa |
| Buzzerra                     | A0                                         | Tekla, detekzio, kode zuzen eta okerraren soinuak                  | Benetakoa |

A6 pina konektatu gabe dago nahita: haren zarata elektrikoa ausazko zenbakien hazia (`randomSeed`) sortzeko erabiltzen da.

### 7.3 Neurtzen diren datuak

| Datua       | MongoDB eremua     | Tartea                                       | Iturria     |
|-------------|--------------------|----------------------------------------------|-------------|
| Tenperatura | `temperatura_c`     | 10–20 °C                                     | Simulatua   |
| Hezetasuna  | `humedad_pct`       | 85–95 %                                      | Simulatua   |
| Argia       | `luz_pct`           | 60–90 %                                      | Simulatua   |
| Soinua      | `sonido`            | 5–25 (batzuetan 60–90)                       | Simulatua   |
| Gasa        | `gas`               | 150–300 (MQ-2 sentsore baten irteera bezala) | Simulatua   |
| Mugimendua  | `movimiento`        | 0 edo 1 (PIR sentsore bat bezala)            | Simulatua   |

Sei datu hauek Arduinoak sortzen ditu ausaz, fruta eta barazki denda baten balio errealisten artean (adibidez, fruta kontserbatzeko %85–95eko hezetasuna), sentsore fisikorik ez dagoelako. MongoDB-ko dokumentu bakoitzean hori adierazten da: `simulado: true`.

### 7.4 Komunikazioa eta MongoDB

Arduinoa ordenagailura USB kable bidez konektatzen da (serie-ataka, 9600 baud). Lerro bakoitzak formatu hau du:

```
Temperatura: 15 C  |  Humedad: 90 %  |  Luz: 75 %  |  Sonido: 12  |  Gas: 230  |  Movimiento: 0
```

`arduino_a_mongodb.py` programak (Python, pyserial eta pymongo liburutegiekin) lerroak irakurtzen ditu, adierazpen erregularrekin balioak ateratzen ditu eta dokumentu bat gordetzen du MongoDB-n gailuaren izenarekin (arduino-mega-puerta) eta data/orduarekin. Formatu hori ez duten lerroak baztertu egiten dira. MongoDB-k erabiltzailea badu, erabiltzailea eta pasahitza ingurune-aldagaietan jartzen dira (`MONGO_USER`, `MONGO_PASS`), ez kodean.

### 7.5 Nola abiarazi

1. Arduinoa USB bidez konektatu eta Arduino IDEko Serial Monitor itxi (programa bakar batek erabil dezake ataka).
2. `iniciar.bat` exekutatu. Python bilatzen du eta pyserial eta pymongo instalatzen ditu lehen aldian.
3. 1 aukera: proba. Arduinoak bidaltzen duena pantailan erakusten du, MongoDB-ra konektatu gabe.
4. 2 aukera: gorde. MongoDB-ren IPa (lehenetsia 192.168.71.136) eta, behar bada, erabiltzailea eskatzen ditu, eta lerro bakoitza `Core.Sentsoreak` bilduman gordetzen du.

MongoDB Compass-en egiaztatu daiteke: Core datu-basean, Sentsoreak bilduman, 78 dokumentu zeuden 2026-12-14an.

### 7.6 Hobetzeko

Sentsore simulatuak benetakoekin ordezkatu: DHT22 (tenperatura eta hezetasuna), LDR (argia), KY-038 (soinua), MQ-2 (gasa) eta PIR (mugimendua). Kodea ez da asko aldatu behar: funtzio bakoitzak (`leerTemperaturaFalsa` eta abar) sentsorearen irakurketa itzuli behar du.

USB kablearen ordez haririk gabe bidali: ESP32 batek WiFi eta Bluetooth ditu, eta zuzenean bidal ditzake datuak zerbitzarira, ordenagailu tarteko gabe.

Sarbide-kodea programan bertan idatzita dago. Hobe litzateke EEPROMean gordetzea edo zerbitzaritik egiaztatzea, eta sarbide-saiakera bakoitza ere MongoDB-n gordetzea.

## 8. Babeskopien plana

### 8.1 Helburuak

Babeskopien planak bi galdera erantzuten ditu: zenbat datu gal ditzakegu gehienez (RPO, *Recovery Point Objective*) eta zenbat denbora behar dugu zerbitzu bat berreskuratzeko (RTO, *Recovery Time Objective*).

| Helburua | Balioa | Zergatik |
|---|---|---|
| RPO | 24 ordu | Kopiak egunero egiten dira; matxura batean gehienez azken eguneko aldaketak galtzen dira |
| RTO (makina bat) | Ordu 1 baino gutxiago | Makina oso bat NASetik berreskuratzea, kopia osoa delako (ez da kopia inkrementalik kateatu behar) |
| RTO (nodo baten matxura) | Minutu batzuk | Ez da kopiarik behar: HAk makinak beste nodo batean pizten ditu (ikus SB dokumentazioa) |

Klusterrak (Ceph eta HA) eta babeskopiek arazo desberdinak konpontzen dituzte. Ceph-ek datu bakoitzaren hiru kopia gordetzen ditu, baina makina baten barruan fitxategi bat ezabatzen bada edo ransomware batek datuak zifratzen baditu, aldaketa hori hiru kopietara errepikatzen da berehala. Kasu horietarako aurreko egun bateko kopia behar da, klusterretik kanpo gordeta.

### 8.2 Zer, noiz eta non

| Zer | Tresna | Noiz | Mota | Non | Atxikipena |
|---|---|---|---|---|---|
| Makina birtual eta edukiontzi guztiak (pfSense, WS_T6, GLPI, WordPress, intraneta, SFTP...) | Proxmox VE (`vzdump`) | Egunero, 14:27 | Osoa, *snapshot* moduan (makinak gelditu gabe), `zstd` konpresioarekin | NAS-01 (`nas` biltegia, `//192.168.10.8/datos/proxmox`) | Azken 3 kopiak makina bakoitzeko |
| Langileen fitxategiak (`LANGILEAK`, DFS) | Windows-en programatutako ataza (`robocopy /MIR`) | Egunero, 21:00 | Ispilua | WS_T6-ren `C:\Babeskopiak\LANGILEAK` | Azken egoera |
| WordPress | UpdraftPlus plugina | WordPress-en konfigurazioaren arabera | Fitxategiak eta datu-basea | Ikus WAE dokumentazioa | — |

- **Snapshot moduak** makina piztuta dagoela kopiatzen du: Proxmox-ek diskoaren argazki bat hartzen du une batean, eta argazki horretatik kopiatzen du. Langileek ez dute etenaldirik nabaritzen.
- **14:27** ordua aukeratu dugu ikastetxean makinak piztuta daudenean egiteko. Benetako enpresa batean gauez egingo genuke (adibidez 02:00etan), lan-orduetatik kanpo.
- **Atxikipena 3 kopiakoa da**: kopia oso bakoitzak ~180 GB hartzen ditu eta NASak 960 GB ditu. Hasieran 3 azken + 7 eguneko + 4 asteko kopia gordetzen genituen, eta NASa %93ra iritsi zen. Kopia zaharrak ezabatu eta `keep-last=3` jarri dugu (~540 GB gehienez); Proxmox-ek berak ezabatzen du zaharrena kopia berri bakoitzaren ondoren.
- **Jakinarazpenak**: kopia bakoitzaren ondoren Proxmox-ek posta elektroniko bat bidaltzen du emaitzarekin, kopia batek huts egiten badu berehala jakiteko.

### 8.3 Biltegia: NASa

Kopiak NAS-01 ekipoan gordetzen dira (OpenMediaVault, fisikoa), klusterretik kanpo: Proxmox-eko hiru nodoak galduta ere, kopiak NASean daude.

| Ezaugarria | Balioa |
|---|---|
| Sistema eragilea | OpenMediaVault (Debian-en oinarritua, software librea) |
| IPa | 192.168.10.8 (Infraestruktura LANa, pve1-en `eno3` portuan) |
| RAIDa | RAID 5 (disko bat hondatuz gero datuak ez dira galtzen) |
| Partekatzea | `datos` (SMB/CIFS), `/proxmox` azpikarpeta |
| Sarbidea | Proxmox-eko hiru nodoak bakarrik, TCP 445 portuan (pfSense-ko `PROXMOX_NODOAK` aliasa eta WAN araua). Web interfazea LANetik eta VPNtik |

RAIDa software bidezkoa da (Linux `mdadm`, OMVk kudeatua): `/dev/md0`, RAID 5, `clean` egoeran, hiru diskorekin. RAID 5-ean disko bakoitzaren tamaina txikienera mugatzen da kapazitatea, eta disko baten tamaina paritaterako erabiltzen da: 3 x 465,76 GiB → **931,27 GiB** erabilgarri. Disko bat hondatuz gero, beste biekin datuak berreraikitzen dira.

| Diskoa | Eredua | Tamaina | RAIDean |
|---|---|---|---|
| `/dev/sda` | Seagate ST1000DM003 | 931,51 GiB | Bai |
| `/dev/sdb` | WD WD5000AZLX | 465,76 GiB | Ez (sistema) |
| `/dev/sdc` | Samsung HD502HJ | 465,76 GiB | Bai |
| `/dev/sdd` | Seagate ST1000DM003 | 931,51 GiB | Bai |

Hobetzeko: `sdc` 1 TB-ko disko batekin ordezkatzean, RAIDa hazi daiteke (~1,8 TiB), diskoen tamaina berdinduta.

![OMV: RAID 5 (/dev/md0, clean, 3 disko)](Irudiak/hw2-02-nas-raid5.jpg)

![OMV: NASeko diskoak](Irudiak/hw2-03-nas-diskoak.jpg)

![OMV: fitxategi-sistema (EXT4, md0)](Irudiak/hw2-04-nas-fitxategi-sistema.jpg)

### 8.4 Softwarea

Erabilitako software guztia librea da, WS_T6-ko `robocopy` izan ezik (Windows-ekin batera dator, lizentzia gehigarririk gabe):

| Softwarea | Lizentzia | Zertarako |
|---|---|---|
| Proxmox VE (`vzdump`) | AGPLv3 | Makina birtualen eta edukiontzien kopiak eta berreskuratzea |
| OpenMediaVault | GPLv3 | NASa (RAIDa, partekatzeak) |
| UpdraftPlus | GPL | WordPress-en kopiak |
| `robocopy` | Windows-en barnean | Fitxategien ispilua WS_T6-n |

### 8.5 3-2-1 araua eta hobekuntzak

Babeskopien 3-2-1 arauak hau dio: datuen **3 kopia**, **2 euskarri** desberdinetan, eta **1 enpresatik kanpo**.

| Araua | Gure egoera |
|---|---|
| 3 kopia | Bai: jatorrizko datuak (Ceph, 3 erreplika) + NASeko kopiak |
| 2 euskarri | Bai: nodoen diskoak eta NASeko RAIDa |
| 1 kanpoan | **Ez**: NASa zerbitzarien gela berean dago. Sute edo lapurreta batean dena galduko litzateke |

Hobekuntza proposamenak:

1. **Kanpoko kopia**: NASeko `proxmox` karpeta astean behin beste kokapen batera kopiatzea (adibidez beste egoitza bateko bigarren NAS batera edo hodeiko biltegi batera, `rclone` tresnarekin eta zifratuta).
2. **Proxmox Backup Server**: kopia inkrementalak eta deduplikazioa egiten ditu. Kopia osoen ordez aldaketak bakarrik gordetzen direnez, leku berean askoz kopia gehiago gorde litezke (adibidez 14 egun).
3. **LANGILEAK NASera**: WS_T6-ko `robocopy` ataza NASera kopiatzeko aldatzea, zerbitzari beraren diskoan gorde beharrean (orain zerbitzaria hondatuz gero kopia ere galtzen da).

### 8.6 Berreskuratzeko prozedura

Makina birtual bat NASeko kopia batetik berreskuratzeko:

1. Proxmox-en: **Datacenter → nodoa → `nas` biltegia → Backups**.
2. Makinaren kopia aukeratu (data eta ordua) eta **Restore** sakatu.
3. Helburuko biltegia aukeratu (`ceph-vm` makina HAn jarraitzeko, edo `local-lvm`) eta VMIDa. Jatorrizko makina oraindik badago eta biak batera piztu behar badira, VMID berri bat erabili eta sare-txartela deskonektatuta piztu (IP bera ez errepikatzeko).
4. Makina piztu eta zerbitzua egiaztatu.

Komando bidez:

```bash
# Makina birtual bat berreskuratu (VMID berriarekin, ceph-vm biltegian)
qmrestore /mnt/pve/nas/dump/vzdump-qemu-101-<data>.vma.zst 901 --storage ceph-vm --unique 1
# Edukiontzi bat berreskuratu
pct restore 902 /mnt/pve/nas/dump/vzdump-lxc-102-<data>.tar.zst --storage ceph-vm --unique 1
```

`--unique 1` aukerak MAC helbide berriak sortzen ditu, jatorrizko makinarekin gatazkarik ez izateko.

**Berreskuratze-proba (2026-12-16):** GLPI-Backup makinaren (101) azken kopia (`vzdump-qemu-101-2026_12_15-14_27_01.vma.zst`) VMID 901 berri batean berreskuratu dugu, `ceph-vm` biltegian, pve2 nodoan, `--unique` aukerarekin.

| Neurria | Emaitza |
|---|---|
| Diskoaren tamaina | 40 GB (kopian 3 GB, `zstd` eta disko hutsaren zatiak konprimituta: %86 hutsik) |
| Iraupena | **83 segundo** (08:06:58 – 08:08:21) |
| Emaitza | `TASK OK`. Makina piztu da eta Ubuntu eta MariaDB abiarazi dira |
| Sarea | Sare-txartela deskonektatuta (`link_down=1`) piztu dugu, jatorrizko makinarekin IP gatazkarik ez izateko |

Proba egiaztatu ondoren 901 makina ezabatu dugu. RTO helburua (ordu 1 baino gutxiago) betetzen da sobera.

![Berreskuratutako makina (901) pve2-n, ceph-vm biltegian](Irudiak/hw2-06-berreskuratze-vm901.jpg)

![Berreskuratutako makinaren abioa](Irudiak/hw2-07-berreskuratze-abioa.jpg)

### 8.7 Jarraipena

| Zer | Noiz | Nork |
|---|---|---|
| Kopien jakinarazpen-mezuak irakurri | Egunero | IKT arduraduna |
| NASeko lekua eta RAIDaren egoera egiaztatu (OMV panela) | Astean behin | IKT arduraduna |
| Berreskuratze-proba bat (makina bat VMID berri batean) | Hilean behin | IKT arduraduna |
| Plana berrikusi (makina berriak, tamainak, atxikipena) | Urtean behin edo azpiegitura aldatzean | IKT taldea |

Probatu gabeko kopia batek ez du ezer bermatzen: horregatik hilean behin berreskuratze-proba bat egitea planaren parte da.

## 9. Beroan konekta daitezkeen gailuak (hot-swap)

### 9.1 Zer diren

Beroan konekta daitezkeen gailuak (*hot-swap* edo *hot-plug*) zerbitzaria piztuta dagoela atera eta sar daitezke, zerbitzua gelditu gabe. Jarraikortasunerako garrantzitsuak dira: osagai bat hondatzen denean, ordezkoa jartzeko ez da zerbitzaria itzali behar.

| Gailua | Nola funtzionatzen du | Zer behar du |
|---|---|---|
| **Diskoak** (*hot-plug* bahiak) | Diskoak aurrealdeko erretiluetan (*caddy*) daude, eta atzeko plaka (*backplane*) batera konektatzen dira, kablerik gabe | Hot-plug onartzen duen RAID kontrolatzaile bat (Dell-en PERC H755, adibidez). RAIDarekin, disko bat hondatzean beste diskoek jarraitzen dute, eta berria jartzean kontrolatzaileak automatikoki berreraikitzen du RAIDa |
| **Elikadura-iturriak** (erredundanteak) | Zerbitzariak bi iturri ditu, bakoitza bere korronte-hartunera konektatuta. Bat hondatzen bada, besteak zerbitzari osoa elikatzen du | Iturri bakoitza zerbitzari osoa elikatzeko gai izatea, eta ahal bada korronte-lerro desberdinetara konektatzea |
| **SAI** (UPS) | Bateriak dituen gailua, argia joaten denean zerbitzariak elikatzen dituena. Bateria aldatzeko ere ez da gailua itzali behar | Zerbitzariak ordenan itzaltzeko softwarea (NUT edo PowerChute), bateria agortu aurretik |

Klusterrak dagoeneko softwarez babesten ditu nodoen matxurak (HA eta Ceph, ikus SB dokumentazioa). Beroan konekta daitezkeen gailuek beste maila bat gehitzen dute: disko edo iturri bat hondatzean nodoa ez da erortzen, eta, beraz, makinak ez dira mugitu behar.

### 9.2 Aurrekostuko zerbitzariak

2. ataleko aurrekostuan zazpi zerbitzariak Dell PowerEdge T160 dira. Eredu horrek ez du beroan konekta daitekeen gailurik:

| Ezaugarria | Dell PowerEdge T160 |
|---|---|
| Diskoak | Kablez konektatuak (PERC S160 kontrolatzailea), ez *hot-plug* |
| Elikadura-iturria | Bakarra, kablez konektatua (300 W edo 500 W), ez erredundantea |
| Hot-plug bakarra | Aukerako BOSS-N1 txartela (abioko bi M.2 disko, atzealdetik) |

Horrek esan nahi du disko edo iturri bat hondatzean zerbitzaria itzali behar dela konpontzeko. Proxmox klusterreko nodoetan, HAk makinak beste nodo batera eramaten ditu bitartean, baina Windows Server eta Ubuntu zerbitzarietan zerbitzua gelditu egiten da.

### 9.3 Proposamena eta aurrekontua

Bi aukera aztertu ditugu:

**A aukera: SAIa (ezinbestekoa).** Edozein kasutan, argi-eten batek zerbitzari guztiak batera itzaliko lituzke, eta Ceph-ek eta datu-baseek ez dute bat-bateko itzaltzerik ondo jasaten. SAI batek minutu batzuk ematen ditu zerbitzariak ordenan itzaltzeko.

| Elementua | Eredua | Kopurua | Prezioa | Guztira |
|---|---|---|---|---|
| SAI, dorrea | APC Smart-UPS C SMC1500IC, 1500 VA / 900 W, LCD, SmartConnect | 1 | 829,00 € | 829,00 € |

Dorre formatukoa aukeratu dugu, enpresak ez duelako rack armairurik (2. atala).

**B aukera: klusterreko nodoak hot-plug-ekin.** Klusterreko hiru nodoetarako (ZRB-05 – ZRB-07) T160-aren ordez Dell PowerEdge T360 erostea: diskoak aurrealdeko *hot-plug* bahietan ditu (PERC H755 kontrolatzailea) eta bigarren iturri erredundantea onartzen du.

| Elementua | Eredua | Kopurua | Prezioa | Guztira |
|---|---|---|---|---|
| Kluster nodoa | Dell PowerEdge T360, Xeon 6325P, 32 GB RAM, 480 GB SSD hot-plug, PERC H755 | 3 | 5.664,63 € | 16.993,89 € |
| T160-ak kenduta (2. atala) | Dell PowerEdge T160 | −3 | 1.974,25 € | −5.922,75 € |
| Bigarren iturria | Dell 700 W *hot-plug*, Titanium | 3 | ~380,00 € | ~1.140,00 € |
| Ceph-erako diskoa | Samsung PM893 960 GB SATA, datu-zentrokoa | 3 | 757,40 € | 2.272,20 € |
| **Gehigarria, BEZa barne** | | | | **~14.483,34 €** |

- Iturriaren prezioa erreferentzia da (Dell Kanada, 551,68 CAD); Dell-i aurrekontua eskatu behar zaio T360-rako pieza zehatzarekin.
- **SSD datu-zentrokoak** aukeratu ditugu Ceph-erako, eta ez kontsumokoak: idazketa gehiago jasaten dituzte (Ceph-ek asko idazten du) eta argia joatean datuak babesteko kondentsadoreak dituzte (*power loss protection*). 5. atalean esaten den bezala, Ceph-erako disko bereiziak ez zeuden aurrekostuan.

**Gomendioa:** A aukera berehala egitea, merkea delako eta zerbitzari guztiak babesten dituelako. B aukerak nodo bakoitza ~2,9 aldiz garestitzen du; klusterreko HAk nodo baten matxura dagoeneko konpontzen duenez, B aukera klusterra handitzean edo T160-ak berritzean egitea proposatzen dugu.

### 9.4 Inplementazio plana

Pauso guztiak lan-orduetatik kanpo egingo lirateke, eta bat bakarrik aldi berean, beti klusterrak quorum-a eta Ceph-ek `HEALTH_OK` egoera dituela egiaztatuta.

| Fasea | Zer | Nola | Etenaldia |
|---|---|---|---|
| 1. SAIa | SAIa kokatu eta bete arte kargatu. Zerbitzariak banan-banan konektatu: klusterreko nodo bakoitzaren makinak beste nodoetara migratu, nodoa itzali, SAIra konektatu eta piztu. WS_T6 eta Ubuntu zerbitzariak lan-orduetatik kanpo | Proxmox (migrazio bizia), HA | Klusterrean ez; beste zerbitzarietan minutu batzuk |
| 2. SAIaren softwarea | SAIa USB bidez nodo batera konektatu eta NUT (*Network UPS Tools*) instalatu; beste zerbitzariak eta NASa NUT bezero gisa. Bateria %30era jaistean zerbitzariak ordenan itzaltzen dira | `apt install nut` | Ez |
| 3. Proba | SAIaren argia kendu: NUT-ek abisua eman eta zerbitzariak ordenan itzali behar ditu | — | Proba egunean |
| 4. Nodo berriak (B aukera) | T360 bat klusterrera gehitu, makinak hara migratu eta T160 zaharra klusterretik atera (`pvecm delnode`). Nodoz nodo, hiru aldiz | Proxmox, Ceph (`pveceph osd create`) | Ez |
| 5. Iturriak eta diskoak (B aukera) | Bigarren iturria beroan sartu eta beste korronte-lerro batera konektatu. Ceph-erako SSDa bahi batean beroan sartu eta OSD gisa gehitu | iDRAC, Proxmox | Ez (*hot-plug*) |
| 6. Probak (B aukera) | Nodo baten iturri bat deskonektatu (nodoak jarraitu behar du) eta disko bat atera eta sartu (Ceph-ek berreskuratu behar du) | — | Ez |

Plan honekin klusterrak ez du inoiz zerbitzurik gelditzen: nodo bat itzali behar denean, haren makinak beste nodoetara migratzen dira lehenago.

## 10. Inbentario automatikoa (GLPI Agent)

6. ataleko inbentarioa GLPIn kudeatzen da. Ekipoz ekipo ibili gabe datuak eguneratuta izateko, **GLPI Agent** instalatu dugu: ekipo bakoitzak bere hardware eta software zerrenda bidaltzen dio GLPI zerbitzariari (`https://glpi.core.eus/front/inventory.php`) sare bidez, **astean behin**.

### 10.1 GLPI zerbitzaria

GLPIren inbentario natiboa aktibatuta dago (**Administrazioa → Inbentarioa**), eta inbentarioaren maiztasuna **168 ordu** da (astebete): agente batek astebete baino gehiago ematen badu inbentariorik bidali gabe, GLPIk ekipoa eguneratu gabe dagoela ikusten du.

![GLPI: inbentarioa aktibatuta, maiztasuna 168 ordu](Irudiak/hw2-01-glpi-inbentarioa-konfig.jpg)

### 10.2 Windows ekipoetan banatzea: GPOa

Windows ekipoetan agentea **GPO** baten bidez banatzen da, eskuz instalatu gabe:

| Elementua | Balioa |
|---|---|
| GPOa | `GLPI Agent`, domeinuaren erroari lotua (`DC=core,DC=lan`): ekipo guztiei aplikatzen zaie |
| Instalatzailea | `\\core.lan\SYSVOL\core.lan\scripts\glpi\glpi-agent.msi` (GLPI Agent 1.22, GitHub-eko azken bertsioa) |
| Abioko script-a | `glpi-agent.cmd` (Ordenagailuaren konfigurazioa → Script-ak → Abioa) |

Script-ak bi gauza egiten ditu ekipoa pizten den bakoitzean:

1. Agentea instalatuta ez badago, MSIa isilean instalatzen du (`SERVER=https://glpi.core.eus/front/inventory.php`, `RUNNOW=1`: instalatu bezain laster lehen inbentarioa bidaltzen du).
2. **"GLPI inbentarioa"** ataza programatua sortzen du: **astelehenero 10:00etan**, SYSTEM kontuarekin, `glpi-agent.bat` exekutatzen du eta inbentarioa GLPIra bidaltzen du.

GPOa eta script-a [`szi-aplikatu.sh`](scripts/szi-aplikatu.sh) script-arekin sortu ditugu (`ws` modua, WinRM bidez WS_T6-n), eta WS_T6-n bertan exekutatu dugu berehala.

![GLPI Agent GPOa sortuta eta WS_T6-n instalatuta](Irudiak/hw2-05-glpi-agent-gpo.jpg)

### 10.3 Emaitza

| Ekipoa | Nola instalatu da | Emaitza (2026-12-16) |
|---|---|---|
| WS_T6 (ZRB-01) | Script-a zerbitzarian bertan exekutatuta | Agentea instalatuta (07:05) eta **inbentarioa GLPIn**: sistema eragilea, 24 osagai, 34 programa, 3 bolumen eta sare-portua, "GLPI Native Inventory" iturriarekin |
| W11Bez2 (BEZ-02) | **GPOa**, ekipoa berrabiaraztean, inork ezer egin gabe | Agentea instalatuta (07:15) eta **inbentarioa GLPIn** (07:17) |
| W11Bez1 (BEZ-01) | GPOa | Hurrengo abioan (GPO berri baten abioko script-ak bi berrabiarazte behar izan ditzake Windows 11n) |

Windows 11n GPO berri baten abioko script-ak lehen berrabiaraztean GPOa deskargatzen du eta hurrengoan exekutatzen du ("fast logon optimization"). Horregatik bezeroak bi aldiz berrabiarazi ditugu Proxmox-etik.

![GLPI: agenteak eta haien ekipoak (WS_T6 eta W11Bez2)](Irudiak/hw2-08-glpi-agenteak.jpg)

![GLPI: WS_T6 automatikoki inbentariatuta](Irudiak/hw2-09-glpi-ws-t6-inbentarioa.jpg)

Hemendik aurrera ekipo bakoitzak astelehenero bidaltzen du bere inbentarioa, eta domeinura sartzen den ekipo berri batek automatikoki instalatzen du agentea lehen abioetan.

## 11. Prezioen iturriak

- Zerbitzariak: <https://www.pccomponentes.com/servidor-dell-poweredge-t160-intel-xeon-6315p-32gb-2tb-torre-no-os>
- Bezeroak: <https://www.pccomponentes.com/categorias/mini-pcs>
- Windows Server 2025 Standard: <https://www.senetic.es/product/DG7GMGF0PWHC-0003>
- Erabiltzaile CALak: <https://www.europeanpc.es/microsoft-windows-server-2025-cals-user-pack-5-unidades-370413>
- Proxmox VE harpidetzak: <https://proxmox.com/en/proxmox-ve/pricing>
- Pantaila: <https://www.pccomponentes.com/monitores-pc/31-5-pulgadas/32-pulgadas/acer/dell/hp/lg/samsung?page=2>
- Teklatua: <https://es.rs-online.com/web/p/teclados/2842845>
- NVDA: <https://www.nvaccess.org/>
- SAIa: <https://es.rs-online.com/web/p/sistemas-de-alimentacion-ininterrumpida/2010844>
- Dell PowerEdge T360: <https://www.pccomponentes.com/servidor-dell-poweredge-t360-intel-xeon-6325p-32gb-480gb-ssd-torre-no-os>
- Dell 700 W iturria (erreferentzia): <https://www.dell.com/en-ca/shop/p/apd/450-amih/>
- Samsung PM893 960 GB: <https://arvutitark.ee/en/network-devices/server-accessories/ssd-sata25-960gb-pm893-tlcmz7l3960hcjr-00a07-samsung-1111188>
- Dell PowerEdge T160 (diskoak eta iturria): <https://www.storagereview.com/review/dell-poweredge-t160-server-review>