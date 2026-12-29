# Changelog

## [Unreleased]

### Added
- **AppImage per Linux (`Luma-per-Tapo-1.0.3-x86_64.AppImage`)**: il porting desktop ora si installa anche su Linux con un singolo file eseguibile e autoconsistente (runtime Java 21 e launcher nativo inclusi, nessuna dipendenza da Java di sistema, credenziali e sessioni cifrate in `~/Luma`). Lo script `desktop/packaging/linux/build-appimage.sh` assembla l'AppDir a partire dall'app-image di jpackage e la impacchetta con `appimagetool` (estratto senza FUSE, quindi funziona anche in CI e nei container).
- **Pacchetto `.deb` e archivio portabile per Linux**: `luma-per-tapo_1.0.3_amd64.deb` (con voce nel menu applicazioni) e `Luma-per-Tapo-1.0.3-linux-x86_64-portable.tar.gz`, con `SHA256SUMS.txt` per la verifica dei download.
- **Workflow `release-linux.yml`**: su `ubuntu-latest` compila l'app-image con JDK 21 + Gradle 9.3.1, genera AppImage/deb/tar.gz e pubblica la Release `v1.03` con tutti gli asset.

### Fixed
- **«StandaloneCoroutine was cancelled» cambiando luminosità, colore o accensione (Linux, Windows e Android)**: `drainQueue()` veniva eseguita dentro la coroutine salvata in `sendTimerJob` e la sua prima istruzione annullava proprio quel job (`sendTimerJob?.cancel()`), cioè sé stessa. La `CancellationException` risultante veniva catturata dal `catch (e: Exception)` del ciclo di invio e mostrata come toast d'errore con il messaggio tecnico del job annullato; se la cancellazione arrivava al `delay` fra due comandi il flag `sending` restava `true` e i comandi successivi non venivano più inviati. Ora il job corrente viene riconosciuto e non annullato (`currentCoroutineContext()[Job]`), il flag `sending` viene ripristinato in un `finally` e **tutti** i `catch` del viewmodel rilanciano le `CancellationException` (`Throwable.rethrowIfCancellation()`) invece di trasformarle in messaggi d'errore.
- **«La stanza non esiste più» al primo salvataggio di una lampadina (Linux, Windows e Android)**: alla prima esecuzione `loadHouse()` costruiva la casa di default con `emptyHouse()` — che genera un id nuovo per la stanza «Casa» — **senza salvarla**. L'interfaccia mostrava quindi l'id di una stanza che al momento del salvataggio non esisteva più nel documento locale, e ogni tentativo di aggiungere una luce falliva (senza alcun modo di rimediare, perché anche il dialogo continuava a proporre quella stanza). Ora la casa di default viene persistita alla prima lettura (e un documento illeggibile viene riparato allo stesso modo); in più il dialogo lampadina ricade sulla prima stanza disponibile se quella di partenza non esiste più.
- **Connessione lampadina dal programma Windows sempre fallita con tutti i campi compilati**: nel porting desktop l'ordine degli argomenti della callback `onSave` del dialog «Aggiungi una lampadina» non coincideva con `LumaDesktopViewModel.saveDevice`, quindi email/modello e password/IP venivano scambiati e la validazione richiedeva sempre «Inserisci email, indirizzo IP e modello». Ora l'ordine è allineato all'app Android e il passaggio avviene con argomenti nominati. (Il percorso di aggiunta multipla con 2+ lampadine selezionate non era interessato.)
- **Rilevamento sottorete su Windows**: dato che le interfacce Windows si chiamano «Wi-Fi»/«Ethernet» (o GUID) invece di `wlan0`/`eth0`, e che gli adattatori virtuali (VMware, VirtualBox, Hyper-V, WSL, Docker, VPN) possono avere indirizzi `192.168.x`, la ricerca poteva sondare la sottorete sbagliata. Ora vengono privilegiate le schede fisiche Wi-Fi/Ethernet reali.
- **Decodifica Base64 tollerante su desktop** (MIME decoder, come `Base64.DEFAULT` su Android) per i payload codificati da lampadina e sessioni salvate.

## [1.02] — 2026-11-20

### Added
- **Design nativo Windows allineato all'APK Android**: Palette cromatica lavanda e vetro smerigliato con orbi atmosferici radiali reattivi, tipografia DM Sans e DM Serif Display, e illustrazioni vettoriali Canvas per la lampada 3D e tutte le icone dell'interfaccia.
- **Tasto di ricerca automatica LAN**: Pulsante dedicato «Cerca luci sulla rete» nella barra superiore, nella striscia di stato LAN e nella selezione luci per scoprire e associare automaticamente le lampadine Tapo senza inserimento manuale dell'IP.
- **Opzioni avanzate per l'Installer Windows (`.exe`)**:
  - Selezione guidata della cartella di destinazione personalizzata durante il setup (`dirChooser`).
  - Creazione collegamenti su Desktop e Menu Start (cartella "Luma").
  - Installazione per-utente (senza richiesta di privilegi elevati UAC).
  - Upgrade UUID stabile per consentire l'aggiornamento automatico e pulito delle versioni successive.
  - Icona dell'applicazione incorporata ad alta risoluzione.
- **Versione portabile Windows (`.zip`)**: Archivio zip autonomo contenente eseguibile nativo e runtime JRE 21 integrato, pronto all'uso senza installazione.

## [1.01] — 2026-11-07

### Added
- **Widget Home Interattivo (`LumaBulbWidgetProvider`)**: Controllo diretto dalla schermata Home di accensione/spegnimento, luminosità (`-20%` / `+20%`), scene rapide (*Relax*, *Studio*, *Tramonto*, *Sogno*) e selezione lampadina senza aprire l'app, con estetica Luma lavanda e vetro (tema chiaro e scuro).
- **Pulsante rapido in-app «Aggiungi widget Home»**: Permette di fissare il widget direttamente sulla schermata Home tramite l'API nativa Android `AppWidgetManager.requestPinAppWidget`.
- **Supporto 120Hz (High Refresh Rate)**: Attivazione automatica della modalità display a 120Hz (o frequenza massima supportata dal pannello alla risoluzione nativa) sugli smartphone e tablet compatibili.
- **Persistenza automatica Accesso e Sessione (`LumaKeystoreVault`)**: Cifratura automatica `AES-256-GCM` tramite Android Keystore per credenziali Tapo, sessioni `KLAP v2` / `TPAP` e stato `LightInfo`.
- **Discovery LAN ibrido (`TapoDiscoveryEngine`)**: Ricerca automatica delle lampadine Tapo sulla rete Wi-Fi tramite Broadcast UDP (`20002` / `9999`) e scansione parallela della sottorete `/24` con aggiunta singola o multipla.
