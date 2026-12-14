# Datu-basea

Core-k bi datu-base ditu. Intranetarena MariaDB-ko `core_intranet` da (4 taula, 3 bista, 7 auditoria-trigger eta CRUD prozedurak), `192.168.10.7:3306`-n. Bestea MongoDB-ko `Core` da, 105. MVan (`localhost:27017`), sentsoreen datuekin. Biak 105. MVtik kudeatzen dira: MariaDB DBeaver-ekin eta MongoDB MongoDB Compass-ekin.

| MV | Izena | SE | CPU / RAM | Diskoa | Sarea (bridge) | Egoera (2026-12-11) |
| --- | --- | --- | --- | --- | --- | --- |
| 105 | Databasea | Windows 11 | 4 vCPU / 4 GB | 96 GB (IDE) | vmbr1 (e1000) | Piztuta, \~7 egun |

Makina Proxmox-eko **pve1** nodoan dago (*core-cluster*, 192.168.71.185). Ez du QEMU Guest Agent-ik, beraz Proxmox-ek ez du bere IPa erakusten.

![Proxmox: pve1 nodoko makinen zerrenda, 105 (Databasea) barne](Irudiak/db-01-proxmox-pve1.jpg)

*Proxmox-eko pve1 nodoa: makinen zerrenda (2026-12-09).*

## Egindako urratsak

1. **Eskema eta taulak sortu.** XAMPP-en diseinatu zen (phpMyAdmin 5.2.1, MariaDB 10.4.32) eta 2026-11-26an `core_intranet.sql` gisa esportatu zen. Taulek InnoDB eta `utf8mb4_unicode_ci` erabiltzen dituzte.
2. **Hasierako prozedurak eta triggerrak.** `sp_login`, `sp_get_iruzkinak`, `sp_insert_iruzkina`, `sp_delete_iruzkina`, eta `tr_iruzkinak_insert` eta `tr_iruzkinak_delete` triggerrak.
3. **Sinplifikatu** (`05_core_sinplifikatu.sql`). Behar ez ziren 4 bista eta 3 prozedura ezabatu ziren, haien baimenekin batera.
4. **Bistak, CRUD eta triggerrak** (`core_final.sql`, hainbat aldiz exekuta daiteke). Taula bakoitzeko bista bat, historikoaren triggerrak, `rolak` eta `erabiltzaileak` taulen CRUD osoa eta `sp_update_iruzkina` sortu ziren `core_intranet`-en (192.168.10.7).
5. **Funtzioak, rolak eta pasahitzak** (2026-12-14). 3 funtzio, funtzioak erabiltzen dituzten bista bat eta 2 prozedura, 3 rol eta 3 erabiltzaile sortu ziren, eta pasahitzak bcrypt-ekin zifratu ziren.

## Taulak

| Taula | Edukia | Gakoak |
| --- | --- | --- |
| `rolak` | Rolak: `izena` (bakarra), `deskribapena` | PK `id_rola` |
| `erabiltzaileak` | Erabiltzaileak: `erabiltzaile_izena` eta `email` bakarrak, `pasahitza_hash`, `sortze_data` | PK `id_erabiltzailea`; FK `id_rola` → `rolak` (ON UPDATE CASCADE) |
| `iruzkinak` | Iruzkinak: `izenburua`, `mezua`, `argitaratze_data` | PK `id_iruzkina`; FK `id_erabiltzailea` → `erabiltzaileak` (ON DELETE CASCADE) |
| `auditoria_historikoa` | Historikoa: `taula_izena`, `eragiketa` (INSERT/UPDATE/DELETE), `erregistro_id`, `xehetasunak`, `data_ordua` | PK `id_auditoria` |

## Bistak, prozedurak eta triggerrak

