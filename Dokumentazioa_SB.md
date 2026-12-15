# 2. Erronka: SB dokumentazioa

T6 taldea. Sistema banatuak: Core enpresaren zerbitzuen jarraikortasuna.

## 1. Egoera eta beharra

Lehen erronkan Proxmox nodo bakarra genuen (`pve1`), eta enpresaren zerbitzu guztiak bertan zeuden: pfSense, Windows Server (AD, DNS, DHCP, DFS), GLPI, WordPress, intraneta, Jitsi, SFTP, honeypot-a eta bezeroak. Nodo hori erortzen bada, enpresa osoa gelditzen da: ez dago ez saio-hasierarik, ez internetik, ez webik. Hutsegite-puntu bakarra (*SPOF*) da.

Bigarren erronka honetan arazo hori konpontzeko **hiru nodoko kluster** bat muntatu dugu, makina birtualak nodo batetik bestera mugitu ahal izateko eta, nodo batek huts egiten duenean, beste batean automatikoki pizteko (erabilgarritasun handia, *HA*).

### 1.1 Oinarrizko kontzeptuak

| Kontzeptua | Zer da | Gure kasuan |
|---|---|---|
| Jarraikortasuna | Zerbitzuak etenik gabe ematen jarraitzea, osagai batek huts egiten duenean ere | Nodo bat erortzean zerbitzuak beste nodo batean berriro pizten dira |
| Erabilgarritasuna | Zerbitzua erabilgarri dagoen denboraren ehunekoa | Nodo bakarrarekin, zerbitzariaren matxura batek orduak edo egunak iraun dezake; klusterrarekin minutu batzuk |
| Erredundantzia | Osagai bera bikoiztuta edukitzea | Hiru nodo, sare-txartel bereiziak, datuak hiru nodotan (Ceph) eta NASean babeskopiak |
| Quorum-a | Klusterreko nodoen gehiengoa ados egotea | 3 nodo, 3 boto: 2 nodo bizirik daudenean klusterrak lanean jarraitzen du |
| Fencing | Erori den nodoak makinarik ez pizteko ziurtasuna | Proxmox-en HAk *watchdog*-a erabiltzen du: quorum-a galtzen duen nodoa berrabiarazi egiten da |

## 2. Hardware-soluzioa eta arrazoiak

### 2.1 Zergatik kluster bat

Aukera hauek aztertu ditugu:

| Aukera | Abantailak | Desabantailak | Erabakia |
|---|---|---|---|
| Nodo bakarra + babeskopiak | Merkea eta erraza | Matxura batean, kopia berreskuratu arte zerbitzurik gabe (orduak). Azken kopiaz geroztiko datuak galtzen dira | Ez nahikoa. Babeskopiak mantendu ditugu, baina osagarri gisa |
| Bi nodo | Hardware gutxiago | Bi nodorekin ez dago quorum-ik: bat erortzean besteak ez daki bera den bizirik dagoena edo sarea eten den (*split-brain*). Hirugarren botoa (QDevice) behar du | Baztertua |
| **Hiru nodo + Ceph + HA** | Nodo bat eror daiteke eta beste biek gehiengoa dute. Datuak hiru nodotan errepikatuta. Makinak automatikoki berpizten dira | Hardware gehiago eta sare gehiago behar dira | **Aukeratua** |

Hiru nodo dira gutxienekoa quorum-a modu seguruan mantentzeko eta Ceph-ek datu bakoitzaren hiru kopia gordetzeko (`size 3`, `min_size 2`).

### 2.2 Nodoen hardwarea

Hiru nodoak berdinak dira. Hori garrantzitsua da: makina bat edozein nodotan piztu ahal izateko, nodo guztiek CPU eta memoria nahikoa izan behar dute, eta CPU mota berdina izateak migrazioak errazten ditu.

