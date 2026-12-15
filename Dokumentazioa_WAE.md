# WAE: Intraneta eta WordPress

Core-ren web zerbitzuak Proxmox-eko **pve1** nodoko bi makinatan daude: intraneta (111. MV) eta WordPress webgune publikoa (110. MV). Biak piztuta daude, eta intranetak `http://192.168.10.7`-n erantzuten du bezeroetatik (2026-12-09an W11Bez2-tik egiaztatua).

| MV | Izena | SE | CPU / RAM | Diskoa | Sarea (bridge) | IPa |
| --- | --- | --- | --- | --- | --- | --- |
| 111 | Intranet-host | Linux | 2 vCPU / 4 GB | 32 GB (SCSI) | vmbr1 (virtio) | 192.168.10.7 |
| 110 | US-Wordpress | Linux | 1 vCPU / 4 GB | 32 GB (SCSI) | vmbr2 (virtio) | Berretsi gabe |

Lotutako beste zerbitzu batzuk: GLPI (100. MV) `192.168.10.3`-n, intranetatik estekatua, eta pfSense (103. MV) suhesi gisa.

![Proxmox: pve1 nodoko makinen zerrenda](Irudiak/wae2-01-proxmox-pve1.jpg)

## Intraneta (111. MV, 192.168.10.7)

Intraneta HTML + JavaScript + PHP (PDO) aplikazio bat da, `http://192.168.10.7`-n argitaratua. Saioa hasteko, iruzkinak argitaratzeko eta kudeaketa paneletik ezabatzeko balio du. Datuetarako sarbide guztia biltegiratutako prozeduren bidez egiten da.

### Fitxategien egitura (`Intranet_final`)

| Fitxategia | Funtzioa |
| --- | --- |
| `index.html` | Saio-hasiera (*Erabiltzailea*, *Pasahitza*, *Sartu* botoia), Bootstrap 5.3.3 CDNtik |
| `home.html` | *Core Intraneta* ataria: ongietorria, iruzkin berria, iruzkinen zerrenda, *Kudeaketa* panela eta GLPIrako esteka (`http://192.168.10.3/`) |
| `js/app.js` | Logika `fetch()` bidez (jQuery gabe): login, logout, getAll, insert, deleteId; erabiltzailea `sessionStorage`-n gordetzen du |
| `PHP/login/index.php` | `CALL sp_login(:username)` eta pasahitza `password_verify`-rekin egiaztatzen du |
| `PHP/getAll/index.php` | `CALL sp_get_iruzkinak()` eta JSON itzultzen du |
| `PHP/insert/index.php` | `CALL sp_insert_iruzkina(:id_erabiltzailea, :izenburua, :mezua)` |
| `PHP/deleteId/index.php` | `CALL sp_delete_iruzkina(:id)` |

Nabigatzaileak datuak POST bidez bidaltzen ditu `param` parametroan (JSON). PHPk JSON `{msg, data}` batekin erantzuten du. Kontsultek sententzia prestatuak erabiltzen dituzte (`ATTR_EMULATE_PREPARES = false`). JavaScript-ak testua ihes egiten du (`ihes()`) pantailan jarri aurretik, XSS erasoen aurka.

### Bilakaera

1. **Lehen bertsioa** (`Intranet.zip`): jQuery 4.0.0 eta `core.css`.
2. **Azken bertsioa** (`Intranet_final.zip`): jQuery kendu eta `fetch()` erabiltzen da; iruzkinak ezabatzeko *Kudeaketa* panela eta GLPIrako esteka gehitu dira.

### Bezero batetik egindako proba (2026-12-09)

1. 109\. MVaren (W11Bez2) Proxmox kontsola ireki zen; W11Bez1 (108) itzalita zegoen.
2. Bezeroaren erabiltzailearekin hasi zen saioa Windows-en.
3. Edge-n `192.168.10.7` ireki zen.
4. Emaitza: **"Core - Intraneta"** orria kargatzen da, saio-hasierako formularioarekin. Sarea eta web zerbitzaria ondo daude. Saio-hasiera ez zen probatu.

