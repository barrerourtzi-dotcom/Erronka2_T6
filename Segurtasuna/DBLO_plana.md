[← SEG: Segurtasuna](segurtasuna.md)

**DBLO PLANA – DATU PERTSONALEN BABESA**
========================================

**1\. Planaren helburua eta enpresaren deskribapena**
-----------------------------------------------------

Dokumentu honen helburua Core enpresan tratatzen diren datu pertsonalak babesteko arauak, prozedurak eta segurtasun-neurriak zehaztea da, indarrean dagoen datuen babesari buruzko legedia betetzen dela bermatzeko.

Core supermerkatu ekologiko bat da, 8 langilez eta lau sailez osatua: IT, Giza Baliabideak, Erosketak eta Finantzak. Enpresaren jardueran langileen, bezeroen, hornitzaileen eta webgunearen erabiltzaileen datu pertsonalak erabiltzen dira.

Core enpresak beste enpresa bat du bereganatuta, bere langile eta sistema propioak dituena.

Bi kokapenen arteko komunikazioa VPN site-to-site konexioaren bidez egiten da. Sareak DMZ, azpiegitura-sarea eta LAN sareetan banatuta daude, informazioa eta zerbitzuak isolatzeko eta sarbideak kontrolatzeko.

Datu pertsonalen babesaren ardura enpresaren zuzendaritzari dagokio, IT sailaren laguntzarekin. Sail bakoitzak bere lanerako beharrezkoak diren datuak soilik eskuratu ahal izango ditu.

![sare eskema](../Irudiak/seg1_sare_eskema.png)

**2\. Aplikatu beharreko legeak eta araudiak**
----------------------------------------------

Core enpresak Espainiako eta Europar Batasuneko datuen babesari buruzko araudia bete behar du. Bereziki, honako lege eta araudi hauek aplikatzen dira:

**1\. 2016/679 (EB) Erregelamendu Orokorra (RGPD).**

Europar Batasuneko araudi nagusia da, pertsona fisikoen datu pertsonalen tratamendua eta babes-maila arautzen dituena. Honako printzipio hauek ezartzen ditu:

-   Datuak modu zilegi, bidezko eta gardenean tratatzea.

-   Datuak helburu zehatz eta legitimoetarako erabiltzea.

-   Beharrezkoak diren datuak soilik biltzea (datuen minimizazioa).

-   Datuak eguneratuta mantentzea.

-   Datuak beharrezkoa den denboran soilik gordetzea.

-   Datuen konfidentzialtasuna, osotasuna eta erabilgarritasuna bermatzea.

-   Interesdunen eskubideak errespetatzea.

**2\. 3/2018 Lege Organikoa (LOPDGDD), abenduaren 5ekoa.**

Espainiako datu pertsonalak babesteko eta eskubide digitalak bermatzeko legea da. RGPDren aplikazioa osatzen du Espainian, eta datuen tratamenduari, interesdunen eskubideei eta erakundeen betebeharrei buruzko xedapenak jasotzen ditu.

**3\. 34/2002 Legea (LSSI-CE), uztailaren 11koa.**

Informazioaren gizarteko zerbitzuei eta merkataritza elektronikoari buruzko legea da. Core-ren webguneari aplikatzen zaio, bereziki webgunearen legezko informazioari, cookieei eta komunikazio komertzialei dagokienez, enpresak zerbitzu horiek erabiltzen baditu.

**4\. Langileen Estatutuaren Legearen testu bategina (2/2015 Legegintzako Errege Dekretua).**

Langileen eta enpresaren arteko lan-harremanak arautzen ditu. Langileen datuak kudeatzean, lan-harremanetatik eta enpresaren legezko betebeharretatik eratorritako datuen tratamenduaren oinarri juridikoa kontuan hartu behar da.

**5\. Merkataritza- eta zerga-arloko araudia.**

Enpresak fakturak, kontabilitate-dokumentuak, erosketen erregistroak eta bestelako dokumentazio ekonomikoa gorde behar ditu aplikagarriak diren legezko epeetan. Dokumentu horiek datu pertsonalak izan ditzaketenez, haien kontserbazioa eta sarbidea ere babestu behar dira.

**3\. Gordetzen diren datu pertsonalen motak**
----------------------------------------------

Core enpresak hainbat pertsona-talderen datuak tratatzen ditu, bere eguneroko jarduera ahalbidetzeko.

### **A. Langileen datuak**