| Ezaugarria | pve1 | pve2 | pve3 |
|---|---|---|---|
| Prozesadorea | 2 x Intel Xeon E5-2630, 2,30 GHz (24 hari) | Berdina | Berdina |
| RAM | 48 GB | 48 GB | 48 GB |
| Diskoa | 1,8 TB (`/dev/sda`) | 1,8 TB | 1,8 TB |
| Sare-txartelak | 4 (eno1–eno4) | 4 | 4 |
| Kudeaketa IPa | 192.168.71.185 | 192.168.71.190 | 192.168.71.184 |
| Proxmox VE | 8.4.0 (kernel 6.8.12-9-pve) | 8.4.0 | 8.4.0 |

Nodo berri bakoitzean Proxmox VE 8.4 instalatu dugu, bertsio bera hiruretan (bertsio desberdinekin klusterrak arazoak ematen ditu), eta harpidetzarik gabeko biltegia jarri dugu eguneratzeetarako.

![Datacenter laburpena: hiru nodoak online, quorum-a eta Ceph HEALTH_OK](Irudiak/sb2-12-datacenter-summary.jpg)

### 2.3 Beste hardware-neurri batzuk

- **Babeskopiak NASean:** OpenMediaVault NASa (192.168.10.8, RAID-arekin) klusterretik kanpo dago. Kluster osoa galduta ere, makinak NASeko kopietatik berreskura daitezke.
- **Sare-txartel bereiziak:** trafiko mota bakoitzak bere txartela du (ikus 3. atala), eta horrela trafiko batek ez du bestea oztopatzen.
- **Hobetzeko:** iturri bikoitzak eta SAI bat nodo bakoitzean, eta Ceph-erako disko bereiziak (SSDak, beroan aldagarriak). Ikus HW dokumentazioa.

## 3. Sareak

Rubrikak eta Proxmox-ek gomendatzen dutenez, **Corosync-ek eta Ceph-ek sare bereizia** dute, eta biak kudeaketa saretik eta makinen trafikotik bereizita daude:

| Sarea | Txartela | pve1 | pve2 | pve3 | Zertarako |
|---|---|---|---|---|---|
| Kudeaketa / makinak | eno4 → `vmbr0` | 192.168.71.185 | 192.168.71.190 | 192.168.71.184 | Web interfazea, SSH eta makinen kanpo-trafikoa |
| **Corosync** | eno1 | 10.10.200.1 | 10.10.200.2 | 10.10.200.3 | Klusterraren komunikazioa eta quorum-a |
| **Ceph** | eno2 | 10.10.100.1 | 10.10.100.2 | 10.10.100.3 | Ceph-en datuen errepikapena |
| Infraestruktura LANa | eno3 → `vmbr1` | NASa (192.168.10.8) | – | Kablerik gabe | pfSense-ren 192.168.10.0/24 sarea (WS_T6, GLPI, intraneta...) eta NASa |

Zergatik bereizi:

- **Corosync** latentziarekiko oso sentikorra da: paketeak berandu iristen badira, nodo bat erorita dagoela pentsa dezake eta HAk makinak alferrik mugitu. Ceph-ek, aldiz, banda-zabalera asko erabiltzen du disko bat berreskuratzean edo makina bat migratzean. Sare berean egonda, Ceph-en trafikoak Corosync ito dezake.
- **Ceph-en sarea** sare pribatu bat da (10.10.100.0/24), atebiderik gabe, eta beraz ez da ikastetxeko saretik iristen.
- `pve1`-ek zubi gehiago ditu (`vmbr1` LAN, `vmbr2` DMZ, `vmbr4` LAN), pfSense-ren barneko sareetarako. Makina horiek beste nodoetara mugitu ahal izateko, zubi berdinak sortu behar dira beste nodoetan ere. pve3-n `vmbr1` zubia sortu dugu (`eno3` portuarekin), baina oraindik ez dago pve1-ekoarekin lotuta.
- **NASa infraestrukturako sarean:** NASak sare-txartel bakarra du, eta pve1-en `eno3` portura konektatu dugu. `eno3` `vmbr1` zubiaren portu gisa gehitu dugu, eta horrela NASa 192.168.10.0/24 sarean dago (192.168.10.8, atebidea pfSense 192.168.10.254, DNSa WS_T6 192.168.10.1), WS_T6, GLPI eta beste zerbitzarien sare berean. Lehen ikastetxeko sarean zegoen (192.168.71.188), enpresaren barneko saretik kanpo.