| Mota | Objektuak | Zertarako |
| --- | --- | --- |
| Bistak | `vw_erabiltzaileak_rolak`, `vw_rolak`, `vw_iruzkinak_egilea`, `vw_erabiltzaile_jarduera` | Taulak zuzenean irakurri gabe kontsultatzeko (xehetasunak behean) |
| Funtzioak | `fn_iruzkin_kopurua`, `fn_erabiltzaile_rola`, `fn_da_admin` | Balio bakar bat kalkulatzeko (ikus *Funtzioak*) |
| `rolak` | `sp_insert_rola`, `sp_get_rolak`, `sp_update_rola`, `sp_delete_rola` | Rolen CRUDa |
| `erabiltzaileak` | `sp_insert_erabiltzailea`, `sp_get_erabiltzaileak`, `sp_update_erabiltzailea`, `sp_delete_erabiltzailea`, `sp_get_erabiltzaile_jarduera` | Erabiltzaileen CRUDa eta jarduera |
| `iruzkinak` | `sp_insert_iruzkina`, `sp_get_iruzkinak`, `sp_update_iruzkina`, `sp_delete_iruzkina`, `sp_delete_iruzkina_admin` | Iruzkinen CRUDa; azkenak admin bada bakarrik ezabatzen du |
| Saio-hasiera | `sp_login(username)` | Erabiltzailea itzultzen du, pasahitza PHPn egiaztatzeko |
| Triggerrak | `tr_iruzkinak_*`, `tr_erabiltzaileak_*`, `tr_rolak_*` (AFTER INSERT/UPDATE/DELETE) | Aldaketa bakoitza `auditoria_historikoa` taulan idazten dute |

`sp_delete_erabiltzailea` prozedurak lehenik erabiltzailearen iruzkinak ezabatzen ditu. `ON DELETE CASCADE`-k ez ditu triggerrak abiarazten, eta urrats hori gabe ezabaketa horiek ez lirateke historikora iritsiko.

## Bisten konfigurazioa

Bistak taulen gaineko kontsulta gordeak dira. Webguneak eta irakurleek bistak erabiltzen dituzte, ez taulak, eta horrela ez dute pasahitzen hash-a edo behar ez diren zutabeak ikusten.

### vw\_erabiltzaileak\_rolak

Erabiltzaile bakoitza bere rolarekin, pasahitzaren hash-a gabe. `erabiltzaileak` eta `rolak` lotzen ditu (`JOIN`).

- **Zutabeak:** `id_erabiltzailea`, `erabiltzaile_izena`, `izena_abizenak`, `email`, `id_rola`, `rola`, `sortze_data`.
- **Nork erabiltzen du:** `sp_get_erabiltzaileak()`; `rol_web` eta `rol_irakurlea`.

```sql
CREATE OR REPLACE VIEW vw_erabiltzaileak_rolak AS
SELECT e.id_erabiltzailea, e.erabiltzaile_izena, e.izena_abizenak, e.email,
       r.id_rola, r.izena AS rola, e.sortze_data
FROM erabiltzaileak e JOIN rolak r ON r.id_rola = e.id_rola;
```

### vw\_rolak

Rolen zerrenda.

- **Zutabeak:** `id_rola`, `izena`, `deskribapena`.
- **Nork erabiltzen du:** `sp_get_rolak()`; `rol_web` eta `rol_irakurlea`.

```sql
CREATE OR REPLACE VIEW vw_rolak AS
SELECT id_rola, izena, deskribapena FROM rolak;
```

### vw\_iruzkinak\_egilea

Iruzkin bakoitza bere egilearekin. Intranetak iruzkinak eta egilea batera erakusteko balio du.

- **Zutabeak:** `id_iruzkina`, `izenburua`, `mezua`, `argitaratze_data`, `id_erabiltzailea`, `erabiltzaile_izena`.
- **Nork erabiltzen du:** `rol_web` eta `rol_irakurlea`.

```sql
CREATE OR REPLACE VIEW vw_iruzkinak_egilea AS
SELECT i.id_iruzkina, i.izenburua, i.mezua, i.argitaratze_data,
       e.id_erabiltzailea, e.erabiltzaile_izena
FROM iruzkinak i JOIN erabiltzaileak e ON e.id_erabiltzailea = i.id_erabiltzailea;
```

### vw\_erabiltzaile\_jarduera

