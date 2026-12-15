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
| NAS-01          | NAS biltegia                       | Lehendik dagoena, RAID 5                                  | OpenMediaVault               | 192.168.71.188        | Babeskopiak        |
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

## 8. Prezioen iturriak

- Zerbitzariak: <https://www.pccomponentes.com/servidor-dell-poweredge-t160-intel-xeon-6315p-32gb-2tb-torre-no-os>
- Bezeroak: <https://www.pccomponentes.com/categorias/mini-pcs>
- Windows Server 2025 Standard: <https://www.senetic.es/product/DG7GMGF0PWHC-0003>
- Erabiltzaile CALak: <https://www.europeanpc.es/microsoft-windows-server-2025-cals-user-pack-5-unidades-370413>
- Proxmox VE harpidetzak: <https://proxmox.com/en/proxmox-ve/pricing>
- Pantaila: <https://www.pccomponentes.com/monitores-pc/31-5-pulgadas/32-pulgadas/acer/dell/hp/lg/samsung?page=2>
- Teklatua: <https://es.rs-online.com/web/p/teclados/2842845>
- NVDA: <https://www.nvaccess.org/>