Klusterra sortzean Corosync-en `ring0` esteka 10.10.200.0/24 sarean jarri dugu, eta Ceph instalatzean `public_network` eta `cluster_network` 10.10.100.0/24 sarean.

![pve1-en sareak: eno1 Corosync, eno2 Ceph, vmbr1 eno3-rekin (NASa)](Irudiak/sb2-14-sarea-pve1.jpg)

![pve2-ren sareak](Irudiak/sb2-15-sarea-pve2.jpg)

![pve3-ren sareak: vmbr1 eno3-rekin](Irudiak/sb2-16-sarea-pve3.jpg)
**Hobetzeko:** `vmbr2` eta `vmbr4` zubiak (eta `vmbr1` pve2-n) beste nodoetan ere sortu, eta nodoen arteko lotura fisikoa jarri, pfSense eta barneko zerbitzariak ere beste nodoetara migratu eta HAn sartu ahal izateko.

## 4. Klusterra

Klusterraren izena **core-cluster** da. `pve1`-en sortu dugu (Datacenter > Cluster > Create Cluster), Corosync-en esteka 10.10.200.1 helbidean jarrita, eta `pve2` eta `pve3` "Join Cluster" aukerarekin gehitu ditugu, bakoitza bere 10.10.200.x helbidearekin.

| Nodoa | Nodo IDa | Corosync helbidea | Botoak |
|---|---|---|---|
| pve1 | 1 | 10.10.200.1 | 1 |
| pve2 | 2 | 10.10.200.2 | 1 |
| pve3 | 3 | 10.10.200.3 | 1 |

Klusterraren egoera: hiru nodoak online eta **quorum-a OK** (3 boto, gutxienez 2 behar dira). Klusterrak konfigurazioa (`/etc/pve`) hiru nodoen artean partekatzen du, eta edozein nodoren web interfazetik kudeatzen dira hirurak.

![Klusterra: hiru nodoak, Corosync 10.10.200.0/24 sarean](Irudiak/sb2-13-klusterra.jpg)

![pvecm status (3 boto, quorum-a 2) eta ceph -s (HEALTH_OK)](Irudiak/sb2-11-pvecm-ceph-ok.jpg)

## 5. Biltegiratze partekatua

### 5.1 Ceph

Makina bat beste nodo batean pizteko, haren diskoak nodo guztiek ikusten duten biltegi batean egon behar du. Horretarako **Ceph** (Reef, 18. bertsioa) aukeratu dugu, Proxmox-en integratuta dagoelako eta ez duelako zerbitzari gehigarririk behar: nodoek beraiek gordetzen dituzte datuak, eta datu bakoitzaren hiru kopia daude, nodo bakoitzean bat. Nodo bat eroriz gero, beste biek kopia osoa dute.

### 5.1.1 Osagaiak

| Osagaia | Zer egiten du | Gure klusterrean |
|---|---|---|
| MON (monitorea) | Klusterraren mapa gordetzen du (zein OSD dauden, non dagoen datu bakoitza). Quorum-a behar du | 3: pve1 (10.10.100.1), pve2 (10.10.100.2), pve3 (10.10.100.3) |
| MGR (kudeatzailea) | Estatistikak, panela eta *autoscale*-a | Aktiboa pve3-n, ordezkoak pve1-en eta pve2-n |
| OSD | Disko bakoitzeko zerbitzua, datuak gordetzen eta errepikatzen dituena | 3: bat nodo bakoitzean |
| Pool-a | Datuak nola errepikatzen diren zehazten du | `ceph-vm` (RBD) |