![W11Bez2 bezeroaren kontsola Proxmox-en](Irudiak/wae2-02-w11bez2-kontsola.jpg)


![Intranetaren saio-hasiera orria bezerotik](Irudiak/wae2-03-intranet-login.png)


Oharra: noVNC kontsolaren teklatua ez dator bat Windows-ekoarekin (gaztelania). `:` eta `/` aldatzen ditu, eta karaktereak galtzen ditu azkar idaztean.

### Datu-basearekiko konexioa

`Intranet_final`-eko PHP fitxategiek XAMPPeko konfigurazioa dute oraindik:

```php
$host = 'localhost';
$db   = 'core_intranet';
$user = 'root';
$pass = '';
```

Datu-basea `core_intranet` da, 192.168.10.7 makina berean. PHPek `root` erabiltzen dute oraindik; horren ordez `intranet_web` erabiltzailea (`rol_web` rola) prestatuta dago (ikus *Datu-basea* fitxa).

### Nola erabili intraneta

1. Ireki `http://192.168.10.7` nabigatzailean.
2. Idatzi erabiltzailea eta pasahitza, eta sakatu **Sartu**.
3. Hasiera orrian (*Core Intraneta*) zure izena eta rola agertzen dira.
4. Goiko menuan: **GLPI Ticketing** (GLPIra joateko), **Kudeaketa** (iruzkinak ezabatzeko panela) eta **Irten** (saioa ixteko).
5. Iruzkin bat idazteko: bete *Izenburua* eta *Mezua*, eta sakatu **Publikatu**.
6. Iruzkin guztiak beheko zerrendan ikusten dira, egilearekin eta datarekin.

### Intranetaren orriak eta diseinua

Orri guztiek diseinu korporatibo bera dute: Core-ren berde iluna (goiko barra, izenburuak eta botoiak), atzealde argia eta txartel zuriak. Goiko menua orri guztietan dago (*GLPI Ticketing*, *Kudeaketa* eta *Irten*), eta orrien artean nabigatzeko balio du. Diseinurako Bootstrap erabiltzen da; kendu direnak jQuery eta Ajax (`$.ajax`) dira (ikus *Kanpo liburutegiak kendu*).

![Intranetaren saio-hasiera orria](Irudiak/wae2-09-intranet-login.jpg)

*Saio-hasiera: erabiltzailea eta pasahitza, Core-ren logoarekin eta koloreekin.*

![Intranetaren hasiera orria](Irudiak/wae2-10-intranet-hasiera.jpg)

*Hasiera orria: ongietorria, saioa hasi duen erabiltzailea eta goiko menua (GLPI Ticketing, Kudeaketa, Irten).*

![Iruzkin berria eta iruzkinen zerrenda](Irudiak/wae2-11-intranet-iruzkinak.jpg)

*Iruzkin berria gehitzeko formularioa eta iruzkinen zerrenda, egilearekin eta datarekin.*

![Kudeaketa panela](Irudiak/wae2-12-intranet-kudeaketa.jpg)

*Kudeaketa panela: iruzkin bakoitzak* del *botoia du ezabatzeko.*

### Iruzkinak eta kudeaketa

Iruzkinak datu-baseko `iruzkinak` taulatik datoz eta `sp_get_iruzkinak()` prozedurak ematen ditu, egilearen izenarekin. Iruzkin berria `sp_insert_iruzkina()` prozedurarekin gordetzen da, saioa hasi duen erabiltzailearen IDarekin.

*Kudeaketa* panelak iruzkin bakoitzaren ondoan **Ezabatu** botoia du, eta `sp_delete_iruzkina()` deitzen du. Orain edonork ezaba ditzake iruzkinak.

Hobeto egiteko modua:

- Ezabatzeko `sp_delete_iruzkina_admin(id_iruzkina, id_erabiltzailea)` erabili. Prozedura hau prest dago datu-basean, eta `fn_da_admin()` funtzioarekin administratzaileak bakarrik uzten du ezabatzen.
- Erabiltzailearen IDa PHP saio batetik hartu (`session_start()` eta `$_SESSION`), ez nabigatzailetik, inork ez dezan beste baten IDa bidali.
- *Kudeaketa* botoia admin rolekoei bakarrik erakutsi.

