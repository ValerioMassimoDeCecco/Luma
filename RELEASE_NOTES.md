## Luma per Tapo v1.03 — build nativa per Linux (AppImage & DEB) e Windows

Porting desktop di **Luma per Tapo**: scopri e controlla le lampadine smart TP-Link Tapo
direttamente sulla rete locale, senza cloud e senza telemetria. Credenziali, sessioni
(KLAP v2 / TPAP) e ultimo stato sono cifrati in locale con **AES-256-GCM**.

### 🐧 Linux (novità di questa release)

| Asset | Note |
| --- | --- |
| `Luma-per-Tapo-1.0.3-x86_64.AppImage` | **AppImage portabile a file singolo** (consigliata) |
| `luma-per-tapo_1.0.3_amd64.deb` | Pacchetto Debian/Ubuntu con voce nel menu applicazioni |
| `Luma-per-Tapo-1.0.3-linux-x86_64-portable.tar.gz` | Archivio portabile (app-image + JRE 21) |
| `SHA256SUMS.txt` | Checksum SHA-256 di tutti gli asset |

```bash
chmod +x Luma-per-Tapo-1.0.3-x86_64.AppImage
./Luma-per-Tapo-1.0.3-x86_64.AppImage
```

Se la tua distribuzione non ha FUSE attivo (container, alcune VM):

```bash
./Luma-per-Tapo-1.0.3-x86_64.AppImage --appimage-extract-and-run
```

Pacchetto Debian/Ubuntu:

```bash
sudo apt install ./luma-per-tapo_1.0.3_amd64.deb
luma-per-tapo
```

Requisiti: Linux **x86_64** con glibc ≥ 2.31 (Ubuntu 20.04+, Debian 11+, Fedora 32+).
Il runtime Java 21 e il launcher nativo sono **inclusi**: non serve installare Java.

### 🪟 Windows

| Asset | Note |
| --- | --- |
| `Luma-per-Tapo-v1.03-setup.exe` | Installer nativo (cartella personalizzata, collegamenti Desktop/Menu Start) |
| `Luma-per-Tapo-v1.03-windows-portable.zip` | Versione portabile (exe + runtime JRE 21) |

### Note comuni

- PC e lampadine devono stare sulla **stessa rete locale**; se la lampadina non viene
  trovata, verifica che il router non abbia l'isolamento client attivo e consenti a Luma
  l'accesso alle reti private nel firewall.
- Dati locali in `~/Luma` (`luma_storage.json`): nessun account, nessun server esterno.
- Modelli supportati: `L510`, `L520`, `L530`, `L535`, `L610`, `L630`, `L900`, `L920`, `L930`.
- 🐛 In questa release: corretto lo scambio dei campi email/modello/password/IP che
  impediva la connessione dal programma Windows; migliorato il rilevamento della
  sottorete quando sono presenti schede di rete virtuali; decodifica Base64 tollerante.

### Verifica del download

```bash
sha256sum -c SHA256SUMS.txt --ignore-missing
```

Note di rilascio complete in [`CHANGELOG.md`](https://github.com/ValerioMassimoDeCecco/Luma/blob/main/CHANGELOG.md).