Hasieran monitore bakarra genuen (pve3-n). Hori arriskutsua da: pve3 eroriz gero Ceph osoa geldituko litzateke, eta HA ere bai. Horregatik pve1-en eta pve2-n beste bi monitore sortu ditugu (`pveceph mon create`), eta orain edozein nodo eror daiteke Ceph gelditu gabe. Kudeatzaile bana ere sortu dugu (`pveceph mgr create`), ordezko gisa.

### 5.1.2 OSDak: diskoaren lekua

Nodo bakoitzak disko bakarra du (1,8 TB, HP kontrolatzailearen bolumen logiko bat), eta Ceph-ek OSDrako bere leku propioa behar du. Nodo bakoitzean modu desberdinean lortu dugu, diskoa nola zegoen banatuta:

| Nodoa | OSDa | Tamaina | Non |
|---|---|---|---|
| pve1 | osd.0 | 400 GB | `pve/ceph-osd` bolumena, `local-lvm` pool-aren barruan |
| pve2 | osd.1 | 600 GB | `pve/ceph` LVM bolumena, aurretik prestatuta |
| pve3 | osd.2 | 477 GB | `/dev/sda4` partizio berria, diskoaren amaierako leku librean |

- **pve1:** makina guztiak nodo honetan daude, eta `local-lvm` LVM-Thin pool-ak disko osoa hartzen zuen. LVM-Thin pool bat ezin da txikitu, eta berriro sortzeak makina guztiak (pfSense, AD...) geldiaraztea eskatzen zuen. Horregatik pool-aren barruan 400 GB-ko bolumen bat sortu dugu Ceph-entzat (`lvcreate -V 400G -T pve/data -n ceph-osd`). Ez dago gainesleipenik: makinen diskoak eta Ceph-ena batuta ~1045 GB dira, pool-aren 1525 GB-tik.
- **pve2:** instalatzean `pve/ceph` izeneko 600 GB-ko bolumen arrunta utzi genuen.
- **pve3:** instalatzean diskoaren azken 477 GB partizio gabe utzi genituen, eta hor `sda4` partizioa sortu dugu.

Proxmox-en web interfazeak disko osoak bakarrik eskaintzen ditu OSDak sortzeko, beraz OSDak komando-lerroan sortu ditugu, `ceph-volume` tresnarekin:

```bash
ceph auth get client.bootstrap-osd > /var/lib/ceph/bootstrap-osd/ceph.keyring
ceph-volume lvm create --data pve/ceph-osd   # pve1
ceph-volume lvm create --data pve/ceph       # pve2
ceph-volume lvm create --data /dev/sda4      # pve3
```

pve1-en, Ceph instalatu ondoren, `/etc/ceph/ceph.conf` esteka falta zen (`ceph` komandoak ez zuen konfiguraziorik aurkitzen). Konfigurazioa klusterrean partekatuta dago `/etc/pve/ceph.conf` fitxategian, eta esteka eskuz sortu dugu: `ln -s /etc/pve/ceph.conf /etc/ceph/ceph.conf`.

![osd.0 pve1-en martxan](Irudiak/sb2-01-ceph-osd0-pve1.jpg)

![Hiru OSDak, nodo bakoitzean bat](Irudiak/sb2-02-ceph-osd-tree.jpg)

### 5.1.3 Pool-a

```bash
pveceph pool create ceph-vm --size 3 --min_size 2 --application rbd --add_storages 1
ceph osd pool set ceph-vm pg_autoscale_mode on
```

- `size 3`: datu bakoitzaren hiru kopia, nodo bakoitzean bat (CRUSH arauak kopiak nodo desberdinetan jartzen ditu).
- `min_size 2`: gutxienez bi kopia daudenean onartzen ditu idazketak. Nodo bat erortzean bi kopia geratzen dira eta makinek lanean jarraitzen dute; bi nodo erortzen badira, Ceph-ek idazketak gelditzen ditu datuak ez galtzeko.
- `--add_storages`: Proxmox-en `ceph-vm` biltegia sortzen du hiru nodoetan, makinen eta edukiontzien diskoetarako.
- Pool-a 128 *placement group*-ekin sortu zen, eta Ceph-ek abisua ematen zuen (3 OSDrentzat gehiegi). *Autoscale*-a aktibatu dugu eta Ceph-ek berak 32ra jaitsi du.