Giza Baliabideen sailak eta Finantza sailak langileen informazioa kudeatzen dute.

Gordetzen diren datu-motak:

-   Identifikazio-datuak: izena, abizenak, NANa eta helbidea.

-   Harremanetarako datuak: telefonoa eta posta elektronikoa.

-   Laneko datuak: lanpostua, saila, kontratua, lanaldia eta antzinatasuna.

-   Datu ekonomikoak: soldata, banku-kontua eta nomina.

-   Gizarte Segurantzarekin lotutako datuak.

-   Laneko bajen eta absentzien kudeaketarako beharrezko dokumentazioa.

Osasun-datuak kategoria bereziko datuak dira. Enpresak ez ditu beharrezkoak ez diren osasun-datuak bilduko edo gordeko. Laneko osasunaren kudeaketa dagokion zerbitzu espezializatuaren bidez egingo da, legez baimendutako kasuetan eta beharrezko bermeekin.

### **B. Bezeroen datuak**

Erosketak eta bezeroekiko harremanak kudeatzeko honako datuak erabil daitezke:

-   Izena eta abizenak.

-   Telefono-zenbakia eta posta elektronikoa, jasotzen badira.

-   Fakturaziorako beharrezko identifikazio- eta helbide-datuak.

-   Erosketen eta fakturen erregistroak.

-   Bezeroaren kontsultak, erreklamazioak eta eskaerak.

Ordainketa-txartelen datuak ez dira Core-ren zerbitzarietan gordeko, ordainketa-hornitzaileak horretarako plataforma segurua eskaintzen badu.

### **C. Hornitzaileen datuak**

Erosketen eta hornitzaileen kudeaketarako:

-   Harremanetarako pertsonen izen-abizenak.

-   Enpresako telefonoa eta posta elektronikoa.

-   Hornitzailearen helbidea eta identifikazio fiskaleko datuak.

-   Eskaeren, fakturen eta ordainketen informazioa.

-   Kontratuak eta merkataritza-harremanen dokumentazioa.

Hornitzaileak pertsona juridikoak badira, haien ordezkarien eta langileen datu pertsonalak ere trata daitezke.

### **D. Webgunearen erabiltzaileen datuak**