Erabiltzaile bakoitzaren laburpena, 3 funtzioak erabiliz: rola, zenbat iruzkin idatzi dituen eta admin den.

- **Zutabeak:** `id_erabiltzailea`, `erabiltzaile_izena`, `rola`, `iruzkin_kopurua`, `admin_da`.
- **Nork erabiltzen du:** `rol_irakurlea` (txostenetarako).

```sql
CREATE OR REPLACE VIEW vw_erabiltzaile_jarduera AS
SELECT id_erabiltzailea, erabiltzaile_izena,
       fn_erabiltzaile_rola(id_erabiltzailea) AS rola,
       fn_iruzkin_kopurua(id_erabiltzailea) AS iruzkin_kopurua,
       fn_da_admin(id_erabiltzailea) AS admin_da
FROM erabiltzaileak;
```

## Funtzioak

3 funtzio sortu dira `core_intranet`-en (2026-12-14). Funtzio batek balio bakar bat itzultzen du, eta beste kontsulta edo prozedura baten barruan erabil daiteke.

| Funtzioa | Zer itzultzen du | Adibidea |
| --- | --- | --- |
| `fn_iruzkin_kopurua(id)` | Erabiltzaile batek idatzitako iruzkin kopurua | `admin` → 1 |
| `fn_erabiltzaile_rola(id)` | Erabiltzailearen rolaren izena | `admin` → IT |
| `fn_da_admin(id)` | 1 administratzailea bada (rola *admin* edo *IT*), 0 bestela | `admin` → 1 |

```sql
CREATE OR REPLACE FUNCTION fn_iruzkin_kopurua(p_id INT) RETURNS INT READS SQL DATA
RETURN (SELECT COUNT(*) FROM iruzkinak WHERE id_erabiltzailea = p_id);
```

Funtzioak bi prozedura berritan erabiltzen dira:

- `sp_get_erabiltzaile_jarduera()`: erabiltzaile bakoitza, bere rola, iruzkin kopurua eta admin den.
- `sp_delete_iruzkina_admin(id_iruzkina, id_erabiltzailea)`: iruzkina ezabatzen du, baina `fn_da_admin` = 1 bada bakarrik.

![DBeaver: funtzioak eta prozedurak core_intranet-en](Irudiak/db-02-dbeaver-funtzioak-prozedurak.png)

*Funtzioak (f ikonoa) eta prozedurak DBeaver-en.*

![CALL sp_get_erabiltzaile_jarduera emaitza](Irudiak/db-03-sp-erabiltzaile-jarduera.png)

*`CALL sp_get_erabiltzaile_jarduera();` emaitza. Une honetan erabiltzaile guztiek IT rola dute.*

## Triggerrak martxan

Triggerrek aldaketa bakoitza `auditoria_historikoa` taulan gordetzen dute. Pasahitzak zifratzean 5 erabiltzaile aldatu ziren, eta `tr_erabiltzaileak_update` triggerrak 5 UPDATE erregistro sortu zituen.

![auditoria_historikoa taula triggerren erregistroekin](Irudiak/db-04-auditoria-historikoa.png)

*`auditoria_historikoa`: azken erregistroak (UPDATE eta INSERT).*

## Pasahitz zifratuak

Pasahitzak ez daude testu argian. bcrypt bidez zifratu dira (PHPko `password_hash()` bera), eta hash guztiak `$2y$10$`-ekin hasten dira.

```sql
UPDATE erabiltzaileak SET pasahitza_hash = '<bcrypt hash-a>' WHERE pasahitza_hash = '1234';
```

Saio-hasieran PHPk `password_verify()` erabiltzen du pasahitza hash-arekin konparatzeko.

## Intranetaren datu-basea DBeaver-en

DBeaver-ek (105. MVan) *intranet host* konexioa du (`192.168.10.7:3306`). `core_intranet` datu-basean 4 taulak, 3 bistak eta 13 prozedurak ikusten dira.

![DBeaver: core_intranet datu-basearen egitura](Irudiak/db-05-dbeaver-egitura.png)