Erabilgarri dagoen lekua 1,4 TiB gordina da; hiru kopia gordetzen direnez, makinentzat ~470 GiB daude benetan.

![Ceph HEALTH_OK, hiru monitore eta ceph-vm pool-a](Irudiak/sb2-04-ceph-3mon-pool.png)

### 5.2 NAS (babeskopiak)

`nas` biltegia CIFS motakoa da eta OpenMediaVault NASeko `datos` partekatzean dago (192.168.10.8, `/proxmox` azpikarpeta). Hiru nodoek ikusten dute (`shared`). Babeskopiak eta ISO irudiak gordetzeko erabiltzen dugu.

NASa 192.168.10.0/24 sarean dagoenez eta nodoak ikastetxeko sarean (192.168.71.0/24), nodoek pfSense bidez iristen dira NASera:

- **Ibilbidea nodoetan:** hiru nodoetan `192.168.10.0/24 via 192.168.71.136` ibilbidea gehitu dugu (pfSense-ren WAN helbidea), `/etc/network/interfaces` fitxategian `vmbr0`-ren `post-up` lerro batekin, nodoa berrabiaraztean ere mantentzeko.
- **pfSense:** `PROXMOX_NODOAK` aliasa sortu dugu (192.168.71.185, .190 eta .184), eta WAN interfazean arau bat: TCP `PROXMOX_NODOAK` → 192.168.10.8:445 (SMB). Ikastetxeko sareko beste inork ezin du NASera sartu; hiru nodoek bakarrik, eta SMB portura bakarrik.
- **Biltegia:** `nas` biltegiaren zerbitzaria 192.168.10.8 da orain. Proxmox-ek ez du uzten interfazetik aldatzen, eta `/etc/pve/storage.cfg` fitxategian aldatu dugu.
- **VPN bidez:** OMVren web interfazea (`http://192.168.10.8`) VPNtik ireki daiteke, VPNko "HTTP" arauak LAN sare osoa hartzen duelako.

| Biltegia | Mota | Partekatua | Edukia |
|---|---|---|---|
| local | Direktorioa | Ez | ISO, txantiloiak |
| local-lvm | LVM-Thin | Ez | Makinen diskoak (HAn ez daudenak) |
| nas | CIFS (OMV NAS) | Bai | Babeskopiak, ISOak |
| ceph-vm | Ceph RBD | Bai | HAn dauden makinen eta edukiontzien diskoak |

![Datacenter-eko biltegiak: ceph-vm eta nas partekatuak](Irudiak/sb2-17-biltegiak.jpg)

### 5.3 Babeskopiak

Datacenter mailako babeskopia lan bat dago: **egunero 14:27an**, makina guztiak, *snapshot* moduan (makinak gelditu gabe), `zstd` konpresioarekin, `nas` biltegira. Kopia bakoitzaren ondoren posta elektroniko bidezko jakinarazpena bidaltzen da. Atxikipena: **azken 3 kopiak** makina bakoitzeko (`keep-last=3`). Lehen azken 3 kopiak, eguneko 7 eta asteko 4 genituen, baina kopia oso bakoitzak ~180 GB hartzen ditu eta NASak 960 GB ditu: NASa %93ra iritsi zen. Kopia zaharrak ezabatu eta atxikipena 3 kopiara jaitsi dugu (~540 GB gehienez); orain Proxmox-ek berak ezabatzen du kopia zaharrena kopia berri bakoitzaren ondoren.

HAk eta babeskopiak gauza desberdinak konpontzen dituzte: HAk nodo baten matxura konpontzen du, baina makina baten barruan datuak ezabatzen badira edo ransomware batek zifratzen baditu, aldaketa hori Ceph-eko hiru kopietara ere errepikatzen da. Kasu horretarako NASeko kopiak behar dira.