### Saio-hasiera eta pasahitzak

Pasahitzak datu-basean zifratuta daude (bcrypt, `$2y$10$...`). `login/index.php`-k `sp_login()` deitzen du eta pasahitza `password_verify()`-rekin egiaztatzen du. Saioa ondo hasten bada, hasiera orrira (`home.html`) sartzen da.

Azken aldaketa: testu argiko konparazioa kendu da, eta hash-a bakarrik onartzen da:

```php
if ($datuak && password_verify($param->password, $datuak['pasahitza_hash'])) {
```

#### Beste saio-hasiera sistema bat: LDAP

Datu-baseko erabiltzaile eta pasahitzaz gain, beste saio-hasiera sistema bat aztertu eta probatu dugu: **LDAP**, domeinuko Active Directory-aren aurka (`core.lan`, WS-T6, 192.168.10.1). Sistema honetan erabiltzaileak ez du kontu berezirik behar: bere domeinuko erabiltzailea eta pasahitza erabiltzen ditu, eta pasahitza Active Directoryk egiaztatzen du, ez aplikazioak.

GLPIn probatu dugu. GLPI eta LDAP sinkronizatu ditugu (GitHub Projects-eko #38 ataza), eta saio-hasieran *core.lan* jatorria aukeratuta domeinuko erabiltzaile batekin sartu gara. Lehen aldiz sartzean, GLPIk erabiltzailea automatikoki sortzen du Active Directoryko datuekin.

![GLPIren saio-hasiera core.lan LDAP jatorriarekin](Irudiak/szi2-15-https-glpi.jpg)


| | Datu-basea (bcrypt) | LDAP (Active Directory) |
| --- | --- | --- |
| Non daude erabiltzaileak | `core_intranet` datu-basean | Domeinuko Active Directoryn |
| Pasahitza nork egiaztatzen du | Intraneta (`password_verify()`) | Domeinu-kontrolatzaileak |
| Erabiltzaile berriak | Intranetan sortu behar dira | Domeinuan sortzen dira, ez aplikazio bakoitzean |
| Pasahitz bera aplikazio guztietan | Ez | Bai |
| Domeinu-kontrolatzailea erortzen bada | Saio-hasierak funtzionatzen du | Ezin da saioa hasi |

Intranetean datu-baseko saio-hasiera mantendu dugu, eskatzen zena hori zelako eta intraneta domeinu-kontrolatzailearen menpe ez egoteko. LDAP intranetera eramateko, `login/index.php`-n PHPko `ldap_connect()` eta `ldap_bind()` funtzioak erabiliko lirateke WS-T6 zerbitzariaren aurka, eta rola erabiltzailearen domeinuko taldetik hartuko litzateke.

### Kanpo liburutegiak kendu

jQuery kendu da (`jquery-4.0.0.min.js` eta `$.ajax`). Haren ordez nabigatzailearen `fetch()` erabiltzen da, liburutegirik gabe. Egitura berdinak mantentzen dira: datuak `param` parametroan bidaltzen dira JSON gisa, eta PHPk `{msg, data}` itzultzen du. Bootstrap CDNtik kargatzen da oraindik, diseinurako bakarrik.

![Datuen ibilbidea · 4 urrats eta erantzuna](Irudiak/wae2-04-datuen-ibilbidea.png)

Nabigatzaileak ez du datu-basea zuzenean ukitzen: app.js-k PHPri eskatzen dio, eta PHPk prozedurak bakarrik deitzen ditu.

## WordPress (110. MV)

Core-ren webgune publikoa WordPress 7.1 (es\_ES) da, euskarazko gai propio batekin: **Core v2.5** (`core-eu`), WooCommerce-rekin bateragarria. 110. MV `vmbr2` bridge-an dago, `vmbr1` barne-saretik bereizita.

### Egindako urratsak

1. **WordPress 7.1 lokalean instalatu** (XAMPP), `wordpress-7.1-es_ES.zip`-etik.
2. **Gaia garatu** iterazioka, `core-wordpress-theme.zip`-etik `core-wordpress-tema-euskera-v2.5.zip`-era (1.1etik 2.5erako bertsioak).
3. **Gunea esportatu** *All-in-One WP Migration* pluginarekin (*unlimited* bertsioa, `all-in-one-wp-migration-unlimited-main.zip`): `localhost-wordpress-20261014-102538-398.wpress` kopia (46 MB), 2026-10-14koa.
4. **Kopia 110. MVan inportatu** plugin berarekin (berretsi gabe).

### Gaiak egiten duena

| Elementua | Xehetasuna |
| --- | --- |
| Aktibatzean sortutako orriak | Hasiera (azala), Denda, Guri buruz, Kontaktua, Pribatutasun politika, Lege oharra |
| Menuak | *Menu nagusia* (Hasiera, Denda, Ekoizleak, Guri buruz, Kontaktua) eta *Oinaldeko menua* |
| Eduki motak | `productor` (Ekoizleak, dendarainoko km eremuarekin), `produktua` + `produktu_kategoria` taxonomia, `eskaera` (eskaerak), `erantzuna` (inkestaren erantzunak), `dokumentua` (fitxategidun dokumentuak) |
| Txantiloiak | Ekoizleak, Denda, Guri buruz, Kontaktua, Inkesta, Eskaera, Dokumentazioa, produktu eta ekoizle fitxak |
| Inprimakiak | Kontaktua (administratzaileari posta bidaltzen dio; nonce eta spamaren aurkako tranpa-eremua), inkesta eta eskaera |
| WooCommerce | Aktibo badago, *Denda* orria denda bihurtzen da; adibideko kategoriak eta produktuak |
| Estiloa | Core-ren koloreak (berdea `#1e4d3a`), Bricolage Grotesque eta DM Sans letra-tipoak Google Fonts-etik |

![Core-ren WordPress webgunea W11Bez2 bezerotik](Irudiak/wae2-05-wordpress-bezerotik.jpg)

### Segurtasun kopia

WordPress-en segurtasun kopiak *UpdraftPlus* pluginarekin egiten dira. Kopia bakoitzak zati hauek gordetzen ditu, bakoitza bere fitxategian: datu-basea, pluginak, gaiak, igoerak (multimedia) eta gainerako fitxategiak. Kopiak eskuz edo automatikoki egin daitezke.

Kopia egiteko:

1. WordPress-eko panelean: **Ajustes → Copias de seguridad UpdraftPlus**.
2. Sakatu **Hacer una copia de seguridad ahora**, eta markatu datu-basea eta fitxategiak sartzeko aukerak.
3. Amaitzean, kopia *Copias de seguridad existentes* zerrendan agertzen da, eta NASera bidaltzen da.

Kopiak automatizatuta daude eta NASean gordetzen dira. Programazioa *Ajustes* fitxan dago:

| Zer | Maiztasuna | Ordua | Non |
| --- | --- | --- | --- |
| Datuak (datu-basea) | Egunero | 01:49 | NAS |
| Webgunea (pluginak, gaiak, igoerak eta beste fitxategiak) | Astero | 01:49 | NAS |

Kopia berreskuratzeko:

1. WordPress-en UpdraftPlus instalatu eta aktibatu. Gune berri bat bada, ekarri kopiaren fitxategiak NAStik eta igo *Subir archivos de copia de seguridad* aukerarekin.
2. *Copias de seguridad existentes* zerrendan, sakatu kopiaren **Restaurar** botoia.
3. Aukeratu zer berreskuratu (datu-basea, pluginak, gaiak, igoerak, besteak) eta jarraitu urratsei.

#### Bigarren sistema: All-in-One WP Migration

*All-in-One WP Migration* pluginarekin ere egin daiteke kopia. Plugin honekin eraman genuen gunea XAMPPetik 110. MVra (ikus *Egindako urratsak*), eta kopia oso bat ere bada: gune osoa fitxategi bakarrean gordetzen du (`.wpress`), datu-basea, gaiak, pluginak eta multimedia barne. 2026-10-14ko kopia (`localhost-wordpress-20261014-102538-398.wpress`, 46 MB) horrela egin zen.

Kopia egiteko:

1. WordPress-eko panelean: **All-in-One WP Migration → Esportatu**.
2. Aukeratu **Fitxategia**.
3. Deskargatu sortutako `.wpress` fitxategia eta gorde zerbitzaritik kanpo (NASean).

Kopia berreskuratzeko:

1. WordPress garbi bat instalatu (edo lehendik dagoena erabili) eta plugina instalatu.
2. **All-in-One WP Migration → Inportatu** eta aukeratu `.wpress` fitxategia.
3. Onartu gainidazketa; amaitzean, saioa berriro hasi eta **Ajustes → Enlaces permanentes** gorde.

#### Bi sistemen alderaketa

| | UpdraftPlus | All-in-One WP Migration |
| --- | --- | --- |
| Kopia | Zatika (datu-basea, pluginak, gaiak, igoerak, besteak) | Fitxategi bakarra (`.wpress`) |
| Automatizazioa | Bai: datuak egunero eta webgunea astero, 01:49an | Ez: eskuz egiten da |
| Non gordetzen da | NASean, automatikoki | Eskuz deskargatu eta gorde |
| Berreskuratzea | Zati bakoitza bere aldetik berreskura daiteke | Gune osoa batera |
| Erabilera | Eguneroko babeskopiak | Gune osoa beste zerbitzari batera eramateko |

UpdraftPlus aukeratu dugu eguneroko kopietarako, automatikoa delako eta zati bat bakarrik berreskura daitekeelako. All-in-One WP Migration gune osoa beste makina batera eramateko gordetzen dugu.

## Planifikazioa eta GitHub

### GitHub Projects

Lanaren planifikazioa GitHub Projects-en egin dugu, *Planifikazioa* proiektuan: <https://github.com/users/barrerourtzi-dotcom/projects/6>. Ataza bakoitza issue bat da, eta egoera hiru zutabetan jarraitzen dugu: *Hasigabe*, *Egiten* eta *Eginda*.

25 ataza daude: 17 eginda, 4 egiten eta 4 hasi gabe (2026-12-9). Adibidez: Proxmox klusterra, pfSense, bi domeinuen arteko trust-a, GLPI eta LDAP sinkronizazioa, intranetaren garapena eta WordPress DMZn UpdraftPlus-ekin.

![GitHub Projects: Planifikazioa proiektuko atazak eta egoera](Irudiak/wae2-06-github-project.jpg)


### Intraneta GitHub-en

Intranetaren kodea `Erronka2_T6` biltegiko `Intranet` karpetan dago. Garapena **`WAE` adarrean** egin da, `main` adarretik bereizita, eta aldaketa bakoitza commit batean gorde da:

| Data | Commit-a | Aldaketa |
| --- | --- | --- |
| 2026-12-01 | `ef740ba` | Intranetaren kodea: login-a eta iruzkinak |
| 2026-12-04 | `6d79e09` | `core.css` eguneratu |
| 2026-12-11 | `51c2c76`, `94aa1f7` | Ajax gabe (jQuery kendu, `fetch()` erabili) |
| 2026-12-14 | `d53d3b9` | CSS gabe |
| 2026-12-14 | `99a1a4d` | `index.php` eguneratu |

![WAE adarreko commit-ak](Irudiak/wae2-07-wae-adarreko-commitak.jpg)


Dokumentazioa ere adarretan lantzen da: ikasgai bakoitzak bere adarra du (adibidez `WAE-dokumentazioa`, `DB-dokumentazioa`), eta aldaketak pull request baten bidez sartzen dira `main`-en. Biltegian taldeko kide bat baino gehiagok egiten dute lan.

![Biltegiko adarrak](Irudiak/wae2-08-adarrak.jpg)



