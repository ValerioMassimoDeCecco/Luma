# Luma per Tapo — Porting Desktop Windows e Linux (v1.03)

Porting **nativo desktop** (Windows e Linux) di **Luma per Tapo**, l'app che controlla le lampadine smart
TP-Link Tapo direttamente sulla rete Wi-Fi locale (senza cloud).

Questo progetto è un **progetto autonomo** che riutilizza il codice di dominio dell'app
Android (**Kotlin + Compose**): i protocolli **KLAP v2** e **TPAP / SPAKE2+**, il motore
di discovery LAN, la cifratura delle credenziali/sessioni e la logica di servizio sono
**portati tal quali** dal progetto Android. La UI è stata ricreata con
**Compose Multiplatform for Desktop**, seguendo lo stesso stile Luma (lavanda e vetro).

> Il progetto Android originale (`app/`) non è stato modificato in alcun modo: il porting
> vive in questo directory `desktop/` ed ha la sua build Gradle autonoma.

## Caratteristiche (stesse dell'app Android)

- **Controllo lampadina**: accensione/spegnimento, luminosità, temperatura bianco
  (Kelvin), colore HSV, 4 scene rapide (*Relax*, *Concentrazione*, *Tramonto*, *Sogno*).
- **Discovery LAN automatica**: broadcast UDP Tapo (porte `20002` / `9999`) + scansione
  parallela della sottorete `/24` (TLAP/KLAP probe), con aggiunta singola o multipla.
- **Protocolli locali diretti**: KLAP v2 (AES-128-CBC + SHA-256) e TPAP (SPAKE2+ su
  curva NIST P-256, HKDF-SHA256, AES-128-CCM) — stessa implementazione crittográfica.
- **Persistenza locale cifrata**: credenziali Tapo e sessioni (KLAP/TPAP) salvate con
  **AES-256-GCM** e chiave maestra generata localmente (nessuna frase segreta manuale).
- **Backup JSON**: import/export della configurazione della casa (schema 1, compatibile
  con Luma 2.1).
- Modelli supportati: `L510`, `L520`, `L530`, `L535`, `L610`, `L630`, `L900`, `L920`, `L930`.

## Requisiti

- **JDK 21**
- Gradle 9.3.1 (wrapper incluso in `desktop/gradlew`)

## Compilazione

```bash
cd desktop
./gradlew run                 # avvia l'app in modalità sviluppo
./gradlew packageUberJarForCurrentOS   # crea il fat jar eseguibile
```

Su **Windows**, per generare la distribuzione nativa:

```powershell
cd desktop
.\gradlew.bat createDistributable     # app-image con exe lanciatore + JRE bundled
.\gradlew.bat packageDistributionForCurrentOS   # package (Exe) su Windows
```

Su **Linux** (AppImage e pacchetto `.deb`):

```bash
cd desktop
./gradlew createDistributable        # app-image con launcher nativo + JRE bundled
./gradlew packageDeb                 # pacchetto .deb (facoltativo)

cd .. && ./desktop/packaging/linux/build-appimage.sh
# -> dist/Luma-per-Tapo-1.0.3-x86_64.AppImage
```

## AppImage per Linux

Compose Desktop non produce direttamente il formato `.AppImage`: lo script
**`desktop/packaging/linux/build-appimage.sh`** prende l'app-image di `jpackage`
(che contiene già launcher e runtime Java 21) e la dispone in un AppDir secondo
le specifiche AppImage (`AppRun`, `luma.desktop`, icona, `.DirIcon`), poi la
impacchetta con `appimagetool`.

```bash
./desktop/packaging/linux/build-appimage.sh --help          # tutte le opzioni
./desktop/packaging/linux/build-appimage.sh --app-image DIR --out-dir OUT
```

- L'`appimagetool` viene scaricato da GitHub e **estratto** (`--appimage-extract`),
  quindi non serve FUSE (utile in CI e nei container).
- Il file prodotto è autoconsistente: non richiede Java installato e usa la
  stessa cartella dati dell'app Windows/Linux (`~/Luma`).
- Dipendenze di build su Debian/Ubuntu: `squashfs-tools`, `file`, `fakeroot`.