## 6. Erabilgarritasun handia (HA)

### 6.1 Nola funtzionatzen duen

HAk Proxmox-en `ha-manager` zerbitzua erabiltzen du. Nodo bakoitzean `pve-ha-lrm` zerbitzua dago (bere nodoko makinak kudeatzen ditu), eta nodo batean `pve-ha-crm` zerbitzua *master* gisa (erabakiak hartzen ditu). Nodo batek Corosync bidez erantzuteari uzten dionean:

1. Beste nodoek quorum-a mantentzen dute (3tik 2), eta *master*-ak nodoa `dead` gisa markatzen du.
2. Nodo horretako HA baliabideak `fence` egoerara pasatzen dira. Erori den nodoak, quorum-a galtzean, bere *watchdog*-ak berrabiarazten du, eta horrela ziur dago makinak ez direla bi nodotan aldi berean martxan egongo (diskoa hondatuko luke).
3. Itxaron-denbora igarotakoan, *master*-ak baliabideak bizirik dauden nodoetan pizten ditu. Diskoak Ceph-en daudenez, beste nodoek eskuragarri dituzte.

### 6.2 Konfigurazioa

Rubrikak eskatzen duen bezala, makina birtual bat eta edukiontzi bat jarri ditugu HAn:

| Baliabidea | Mota | Diskoa | Sarea |
|---|---|---|---|
| vm:101 GLPI-Backup | Makina birtuala (KVM), 2 nukleo, 4 GB | `ceph-vm:vm-101-disk-0` (40 GB) | `vmbr0` |
| ct:102 CT102 | Edukiontzia (LXC, Debian, pribilegiorik gabe) | `ceph-vm:vm-102-disk-0` (8 GB) | `vmbr0` |

GLPI-Backup aukeratu dugu GLPIren ordezko makina delako eta ez duelako produkzioko zerbitzurik: probak egiteko ez dugu enpresaren zerbitzurik geldiarazten. Bi baliabideek `vmbr0` zubia erabiltzen dute, hiru nodoetan dagoena. pfSense eta barneko zerbitzariak ez ditugu oraingoz HAn sartu, `vmbr1`, `vmbr2` eta `vmbr4` zubiak pve1-en bakarrik daudelako: beste nodo batean piztuko lirateke, baina sarerik gabe.

Pausoak:

```bash
pct move-volume 102 rootfs ceph-vm --delete 1      # CT102 diskoa Ceph-era
qm disk move 101 scsi0 ceph-vm --delete 1           # GLPI-Backup diskoa Ceph-era
ha-manager groupadd ha-taldea --nodes pve1,pve2,pve3
ha-manager add vm:101 --state started --group ha-taldea --max_restart 2 --max_relocate 2
ha-manager add ct:102 --state started --group ha-taldea --max_restart 2 --max_relocate 2
```

- `ha-taldea` taldeak hiru nodoak ditu, lehentasunik gabe: makina edozein nodotan piztu daiteke.
- `max_restart 2`: makina bat bere nodoan huts egiten badu, bi aldiz saiatzen da berriro pizten.
- `max_relocate 2`: hori ere huts egiten badu, beste nodo batera eramaten saiatzen da, bi aldiz gehienez.

![HA egoera: quorum OK eta bi baliabideak "started"](Irudiak/sb2-05-ha-status.png)

### 6.3 Probak

#### 1. proba: migrazio bizia

Bi baliabideak pve1-etik pve2-ra eraman ditugu HAren bidez (`ha-manager migrate vm:101 pve2` eta `ha-manager relocate ct:102 pve2`).

| Baliabidea | Mota | Iraupena | Etenaldia |
|---|---|---|---|
| vm:101 | Migrazio bizia (makina piztuta) | 17 s | **36 ms** |
| ct:102 | *Relocate* (gelditu, eraman, piztu) | 3 s | Edukiontziaren berrabiaraztea |