*`core_intranet`-en egitura DBeaver-en: taulak, bistak eta prozedurak (2026-12-11).*

![DBeaver: iruzkinak taularen datuak](Irudiak/db-06-dbeaver-iruzkinak.png)

*`iruzkinak` taularen datuak: intranetatik argitaratutako 2 iruzkin (2026-12-11).*

## Rolak (taldeak) eta erabiltzaileak

Erabiltzaileak rolen bidez antolatzen dira: baimenak rolari ematen zaizkio, eta erabiltzaileak rola jasotzen du. Script hau `root`-ek exekutatu behar du 192.168.10.7-n (`core_intranet_root.sql`), DBeaver-eko `dbeaver` erabiltzaileak ez baitu rolak edo erabiltzaileak sortzeko baimenik.

| Rola | Baimenak | Erabiltzailea |
| --- | --- | --- |
| `rol_admin` | Dena `core_intranet`-en (ALL PRIVILEGES) | `core_admin@192.168.10.%` |
| `rol_irakurlea` | Bistak eta `auditoria_historikoa` irakurri (SELECT) | `core_irakurlea@192.168.10.%` |
| `rol_web` | Prozedurak exekutatu (EXECUTE) eta bistak irakurri | `intranet_web@localhost` (intranetaren PHPa) |

```sql
CREATE ROLE IF NOT EXISTS rol_web;
GRANT EXECUTE ON core_intranet.* TO rol_web;
GRANT SELECT ON core_intranet.vw_iruzkinak_egilea TO rol_web;

CREATE USER IF NOT EXISTS 'intranet_web'@'localhost' IDENTIFIED BY '<pasahitza>';
GRANT rol_web TO 'intranet_web'@'localhost';
SET DEFAULT ROLE rol_web FOR 'intranet_web'@'localhost';
```

Scripta `root`-ekin exekutatu zen SSH bidez (`sudo mysql`). Emaitza: `core_irakurlea`-k `rol_irakurlea` du rol lehenetsi gisa, eta `vw_erabiltzaile_jarduera` bistak funtzioak erabiltzen ditu.

![MariaDB: core_irakurlea-ren baimenak eta vw_erabiltzaile_jarduera bista](Irudiak/db-07-core-irakurlea-baimenak.png)

*`SHOW GRANTS` eta `vw_erabiltzaile_jarduera` bista (pasahitzaren hash-a ezkutatuta).*

### Webgunearen erabiltzailea

Intranetak `intranet_web@localhost` erabiltzaileari esleitutako `rol_web` rola du: prozedurak exekutatu eta bistak irakurri besterik ezin du egin, eta taulak ezin ditu zuzenean aldatu. `localhost` da, PHPa eta MariaDB makina berean (192.168.10.7) daudelako.

## Beste ekipoetatik sarbidea

Datu-basea beste makina batetik erabiltzen da: 105. MVko DBeaver-ek 192.168.10.7-ko `core_intranet`-era konektatzen du `dbeaver` erabiltzaile espezifikoarekin (MariaDB 10.11). Zerbitzariak `dbeaver@localhost` gisa ikusten du konexioa, beraz tunel bidez sartzen da.

## MongoDB

MongoDB 105. MVan dago (`localhost:27017`). `Core` datu-baseak `Sentsoreak` bilduma du, 26 dokumenturekin (2026-12-11). Dokumentu bakoitza *arduino-mega-puerta* gailuaren irakurketa bat da: `dispositivo`, `temperatura_c`, `humedad_pct`, `fecha` eta `simulado` eremuak ditu.

![MongoDB Compass: Core.Sentsoreak bilduma](Irudiak/db-08-mongodb-sentsoreak.png)

*`Core.Sentsoreak` bilduma MongoDB Compass-en (2026-12-11).*

Iturriak: Proxmox-eko 105. MVaren konfigurazioa, bertako DBeaver eta MongoDB Compass (2026-12-11), eta Deskargak karpetako `core_intranet.sql`, `05_core_sinplifikatu.sql` eta `core_final.sql` fitxategiak.
