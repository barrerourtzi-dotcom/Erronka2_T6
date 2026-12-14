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

<!-- EGITEKO: argazkia (Datacenter > Summary, hiru nodoak online). -->

### 2.3 Beste hardware-neurri batzuk

- **Babeskopiak NASean:** OpenMediaVault NASa (192.168.71.188, RAID-arekin) klusterretik kanpo dago. Kluster osoa galduta ere, makinak NASeko kopietatik berreskura daitezke.
- **Sare-txartel bereiziak:** trafiko mota bakoitzak bere txartela du (ikus 3. atala), eta horrela trafiko batek ez du bestea oztopatzen.
- **Hobetzeko:** iturri bikoitzak eta SAI bat nodo bakoitzean, eta Ceph-erako disko bereiziak (SSDak, beroan aldagarriak). Ikus HW dokumentazioa.

## 3. Sareak

Rubrikak eta Proxmox-ek gomendatzen dutenez, **Corosync-ek eta Ceph-ek sare bereizia** dute, eta biak kudeaketa saretik eta makinen trafikotik bereizita daude:

| Sarea | Txartela | pve1 | pve2 | pve3 | Zertarako |
|---|---|---|---|---|---|
| Kudeaketa / makinak | eno4 → `vmbr0` | 192.168.71.185 | 192.168.71.190 | 192.168.71.184 | Web interfazea, SSH eta makinen kanpo-trafikoa |
| **Corosync** | eno1 | 10.10.200.1 | 10.10.200.2 | 10.10.200.3 | Klusterraren komunikazioa eta quorum-a |
| **Ceph** | eno2 | 10.10.100.1 | 10.10.100.2 | 10.10.100.3 | Ceph-en datuen errepikapena |
| (erabili gabe) | eno3 | – | – | – | Erreserba |

Zergatik bereizi:

- **Corosync** latentziarekiko oso sentikorra da: paketeak berandu iristen badira, nodo bat erorita dagoela pentsa dezake eta HAk makinak alferrik mugitu. Ceph-ek, aldiz, banda-zabalera asko erabiltzen du disko bat berreskuratzean edo makina bat migratzean. Sare berean egonda, Ceph-en trafikoak Corosync ito dezake.
- **Ceph-en sareak** IPrik gabeko sare pribatu bat da (10.10.100.0/24), atebiderik gabe, eta beraz ez da ikastetxeko saretik iristen.
- `pve1`-ek zubi gehiago ditu (`vmbr1` LAN, `vmbr2` DMZ, `vmbr4` LAN), pfSense-ren barneko sareetarako. Makina horiek beste nodoetara mugitu ahal izateko, zubi berdinak sortu behar dira beste nodoetan ere.

Klusterra sortzean Corosync-en `ring0` esteka 10.10.200.0/24 sarean jarri dugu, eta Ceph instalatzean `public_network` eta `cluster_network` 10.10.100.0/24 sarean.

<!-- EGITEKO: argazkiak (nodo bakoitzaren System > Network, eno1 Corosync eta eno2 Ceph). -->
<!-- EGITEKO: vmbr1, vmbr2 eta vmbr4 zubiak pve2 eta pve3 nodoetan ere sortu, pfSense eta zerbitzariak migratu ahal izateko. -->

## 4. Klusterra

Klusterraren izena **core-cluster** da. `pve1`-en sortu dugu (Datacenter > Cluster > Create Cluster), Corosync-en esteka 10.10.200.1 helbidean jarrita, eta `pve2` eta `pve3` "Join Cluster" aukerarekin gehitu ditugu, bakoitza bere 10.10.200.x helbidearekin.

| Nodoa | Nodo IDa | Corosync helbidea | Botoak |
|---|---|---|---|
| pve1 | 1 | 10.10.200.1 | 1 |
| pve2 | 2 | 10.10.200.2 | 1 |
| pve3 | 3 | 10.10.200.3 | 1 |

Klusterraren egoera: hiru nodoak online eta **quorum-a OK** (3 boto, gutxienez 2 behar dira). Klusterrak konfigurazioa (`/etc/pve`) hiru nodoen artean partekatzen du, eta edozein nodoren web interfazetik kudeatzen dira hirurak.

<!-- EGITEKO: argazkia (Datacenter > Cluster, hiru nodoak). Komandoa: pvecm status. -->

## 5. Biltegiratze partekatua

### 5.1 Ceph

Makina bat beste nodo batean pizteko, haren diskoak nodo guztiek ikusten duten biltegi batean egon behar du. Horretarako **Ceph** (Reef, 18. bertsioa) aukeratu dugu, Proxmox-en integratuta dagoelako eta ez duelako zerbitzari gehigarririk behar: nodoek beraiek gordetzen dituzte datuak, eta datu bakoitzaren hiru kopia daude, nodo bakoitzean bat. Nodo bat eroriz gero, beste biek kopia osoa dute.

Ceph-en osagaiak:

| Osagaia | Zer egiten du | Egoera |
|---|---|---|
| MON (monitorea) | Klusterraren mapa gordetzen du. Hiru behar dira quorum-erako | pve3-n sortuta (10.10.100.3) |
| MGR (kudeatzailea) | Estatistikak eta panela | Aktibo |
| OSD | Disko bakoitzeko zerbitzua, datuak gordetzen dituena | **Oraindik ez** |
| Pool-a eta RBD biltegia | Makinen diskoak gordetzeko | **Oraindik ez** |

Arazo bat dugu: nodo bakoitzak disko bakarra du (1,8 TB), eta osorik Proxmox-ek eta `local-lvm` biltegiak hartzen dute. Ceph-ek OSD bakoitzerako disko oso bat (edo LVM bolumen arrunt bat) behar du, beraz ezin izan dugu OSDrik sortu.

<!-- EGITEKO: nodo bakoitzean disko bat gehitu (adibidez /dev/sdb), Ceph > OSD > Create OSD hiru nodoetan, MON bat gehiago pve1 eta pve2-n, pool-a sortu (size 3, min_size 2) "Add as Storage" aukerarekin, eta argazkiak (Ceph > Status HEALTH_OK). -->

### 5.2 NAS (babeskopiak)

`nas` biltegia CIFS motakoa da eta OpenMediaVault NASeko `datos` partekatzean dago (192.168.71.188, `/proxmox` azpikarpeta). Hiru nodoek ikusten dute (`shared`). Babeskopiak eta ISO irudiak gordetzeko erabiltzen dugu.

| Biltegia | Mota | Partekatua | Edukia |
|---|---|---|---|
| local | Direktorioa | Ez | ISO, txantiloiak |
| local-lvm | LVM-Thin | Ez | Makinen diskoak (orain) |
| nas | CIFS (OMV NAS) | Bai | Babeskopiak, ISOak |
| ceph (RBD) | Ceph | Bai | Makinen diskoak (HArako) |

### 5.3 Babeskopiak

Datacenter mailako babeskopia lan bat dago: **egunero 14:27an**, makina guztiak, *snapshot* moduan (makinak gelditu gabe), `zstd` konpresioarekin, `nas` biltegira. Kopia bakoitzaren ondoren posta elektroniko bidezko jakinarazpena bidaltzen da. Atxikipena: azken 3 kopiak, eguneko 7 eta asteko 4.

HAk eta babeskopiak gauza desberdinak konpontzen dituzte: HAk nodo baten matxura konpontzen du, baina makina baten barruan datuak ezabatzen badira edo ransomware batek zifratzen baditu, aldaketa hori Ceph-eko hiru kopietara ere errepikatzen da. Kasu horretarako NASeko kopiak behar dira.

## 6. Erabilgarritasun handia (HA)

### 6.1 Konfigurazioa

HAk Proxmox-en `ha-manager` zerbitzua erabiltzen du. Baliabide bat (makina edo edukiontzi bat) HAn sartzen denean, haren nodoa quorum-etik kanpo geratzen bada, beste nodo batek hartzen du eta bertan pizten du.

Rubrikak eskatzen duen bezala, makina birtual bat eta edukiontzi bat jarriko ditugu HAn:

| Baliabidea | Mota | Zergatik | Egoera |
|---|---|---|---|
| <!-- EGITEKO: VM izena --> | Makina birtuala (KVM) | <!-- EGITEKO --> | <!-- EGITEKO --> |
| CT102 | Edukiontzia (LXC) | Lehen erronkan sortutako Debian edukiontzia | <!-- EGITEKO --> |

<!-- EGITEKO: diskoak Ceph-era mugitu (Hardware > Disk Action > Move Storage), HA taldea sortu (Datacenter > HA > Groups, pve1/pve2/pve3) eta baliabideak gehitu (Datacenter > HA > Add, state "started"). Argazkia: HA panela. -->

### 6.2 Probak

<!-- EGITEKO: probak eta argazkiak:
1. Migrazio bizia: VMa pve1-etik pve2-ra (Migrate, online) eta ping-a ez da eteten.
2. HA: VMa eta CT102 dauden nodoa itzali (edo eno1 deskonektatu) eta ikusi beste nodo batean pizten direla (HA panela: "fence" → "started").
3. Quorum-a: nodo bat itzalita, pvecm status-ek "Quorate: Yes" erakusten du (2/3).
4. Nodoa berriro piztean, klusterrera itzultzen da. -->

## 7. Laburpena

| Rubrikako puntua | Egoera |
|---|---|
| Nodo berrien hardwarea eta birtualizazio sistema instalatuta | Eginda: pve2 eta pve3, Proxmox VE 8.4 |
| Jarraikortasun altuko sistema (klusterra) | Eginda: core-cluster, 3 nodo, quorum-a OK |
| Sare bereiziak Ceph eta Corosync-erako | Eginda: eno1 Corosync 10.10.200.0/24, eno2 Ceph 10.10.100.0/24 |
| Biltegiratze partekatua | Erdizka: Ceph instalatuta (MON, MGR), OSDak falta. NAS partekatua babeskopietarako |
| VM bat eta edukiontzi bat HAn | Egiteko |
| HA egiaztatuta | Egiteko |