Makina birtualak ez du itzali behar izan: diskoa Ceph-en dagoenez, memoria bakarrik kopiatu da nodo batetik bestera (628 MiB), eta etenaldia 36 milisegundokoa izan da. LXC edukiontziek ez dute migrazio bizirik onartzen, eta horregatik gelditu eta beste nodoan pizten dira.

![Migrazioa: bi baliabideak pve2-n](Irudiak/sb2-06-ha-migrazioa-pve2.png)

#### 2. proba: nodo baten erorketa

Bi baliabideak pve2-n zeudela, pve2 bat-batean itzali dugu, argia joango balitz bezala (`echo o > /proc/sysrq-trigger`: itzaltze ordenaturik gabe).

| Ordua | Gertaera |
|---|---|
| 07:57:12 | pve2 itzaltzen da. Bertan zeuden vm:101 eta ct:102 |
| 07:57:26 | Klusterrak quorum-a mantentzen du: 2 boto (pve1 eta pve3) |
| 07:58:38 | HAk pve2 `dead?` gisa markatzen du, eta baliabideak `fence` egoeran daude |
| 08:00:09 | vm:101 `started` pve3-n, ct:102 `starting` pve1-en |
| 08:01:05 | Bi baliabideak `started`: vm:101 pve3-n eta ct:102 pve1-en |

Nodoa erori zenetik **4 minutu baino gutxiagoan** bi baliabideak berriro martxan zeuden, inork ezer egin gabe. Denbora horren zatirik handiena nahita da: HAk itxaron egiten du erori den nodoa benetan itzalita dagoela ziurtatu arte (*fencing*), makina bera bi nodotan aldi berean ez pizteko.

Denbora horretan Ceph-ek lanean jarraitu du bi kopiekin (`HEALTH_WARN`, `degraded`): `min_size 2` denez, idazketak onartzen dira. Monitoreen quorum-a ere mantendu da (3tik 2).

![pve2 itzali ondoren: quorum-a 2 botorekin](Irudiak/sb2-07-ha-pve2-erorita.png)

![HAk pve2 hilda dagoela detektatzen du: fence](Irudiak/sb2-08-ha-fence.png)

![Baliabideak beste nodoetan berreskuratuta, Ceph degradatuta baina lanean](Irudiak/sb2-09-ha-berreskuratuta.png)

![Amaierako egoera: vm:101 pve3-n eta ct:102 pve1-en](Irudiak/sb2-10-ha-amaiera.png)

pve2 berriro piztean klusterrera itzultzen da, eta Ceph-ek falta diren kopiak berreskuratzen ditu `HEALTH_OK` egoerara itzuli arte. Baliabideak ez dira automatikoki pve2-ra itzultzen: taldean lehentasunik ez dagoenez, daudenean geratzen dira.

pve2 berriro piztu ondoren klusterrera itzuli da (3 boto) eta Ceph `HEALTH_OK` egoerara itzuli da (ikus 4. ataleko `pvecm status` eta `ceph -s` argazkia).

## 7. Laburpena

| Rubrikako puntua | Egoera |
|---|---|
| Nodo berrien hardwarea eta birtualizazio sistema instalatuta | Eginda: pve2 eta pve3, Proxmox VE 8.4 |
| Jarraikortasun altuko sistema (klusterra) | Eginda: core-cluster, 3 nodo, quorum-a OK |
| Sare bereiziak Ceph eta Corosync-erako | Eginda: eno1 Corosync 10.10.200.0/24, eno2 Ceph 10.10.100.0/24 |
| Biltegiratze partekatua | Eginda: Ceph, 3 MON, 3 OSD, `ceph-vm` pool-a (size 3, min_size 2). NASa babeskopietarako |
| VM bat eta edukiontzi bat HAn | Eginda: vm:101 GLPI-Backup eta ct:102 |
| HA egiaztatuta | Eginda: migrazio bizia (36 ms) eta nodo baten erorketa (4 min baino gutxiago) |
