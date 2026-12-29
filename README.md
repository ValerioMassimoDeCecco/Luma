# Luma per Tapo (Android) — v1.01

**Luma per Tapo** è un'applicazione Android nativa sviluppata in **Kotlin** e **Jetpack Compose** per controllare le lampadine smart TP-Link Tapo direttamente sulla rete Wi-Fi locale, senza dipendere da server cloud esterni o telemetria.

## Caratteristiche principali (Release 1.01)

- **Widget Interattivo per la Schermata Home**:
  - Controlla direttamente dalla schermata Home di Android **accensione/spegnimento**, **luminosità (`−` / `+`)**, **4 scene rapide** (*Relax*, *Studio*, *Tramonto*, *Sogno*) e **cambio lampadina** senza dover aprire l'app.
  - Design fedele allo stile Luma lavanda e vetro smerigliato, sincronizzato automaticamente con il Tema Chiaro / Scuro dell'app e con il colore reale della lampadina.
- **Supporto Display a 120Hz (High Refresh Rate)**:
  - Negoziazione automatica della modalità display ad alta frequenza di aggiornamento (`120Hz` o superiore) sugli schermi compatibili, mantenendo la risoluzione nativa del pannello.
- **Ricerca automatica sulla rete locale (Discovery LAN)**:
  - **Broadcast UDP Tapo** sulle porte `20002` e `9999` + **scansione parallela della sottorete `/24`** (`KLAP v2 /app/handshake1` e `TPAP discover`).
  - Possibilità di toccare una singola lampadina trovata per compilare automaticamente IP, modello e nome, oppure **selezionare più lampadine con le caselle di spunta** per aggiungerle tutte insieme a una stanza.
- **Persistenza locale automatica di Accesso, Sessione e Stato**:
  - Salvataggio automatico delle credenziali Tapo cifrate sul dispositivo tramite **Android Keystore (`AES-256-GCM`)**, senza necessità di inserire o ricordare frasi segrete manuali.
  - Salvataggio delle sessioni crittografiche attive (**KLAP v2** / **TPAP**, inclusi chiavi, cookie e contatore di sequenza `seq`) e dell'ultimo stato noto della lampadina, con ripristino istantaneo all'apertura dell'app e rinnovo automatico trasparente se la sessione sulla lampadina è scaduta.
- **Protocolli locali diretti**: Supporto nativo per **KLAP v2** (AES-128-CBC + SHA-256 + gestione sessione) e **HTTP TPAP / SPAKE2+** (curva ellittica NIST P-256, HKDF-SHA256 e cifratura autenticata AES-128-CCM).
- **Modelli supportati**: `L510`, `L520`, `L530`, `L535`, `L610`, `L630`, `L900`, `L920`, `L930`.
- **Backup JSON**:
  - Importazione ed esportazione della configurazione della casa in formato JSON (`schema: 1`, compatibile con Luma 2.1).

## Compilazione automatica APK e Release su GitHub (`v1.01`)

Il progetto include il workflow GitHub Actions **`.github/workflows/release-apk.yml`**:
1. Appena esegui il **Push to GitHub** (sul branch `main` / `master`, su un tag `v*` o manualmente dalla scheda *Actions*), GitHub Actions avvia automaticamente la compilazione con **JDK 21**, **Android SDK 36** e **Gradle 9.3.1**.
2. Vengono generati e firmati gli APK installabili:
   - `Luma-per-Tapo-v1.01-release.apk`
   - `Luma-per-Tapo-v1.01-debug.apk`
3. Il workflow pubblica automaticamente la **Release `v1.01`** nella sezione **Releases** del tuo repository GitHub allegando entrambi i file `.apk` pronti da scaricare e installare sullo smartphone, insieme alle note di rilascio di `CHANGELOG.md`.

## Porting desktop (Windows e Linux)

In `desktop/` vive il porting desktop nativo (**Compose Multiplatform**) con la stessa UI e gli
stessi protocolli locali dell'app Android. Le release sono prodotte da GitHub Actions:

| Piattaforma | Workflow | Asset |
| --- | --- | --- |
| Android | `release-apk.yml` | `Luma-per-Tapo-v1.01-*.apk` |
| Windows | `release-windows.yml` | `Luma-per-Tapo-v1.03-setup.exe`, portable `.zip` |
| **Linux** | `release-linux.yml` | **`Luma-per-Tapo-1.0.3-x86_64.AppImage`**, `luma-per-tapo_1.0.3_amd64.deb`, portable `.tar.gz`, `SHA256SUMS.txt` |

### AppImage per Linux

```bash
chmod +x Luma-per-Tapo-1.0.3-x86_64.AppImage
./Luma-per-Tapo-1.0.3-x86_64.AppImage
```

Nessuna installazione e nessun Java da installare: launcher nativo e runtime 21 sono inclusi
nell'AppImage. Su sistemi senza FUSE usare `--appimage-extract-and-run`. Per ricompilarla in
locale: `cd desktop && ./gradlew createDistributable`, poi
`./desktop/packaging/linux/build-appimage.sh` (dettagli in `desktop/README.md`).

