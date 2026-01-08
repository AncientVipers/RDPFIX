# RDPFIX (Server 2012 R2 / Client) – Legacy RDP compatibility workaround

Deze repository bevat twee `.bat` scripts die **RDP-compatibiliteit terugschroeven** om (weer) te kunnen verbinden met een **Windows Server 2012 R2** omgeving wanneer moderne hardening (NLA/CredSSP/TLS) roet in het eten gooit.

> ⚠️ **Belangrijk (Security Warning)**  
> Deze fixes **verlagen bewust de beveiliging** van RDP en/of Windows cryptografie-instellingen. Gebruik dit alleen:
> - als tijdelijke workaround
> - op een afgeschermd (intern) netwerk
> - wanneer je begrijpt wat de impact is  
>
> Structurele oplossing is meestal: server patchen/upgraden, TLS1.2 correct configureren, RDP hardening herstellen, en legacy afhankelijkheden elimineren.

---

## Inhoud

- `RDPFIXSERVER.bat` – **Alleen voor Windows Server 2012 R2** (uitvoeren op de server)
- `RDPFIXCLIENT.bat` – **Client-side workaround** (uitvoeren op de client, meestal niet nodig)

---

## Wat doet het precies?

### 1) RDPFIXSERVER.bat (Windows Server 2012 R2)
Dit script past RDP-instellingen aan op de server zodat clients met “strenge” defaults toch kunnen verbinden.

**Wijzigingen:**

1. **RDP Security Layer downgrade**
   - Registry:
     - `HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp`
       - `SecurityLayer` = `0`
   - Betekenis: forceert RDP “Security Layer” (legacy) i.p.v. TLS/Negotiate.

2. **NLA (Network Level Authentication) uitschakelen**
   - Registry:
     - `HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp`
       - `UserAuthentication` = `0`
   - Betekenis: NLA uit = RDP logon-screen komt eerder/anders; compatibiliteit ↑, security ↓.

3. **TLS 1.0 en TLS 1.1 expliciet inschakelen op de server (SCHANNEL)**
   - Registry:
     - `HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.0\Server`
       - `Enabled` = `1`
     - `HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.1\Server`
       - `Enabled` = `1`
   - Betekenis: staat oudere TLS-versies toe (legacy clients/flows), security ↓.

4. **Herstart RDP service**
   - `net stop termservice`
   - `net start termservice`

✅ Script eindigt met: “SERVER HERSTARTEN AANGERADEN”

---

### 2) RDPFIXCLIENT.bat (Client)
Dit script is bedoeld voor clients die nog steeds niet kunnen verbinden, meestal door CredSSP-hardening of TLS-protocol mismatch.

**Wijzigingen:**

1. **CredSSP downgrade (AllowEncryptionOracle)**
   - Registry:
     - `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\CredSSP\Parameters`
       - `AllowEncryptionOracle` = `0`
   - Betekenis: zet de client in de meest permissieve modus (“vulnerable”) zodat verbinding met oudere/ongepatchte servers weer kan werken.

2. **TLS 1.0 en TLS 1.1 expliciet inschakelen op de client (SCHANNEL)**
   - Registry:
     - `HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.0\Client`
       - `Enabled` = `1`
     - `HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.1\Client`
       - `Enabled` = `1`

3. **Group policy refresh**
   - `gpupdate /force`

✅ Script eindigt met: “CLIENT HERSTARTEN”

---

## Wanneer gebruik je welke?

**Meest voorkomend scenario (aanrader):**
1. Run **`RDPFIXSERVER.bat` op de Server 2012 R2**.
2. Test RDP verbinding opnieuw vanaf je client.
3. Alleen als het nog steeds faalt: run **`RDPFIXCLIENT.bat` op de client**.

---

## Hoe uitvoeren

### Vereisten
- Uitvoeren als **Administrator**
- Bij voorkeur eerst een registry backup / herstelpunt
- Werk bij voorkeur via console/iLO/DRAC/Hyper-V console als RDP al stuk is

### Uitvoeren (server)
1. Kopieer `RDPFIXSERVER.bat` naar de server (2012 R2)
2. Rechtsklik → **Run as administrator**
3. Herstart server (aanbevolen)

### Uitvoeren (client)
1. Kopieer `RDPFIXCLIENT.bat` naar de client
2. Rechtsklik → **Run as administrator**
3. Herstart client

---

## Security impact (eerlijk en duidelijk)

Deze scripts maken je omgeving **significant** minder veilig:
- NLA uitzetten verlaagt bescherming tegen brute force / pre-auth aanvallen
- TLS 1.0/1.1 zijn verouderd en worden in moderne security baselines vaak bewust uitgezet
- CredSSP `AllowEncryptionOracle=0` kan MITM-risico’s verhogen bij RDP-auth

**Gebruik dit alleen als tijdelijke nood-fix** en plan een structurele oplossing (patchen/upgraden).

---

## Rollback / Undo (handmatig)

### Server rollback (aanbevolen defaults herstellen)
Voer als admin (voorbeeld):

- NLA weer aan:
  - `UserAuthentication` terug naar `1`
- SecurityLayer terug naar “negotiate” (meestal):
  - `SecurityLayer` naar `1` (of laat Windows dit beheren via policy)

TLS 1.0/1.1 weer uit:
- Zet `Enabled` naar `0` of verwijder de betreffende `Protocols\TLS x.x\Server` keys.

Herstart daarna `TermService` of reboot.

### Client rollback
- CredSSP terugzetten:
  - Zet `AllowEncryptionOracle` naar `2` (of verwijder de waarde zodat “Not Configured” geldt)
- TLS 1.0/1.1 weer uitzetten:
  - Zet `Enabled` naar `0` of verwijder de betreffende `Protocols\TLS x.x\Client` keys.
- Reboot / `gpupdate /force`

---

## Disclaimer

Deze scripts worden geleverd “as-is”. Jij bent verantwoordelijk voor:
- security impact
- compliance
- change management
- testen en rollback

Gebruik op eigen risico.

---