WordPress bidez kudeatutako [www.core.eus](http://www.core.eus) webgunean, konfigurazioaren eta eskaintzen diren funtzioen arabera, honako datuak jaso daitezke:

-   Harremanetarako formularioen bidez bidalitako izenak.

-   Posta elektronikoko helbideak eta telefono-zenbakiak.

-   Erabiltzaileek bidalitako mezuak eta kontsultak.

-   IP helbideak eta konexioari buruzko datu teknikoak.

-   Cookieen bidez jasotako informazioa, erabiltzaileak emandako baimenaren arabera.

Datu horiek webgunearen funtzionamendurako eta erabiltzaileei arreta emateko soilik erabiliko dira, dagokion oinarri juridikoa dagoenean.

### **E. Sistemaren erabiltzaileen eta administratzaileen datuak**

IT sailak sareko eta sistemetako erabiltzaileen kontuak kudeatzen ditu.

Datu hauek biltzen dira:

-   Erabiltzaile-izenak.

-   Erabiltzailearen identifikazioa eta saila.

-   Saio-hasierako erregistroak.

-   Sistemetan egindako administrazio-ekintzen erregistroak.

-   IP helbideak eta konexioen erregistro teknikoak.

Pasahitzak ez dira testu arruntean gordeko, eta sarbide-kredentzialak babesteko mekanismo egokiak erabiliko dira.

**4\. Datuen babes-maila eta sailkapena**
-----------------------------------------

RGPDren arabera, segurtasun-neurriak tratamendu bakoitzaren arriskuaren arabera ezarri behar dira. Horregatik, Core enpresak barneko sailkapen hau erabiliko du datuen babes-beharrak zehazteko.

| **Babes-maila** | **Datu-motak** | **Babes-neurriak** |
| --- | --- | --- |
| Oinarrizkoa | Webguneko kontsulta arruntak eta kontaktu-datuak | Sarbide-kontrola, pasahitzak eta segurtasun-kopiak |
| Ertaina | Bezeroen, hornitzaileen eta langileen identifikazio- eta harreman-datuak | Rol bidezko baimenak, erregistroak, zifratzea eta kopia babestuak |
| Handia | Nominak, banku-datuak, dokumentazio ekonomikoa eta osasun-datuak, halakorik tratatzen bada | Sarbide oso mugatua, autentifikazio sendoa, zifratzea, trazabilitatea eta kontserbazio kontrolatua |

Sailkapen hori Core-ren barneko antolaketa-tresna da, eta ez du esan nahi gaur egungo legediak maila horiek modu zurrunean ezartzen dituenik.

Datuen babesaren helburu nagusiak hauek dira:

-   **Konfidentzialtasuna:** baimendutako pertsonek soilik eskuratu ahal izatea.

-   **Osotasuna:** datuak baimenik gabe aldatzea edo ezabatzea saihestea.

-   **Erabilgarritasuna:** datuak behar direnean eskuragarri egotea.

-   **Erresilientzia:** gertakari baten ondoren datuak eta zerbitzuak berreskuratu ahal izatea.

**5\. Datuak eskuratzeko baimenak: barneko eta kanpoko langileak**
------------------------------------------------------------------

Datu pertsonaletarako sarbidea lanpostuaren eta lan-funtzioen arabera mugatuko da. Langile batek bere lana egiteko behar dituen datuak soilik eskuratu ahal izango ditu.

### **Barneko langileak**

| **Saila / Arduraduna** | **Eskura ditzakeen datuak** | **Sarbide-mugak** |
| --- | --- | --- |
| IT | Erabiltzaile-kontuak, sistemako erregistroak, zerbitzarien konfigurazioa eta segurtasun-kopiak | Ez ditu datu pertsonalak kontsultatuko mantentze-lanak edo segurtasun-arazoak konpontzeko beharrezkoa denean izan ezik |
| Giza Baliabideak | Langileen datu pertsonalak, kontratuak, absentziak eta laneko dokumentazioa | Ez du finantza- edo bezeroen informazio osorako sarbiderik izango |
| Erosketak | Bezeroen eskaerak, hornitzaileen datuak eta erosketa-erregistroak | Ez du nomina edo langileen datu konfidentzialetarako sarbiderik izango |
| Finantzak | Fakturak, nominak, banku-datuak eta kontabilitate-informazioa | Ez du IT administrazio-kontuetarako sarbiderik izango |
| Zuzendaritza | Enpresaren kudeaketarako beharrezkoak diren informazioak | Sarbidea bere eginkizunen eta benetako beharren arabera mugatuko da |

### **Kanpoko langileak eta zerbitzu-hornitzaileak**

Kanpoko enpresek edo profesionalek datu pertsonalak eskuratu ahal izango dituzte zerbitzu bat emateko beharrezkoa denean.

Adibideak:

-   **Internet eta hosting hornitzailea:** webgunearen edo azpiegituraren funtzionamendurako beharrezkoak diren datuak.

-   **Webgunearen mantentze-teknikaria:** WordPress-eko datu eta konfigurazioetarako sarbide mugatua.

-   **Kontabilitate- edo aholkularitza-enpresa:** fakturak, nominak eta zerga-betebeharrak betetzeko beharrezko informazioa.

-   **IT mantentze-enpresa:** zerbitzarietara, sareetara eta segurtasun-sistemetara sartzeko baimen mugatua.

-   **Laneko arriskuen prebentzio-zerbitzua:** langileen laneko osasunaren kudeaketarako beharrezko datuak, bere eskumenen barruan.

Kanpoko hornitzaile batek datu pertsonalak tratatzen baditu Core-ren izenean, RGPDren 28. artikuluaren araberako tratamendu-enkarguaren kontratua sinatu beharko da. Kontratu horretan zehaztuko dira datuen erabilera, helburua, iraupena, segurtasun-neurriak, konfidentzialtasuna eta datuak itzultzeko edo ezabatzeko betebeharrak.

Kanpoko langileek ezin izango dituzte datuak beren kabuz erabili, kopiatu, zabaldu edo hirugarrenei eman, kontratuan eta legean baimendutako kasuetatik kanpo.

**6\. Datu pertsonalak eta ekipo informatikoak non gordetzen diren**
--------------------------------------------------------------------

Core enpresaren datuak bi kokapenetan banatutako azpiegitura informatikoan gordetzen eta kudeatzen dira.

### **Lehen kokapena: Makina eta zerbitzari nagusiak**

| **Makina / Zerbitzua** | **IP helbidea** | **Erabilera eta datu-motak** |
| --- | --- | --- |
| Proxmox VE 8.4.0 | 192.168.71.185 | Makina birtualak eta zerbitzarien azpiegitura |
| WS_T6 – Windows Server | 192.168.10.1 | Active Directory, erabiltzaile-kontuak, DNS, DHCP eta fitxategiak |
| WordPress | 192.168.20.2 | Webguneko formularioak eta erabiltzaileen kontsultak |
| SFTP | 192.168.20.3 | Baimendutako fitxategien transferentzia |
| Jitsi | 192.168.10.3 | Bideo-deien zerbitzua; bileretan sortutako informazioa, konfigurazioaren arabera |
| Intranet | 192.168.10.4 | Barneko informazioa eta langileen komunikazioa |
| GLPI | 192.168.10.5 | Ekipoen inbentarioa, erabiltzaileen kontuak eta intzidentzien erregistroak |
| CUPS | 192.168.10.6 | Inprimaketa-zerbitzua eta inprimaketa-erregistro teknikoak |
| TrueNAS | 192.168.10.7 | Fitxategiak eta segurtasun-kopiak |

DMZ sarean WordPress eta SFTP zerbitzariak kokatzen dira, kanpoko sarbideak barneko azpiegituratik bereizteko. Sare berean honeypot bat dago, eraso-saiakerak identifikatzeko. Honeypot-a ez da benetako datu pertsonalak gordetzeko erabiliko.

### **Bigarren enpresa**

Bigarren enpresan honako elementuak daude:

-   Bertako suebakia: 192.168.30.254.

-   Domeinu-kontrolatzailea (DC): 192.168.30.1.

-   Windows 11 lanpostuak: 192.168.30.0/24 sarean.

Bi kokapenen arteko datu-komunikazioa VPN site-to-site konexioaren bidez egiten da. Horrek datuak sare publikoaren bidez modu seguruan transmititzea ahalbidetzen du.

### **Dokumentu fisikoak eta beste euskarri batzuk**

Datu pertsonalak dituzten dokumentu fisikoak armairu itxietan gordeko dira, baimendutako langileen eskura soilik. Dokumentu horiek ez dira edozein langileren edo bisitariren eskura utziko.

Segurtasun-kopiak TrueNAS sisteman eta beste euskarri independente batean gordeko dira, 3-2-1 estrategiaren arabera (3 segurtasun kopia 2 euskarri desberdinetan gordeta eta horietako bat kanpoko kokapen baten gordeta). Kopia horiek zifratu eta sarbide mugatua izango dute.

**7\. Datu pertsonalak babesteko segurtasun-neurriak**
------------------------------------------------------

Core enpresak segurtasun-neurri tekniko eta antolakuntzakoak aplikatuko ditu datu pertsonalak baimenik gabeko sarbideetatik, galeratik, aldaketetatik eta zabalkundetik babesteko.

### **A. Sarbide-kontrola eta autentifikazioa**

-   Langile bakoitzak erabiltzaile-kontu pertsonal bat izango du.

-   Pasahitz sendoak erabiliko dira.

-   Administrazio-kontuak eguneroko erabilerako kontuetatik bereiziko dira.

-   Baimenak lanpostuaren eta sailaren arabera esleituko dira.

-   Langile batek enpresa uzten duenean, bere kontuak berehala desaktibatuko dira.

-   Ahal den zerbitzu guztietan autentifikazio-faktore anizkoitza (MFA) erabiliko da.

-   Huts egindako saio-hasierak eta sarbide susmagarriak erregistratuko dira.

### **B. Sarearen segurtasuna**

-   pfSense suebakiak sareen arteko trafikoa kontrolatuko du.

-   Bigarren kokapeneko suebakiak bere LAN sarearen sarbideak kontrolatuko ditu.

-   VPN site-to-site konexioak zifratutako komunikazioa erabiliko du.

-   DMZ, azpiegitura-sarea eta LAN sarea bereizita mantenduko dira.

-   Kanpotik datozen konexioak beharrezkoak diren zerbitzu eta portuetara mugatuko dira.

-   Suricata IDS/IPS sistemak trafiko susmagarria detektatuko du eta, konfigurazioaren arabera, blokeatu ahal izango du.

-   Honeypot-a DMZ sarean isolatuta egongo da, enpresaren benetako datuetara sarbiderik gabe.

### **C. Zerbitzarien eta ekipoen segurtasuna**

-   Sistema eragileak eta aplikazioak eguneratuta mantenduko dira.

-   Malwarearen aurkako babes-sistemak erabiliko dira.

-   Zerbitzarietarako sarbidea administratzaile baimenduek soilik izango dute.

-   Ordenagailuak erabiltzen ez direnean blokeatuko dira.

-   Ekipo informatikoak fisikoki babestuta egongo dira.

-   Zerbitzarien administrazio-konexioak sare seguruetatik egingo dira.

### **D. Datuen zifratzea eta segurtasun-kopiak**

-   Datu konfidentzialak gordetzen dituzten biltegiratze-sistemak zifratuko dira, horretarako teknologia egokia erabiliz.

-   Kanpoko komunikazioak HTTPS eta VPN bidez babestuko dira.

-   Segurtasun-kopiak aldizka egingo dira.

-   Kopiak enpresaren zerbitzari nagusitik bereizitako euskarri batean gordeko dira.

-   Berreskuratze-probak egingo dira, kopiak benetan erabilgarriak direla egiaztatzeko.

### **E. Langileen prestakuntza eta konfidentzialtasuna**

-   Langile guztiek datu pertsonalen babesari buruzko oinarrizko prestakuntza jasoko dute.

-   Phishing-mezuak eta iruzur informatikoak identifikatzen ikasiko dute.

-   Datu pertsonalak ez dituzte baimenik gabeko pertsonekin partekatuko.

-   Langileek konfidentzialtasun-betebeharra bete beharko dute.

-   Datu pertsonalak dituzten dokumentuak modu seguruan ezabatuko dira.

**8\. Datuak gordetzeko epeak eta interesdunen eskubideak**
-----------------------------------------------------------

Datu pertsonalak ez dira beharrezkoa den denbora baino gehiago gordeko. Datu-mota bakoitzak bere kontserbazio-epea izango du, tratamenduaren helburua eta aplikatu beharreko lege-betebeharrak kontuan hartuta.

| **Datu-mota** | **Kontserbazio-irizpidea** |
| --- | --- |
| Langileen datuak | Lan-harremanak irauten duen bitartean eta ondoren aplikatu beharreko legezko epeetan |
| Nominak eta kontabilitate-dokumentuak | Lan- eta zerga-arloko legezko epeen arabera |
| Bezeroen datuak | Beharrezkoak diren bitartean eta ondorengo legezko betebeharrak betetzeko |
| Hornitzaileen datuak | Merkataritza-harremanak eta legezko kontserbazio-betebeharrak irauten duten bitartean |
| Webguneko kontsultak | Kontsultari erantzuteko behar den denboran eta ondorengo erantzukizunetarako beharrezkoa den epean |
| Sistemako erregistroak | Segurtasuna eta trazabilitatea bermatzeko behar den epean, arriskuaren arabera |

Datuen titularrek honako eskubide hauek izango dituzte:

-   **Sarbidea:** beren datuak tratatzen ari diren jakitea eta horien kopia eskuratzea.

-   **Zuzentzea:** datu okerrak edo osatugabeak zuzentzea.

-   **Ezabatzea:** legezko baldintzak betetzen direnean datuak ezabatzea.

-   **Aurka egitea:** tratamendu jakin batzuen aurka egitea.

-   **Tratamendua mugatzea:** kasu jakin batzuetan datuen erabilera mugatzea.

-   **Eramangarritasuna:** aplikagarria denean, datuak formatu egituratu batean jasotzea edo beste arduradun bati transmititzea.

Eskubide horiek erabiltzeko, interesdunak Core enpresaren arduradunari eskaera egin ahal izango dio. Enpresak identitatea egiaztatu eta eskaerari legez ezarritako epeetan erantzungo dio. Oro har, erantzuteko epea hilabetekoa da, eta baldintza jakin batzuetan luzatu daiteke.

**9\. Datu pertsonalen segurtasun-urraketen aurrean jarduteko prozedura**
-------------------------------------------------------------------------

Datu pertsonalen segurtasun-urraketa gertatzen bada, Core enpresak jarduera-protokolo bat aktibatuko du.

Urraketa baten adibideak:

-   Langile baten ordenagailua lapurtzea.

-   Bezeroen edo langileen datuak kanpoko pertsona bati bidaltzea.

-   Ransomware-eraso baten ondorioz datuak eskuragarri ez egotea.

-   Baimenik gabeko pertsona batek datu konfidentzialak eskuratzea.

-   Segurtasun-kopien galera edo datuen ustekabeko ezabaketa.

Jarduteko urratsak:

1.  **Detekzioa:** IT sailak edo langile batek gertakaria identifikatu eta arduradunari jakinaraziko dio.

2.  **Isolamendua:** beharrezkoa bada, kaltetutako ekipoak edo sareko segmentuak isolatuko dira.

3.  **Azterketa:** zer datu mota kaltetu diren, zenbat pertsona izan daitezkeen kaltetuak eta zer ondorio izan ditzakeen aztertuko da.

4.  **Berreskurapena:** datuak eta zerbitzuak segurtasun-kopietatik berreskuratuko dira, gertakariaren jatorria zuzendu ondoren.

5.  **Jakinarazpena:** urraketak pertsonen eskubide eta askatasunetarako arriskua badakar, kontrol-agintaritza eskudunari jakinaraziko zaio, ahal den neurrian 72 orduko epean.

6.  **Kaltetutako pertsonei jakinaraztea:** arrisku handia badago, kaltetutako pertsonei ere jakinaraziko zaie, RGPDren 34. artikuluaren arabera.

7.  **Dokumentazioa:** gertakaria, ondorioak eta hartutako neurriak erregistratuko dira.

Prozedura hau aurreko kontingentzia-planarekin koordinatuko da, bereziki ransomwarearen, zerbitzarien matxuren eta sareko erasoen kasuetan.

**10\. Datuak Babesteko Euskal Agintaritza eta informazio instituzionala**
--------------------------------------------------------------------------

Datuak Babesteko Euskal Agintaritza (DBEA), gaztelaniaz Autoridad Vasca de Protección de Datos (AVPD), Euskal Autonomia Erkidegoan datu pertsonalen babesari buruzko araudia betetzen dela gainbegiratzen duen erakunde independentea da.

Erakunde honen eginkizun nagusiak hauek dira:

-   Datu pertsonalen babesari buruzko legedia betetzen dela zaintzea.

-   Herritarren datu-babeserako eskubideak defendatzea.

-   Datuen tratamenduaren arduradunei eta herritarrei informazioa eta orientazioa ematea.

-   Arau-hausteak aztertzea eta bere eskumeneko kasuetan neurriak hartzea.

-   Datu pertsonalen babesari buruzko kontzientziazioa eta prestakuntza sustatzea.

**Core enpresarentzat kontuan hartu beharreko berezitasuna:** Core enpresa pribatu bat denez, bere ohiko merkataritza-jarduerako datu-tratamenduen kontrol-agintaritza, oro har, Espainiako Datuak Babesteko Agentzia (AEPD) izango da, eta ez DBEA. DBEAren eskumena Euskal Autonomia Erkidegoko sektore publikoari eta legeak zehaztutako haren esparruko erakundeei dagokie.

Beraz, Core-k datuen babesari buruzko kontsultak egiteko edo erreklamazioak aurkezteko AEPDren baliabideak erabiliko ditu, dagokion eskumenaren arabera. DBEAren informazioa ere ezagutzea komeni da, Euskal Autonomia Erkidegoko datu-babesaren erakundea baita.

Erreferentziazko erakundeak:

-   Datuak Babesteko Euskal Agintaritza: <https://www.avpd.eus/>

-   Espainiako Datuak Babesteko Agentzia: <https://www.aepd.es/>

**11\. Dokumentuaren berrikuspena eta mantentze-lanak**
-------------------------------------------------------

DBLO plana aldizka berrikusiko da, enpresaren azpiegituran, langileen antolaketan edo datuen tratamenduan aldaketak gertatzen direnean.

Berrikuspenaren arduradunak zuzendaritza eta IT saila izango dira, eta beharrezkoa denean kanpoko datu-babeseko aholkularitza eskatuko da.

Honako jarduerak egingo dira:

-   Datu pertsonaletarako sarbide-baimenak berrikustea.

-   Kanpoko hornitzaileen kontratuak eta konfidentzialtasun-baldintzak egiaztatzea.

-   Segurtasun-kopien berreskurapena probatzea.

-   Sistemako sarbide-erregistroak eta segurtasun-alertak aztertzea.

-   Langileen prestakuntza eguneratzea.

-   Datuen kontserbazio-epeak eta ezabatze-prozedurak egiaztatzea.

-   Lege-aldaketak eta araudi berriak aztertzea.

Plan honen helburua ez da soilik datuak babesteko araudia betetzea, baizik eta Core enpresako langileen, bezeroen eta hornitzaileen pribatutasuna bermatzea eta datu pertsonalak modu arduratsuan erabiltzea.
