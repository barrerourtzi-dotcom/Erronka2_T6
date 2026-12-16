---
title: 2. Erronka
---

<div class="hero">
  <h1>2. Erronka: T6 taldea</h1>
  <p>Core enpresarentzako informatika-azpiegitura diseinatu eta muntatu dugu: Windows Server domeinua, sareko zerbitzuak, Proxmox klusterra erabilgarritasun handiarekin, NAS bidezko babeskopiak, GLPI, web aplikazioak, datu-baseak, Arduino bidezko sarbide-kontrola eta azpiegitura osoaren aurrekostua.</p>
  <div class="tags">
    <span>Windows Server</span>
    <span>Active Directory</span>
    <span>Proxmox VE (HA)</span>
    <span>pfSense</span>
    <span>NAS RAID 5</span>
    <span>GLPI</span>
    <span>WordPress</span>
    <span>MongoDB</span>
    <span>Arduino</span>
  </div>
</div>

## Dokumentazioa

<div class="cards">
  <a class="card" href="Dokumentazioa_SEA.html">
    <div class="card-icon">◧</div>
    <h3>SEA</h3>
    <p>Baso-konfiantza, DFS, GPOak, babeskopia, cron, PowerShell eta urruneko administrazioa.</p>
  </a>
  <a class="card" href="Dokumentazioa_SZI.html">
    <div class="card-icon">⇄</div>
    <h3>SZI</h3>
    <p>DNS, DHCP, HTTPS web zerbitzariak (WordPress, GLPI, intraneta) eta SFTP.</p>
  </a>
  <a class="card" href="Dokumentazioa_SB.html">
    <div class="card-icon">▦</div>
    <h3>SB</h3>
    <p>Proxmox, makina birtualak, edukiontzia eta erabilgarritasun handia.</p>
  </a>
  <a class="card" href="Dokumentazioa_WAE.html">
    <div class="card-icon">◎</div>
    <h3>WAE</h3>
    <p>GLPI, WordPress, GitHub biltegia eta plangintza.</p>
  </a>
  <a class="card" href="Segurtasuna%20dokumentazioa/segurtasuna.html">
    <div class="card-icon">🔒</div>
    <h3>SEG</h3>
    <p>Kontingentzia-plana, pasahitzak, sarbide fisikoa, suebakia, VPN eta IDS.</p>
  </a>
  <a class="card" href="Dokumentazioa_HW.html">
    <div class="card-icon">⚙</div>
    <h3>HW</h3>
    <p>Aurrekostua, osagaiak, tresnak, hondakinak eta tailerra.</p>
  </a>
  <a class="card" href="Dokumentazioa_DB.html">
    <div class="card-icon">⛁</div>
    <h3>Datu-baseak</h3>
    <p>MySQL eta MongoDB, erabiltzaileak eta baimenak.</p>
  </a>
  <a class="card" href="Jasangarritasun_Plana-Core.html">
    <div class="card-icon">♻</div>
    <h3>Jasangarritasuna</h3>
    <p>Core-ren jasangarritasun plana: ingurumena, gizartea eta gobernantza.</p>
  </a>
</div>

## Azpiegitura laburki

| Ekipoa | Funtzioa | Sarea | IP helbidea |
|---|---|---|---|
| WS-T6 | Windows Server: core.lan domeinu-kontrolatzailea, DNS eta DHCP | VLAN 10 · Infraestruktura | 192.168.10.1 |
| US-Jitsi | Ubuntu Server: Jitsi Meet (jitsi.core.eus) | VLAN 10 · Infraestruktura | 192.168.10.2 |
| US-GLPI | Ubuntu Server: GLPI (glpi.core.eus) | VLAN 10 · Infraestruktura | 192.168.10.3 |
| Databasea | Windows 11: MongoDB eta datu-baseen kudeaketa (DBeaver, Compass) | VLAN 10 · Infraestruktura | 192.168.10.6 |
| Intranet-host | Ubuntu Server: intraneta eta MariaDB (intranet.core.eus) | VLAN 10 · Infraestruktura | 192.168.10.7 |
| US-Wordpress | Ubuntu Server: WordPress (www.core.eus) | VLAN 20 · DMZ | 192.168.20.10 |
| US-SFTP | Ubuntu Server: SFTP (sftp.core.eus) | VLAN 20 · DMZ | 192.168.20.9 |
| WSSirena | Windows Server: Sirena domeinua (baso-konfiantza) | VLAN 30 · Sirena | 192.168.30.1 |
| W11Bez1, W11Bez2 | Windows 11 bezeroak | VLAN 30 · Sirena | 192.168.30.101, 192.168.30.102 |
| W11Bez1, W11Bez2 | Windows 11 bezeroak (langileak) | VLAN 40 · Intranet | 192.168.40.101, 192.168.40.102 |
| Pfsense Proxmox | pfSense suebakia, Proxmox-eko sareen atebidea | VLAN 71 · Klaseko sarea | 192.168.71.136 |
| Pfsense Isard | pfSense suebakia, IsardVDI-ko sareen atebidea | VLAN 71 · Klaseko sarea | 192.168.71.137 |
| Pve1, pve2 | Proxmox VE klusterreko nodoak | VLAN 71 · Klaseko sarea | 192.168.71.185, 192.168.71.190 |
| NAS | OpenMediaVault, RAID 5: babeskopiak | VLAN 71 · Klaseko sarea | 192.168.71.188 |
| Switch | Sareko switch-a | VLAN 71 · Klaseko sarea | 192.168.71.182 |

## Biltegia

Iturburu-fitxategiak eta aldaketen historia GitHub-en daude: [barrerourtzi-dotcom/Erronka2_T6](https://github.com/barrerourtzi-dotcom/Erronka2_T6)