Per usare l'AppImage:

```bash
chmod +x Luma-per-Tapo-1.0.3-x86_64.AppImage
./Luma-per-Tapo-1.0.3-x86_64.AppImage
# su sistemi senza FUSE:
./Luma-per-Tapo-1.0.3-x86_64.AppImage --appimage-extract-and-run
```

## Installer exe (CI)

Il workflow **`.github/workflows/release-windows.yml`** (runner `windows-latest`):

1. Costruisce il fat jar dell'app con Gradle.
2. Assembla l'**app-image** e genera l'**installer nativo `Luma Setup 1.01.exe`**
   con **`jpackage`** (includeto nel JDK, bundlerà un JRE autonomo: niente Java da
   installare a parte l'app).
3. Pubblica nella **Release `v1.01`** di GitHub:
   - `Luma-per-Tapo-v1.01-setup.exe` — installer nativo (eseguo e installa)
   - `Luma-per-Tapo-v1.01-windows-portable.zip` — versione portable (exe + runtime)

Per rigenerare manualmente: scheda **Actions** → *Build Windows App & Publish Release v1.03*
→ *Run workflow*.

## Release Linux (CI)

Il workflow **`.github/workflows/release-linux.yml`** (runner `ubuntu-latest`):

1. Compila l'app-image nativa con **JDK 21**, **Gradle 9.3.1** e `jpackage`.
2. Genera l'**AppImage** con `desktop/packaging/linux/build-appimage.sh`, più il
   pacchetto **`.deb`** e l'archivio portabile **`.tar.gz`**, con `SHA256SUMS.txt`.
3. Pubblica nella **Release `v1.03`** di GitHub:
   - `Luma-per-Tapo-1.0.3-x86_64.AppImage` — file singolo, nessuna installazione
   - `luma-per-tapo_1.0.3_amd64.deb` — pacchetto Debian/Ubuntu
   - `Luma-per-Tapo-1.0.3-linux-x86_64-portable.tar.gz` — versione portabile
   - `SHA256SUMS.txt` — checksum SHA-256 degli asset

Per rigenerare manualmente: scheda **Actions** → *Build Linux AppImage & Publish Release*
→ *Run workflow*.

## Risoluzione dei problemi di connessione (Windows)

Se la lampadina viene trovata ma il salvataggio/connettività fallisce, verifica:

1. **Stessa rete**: il PC deve essere collegato (Wi-Fi o Ethernet) alla **stessa rete
   locale** della lampadina. Se il router usa bande separate, collega entrambi alla
   stessa banda/rete (es. non `Casa_5G` per il PC e `Casa` per la lampadina, se sono
   isolate tra loro).
2. **Firewall di Windows**: alla prima ricerca in rete, consenti a Luma l'accesso alle
   **reti private** nella finestra del Firewall di Windows. Se l'hai bloccata, rimuovila
   dal blocco: *Impostazioni → Privacy e sicurezza → Firewall di Windows → App consentite*
   → consenti «Luma» per il profilo **Privato**.
3. **Isolamento Wi-Fi (AP/client isolation)**: se attivi l'isolamento dei client sul
   router, PC e lampadina non possono comunicare. Disattivalo o usa la rete principale.
4. **Sottorete corretta**: nel pannello «Scopri sulla rete locale» il prefisso (es.
   `192.168.1`) deve corrispondere alla rete del PC (controllabile con `ipconfig` su
   Windows). Se il PC ha adattatori virtuali (VMware, VirtualBox, Hyper-V, WSL, VPN),
   Luma ora privilegia la scheda Wi-Fi/Ethernet fisica: in caso di dubbio correggi il
   prefisso a mano prima della ricerca.
5. **Credenziali**: email e password devono essere quelle dell'**account TP-Link/Tapo**
   associato alla lampadina (stesse usate dall'app Tapo). La password non viene salvata
   prima di una connessione riuscita.

## Cosa non è incluso (specifico Android)

- Widget Home Android e modalità 120Hz (specifiche della piattaforma mobile).
- Android Keystore: sostituito da un vault AES-256-GCM locale equivalente.
