# Stack de Desenvolvimento, CLIs e Apps

Inventário sanitizado das ferramentas e aplicativos usados neste workstation Ubuntu 26.04 LTS — útil como checklist ao configurar uma máquina nova.

---

## 1. Shell & Ferramentas Modernas de Terminal

* **Shell:** `bash` + prompt **`starship`**
* **Navegação, busca e produtividade:**
  * `tmux` (multiplexador de terminal)
  * `fzf` (fuzzy finder)
  * `ripgrep` (`rg`) — busca ultra-rápida em código
  * `fd` — alternativa moderna ao `find`
  * `bat` — `cat` com syntax highlighting
  * `eza` — `ls` moderno com ícones/git
  * `zoxide` — `cd` inteligente
  * `jq` — manipulação de JSON

```bash
sudo apt install -y git gh tmux fzf ripgrep fd-find bat eza zoxide jq starship
```

---

## 2. Runtimes, Containers & Virtualização

* **Node.js:** gerenciado via `nvm` (Node 22 LTS + `npm` + `pnpm`) + `NODE_OPTIONS=--max-old-space-size=8192` em `~/.config/environment.d/96-dev-perf.conf`
* **Python:** `python3` (3.14 no Ubuntu 26.04)
* **Rust:** `rustup` (`rustc` + `cargo`) acelerado com **`mold`** + **`sccache`** em `~/.cargo/config.toml` (`configs/cargo-config.toml`)
* **Git (repos grandes):** `feature.manyFiles=true` (index v4 + `untrackedCache`), `fetch.parallel=0`, `fetch.writeCommitGraph=true`
* **Containers:** `Docker` com rotação de logs (`10m` × 3), `live-restore: true`, `mtu: 1420` (alinhado com VPN) e pools `/24` (`configs/docker-daemon.json`)
* **DNS:** `systemd-resolved` com DoT + `StaleRetentionSec=1d`
* **Virtualização:** `virt-manager` (KVM/QEMU)

---

## 3. IDEs, Navegador & Fluxo de Trabalho

* **AI Workspace / IDE:** **Orca** (`orca-ide`) + **VS Code**
* **Navegador:** **Brave** (configurado com Wayland nativo + Smooth Scrolling)
* **Rede / VPN:** **Tailscale** (+ `tailscale-systray`) e **Wireshark**
* **Cloud & SaaS CLIs:** `aws`, `gcloud`, `sentry`, `twilio`, `stripe`, `eas`
* **Nuvem / Sync:** `rclone` (serviço de usuário para mount em nuvem)

---

## 4. Áudio, Vídeo & Streaming

* **PipeWire + WirePlumber** (com multi-rate `44.1 / 48 / 88.2 / 96 kHz` e `filter-chain.service` para processamento de áudio)
* **`qpwgraph`** — patchbay visual do PipeWire
* **OBS Studio** (Flatpak) — gravação/streaming
* **Cameractrls** (Flatpak) — controle fino de webcam

---

## 5. Gaming

* **Steam**
* **GameMode** (`apt install gamemode` → `gamemoderun %command%`)
* **ProtonUp-Qt** (Flatpak) — gerenciar GE-Proton
* **VRR 160Hz** + **ReBAR 16 GB** + **`kernel.split_lock_mitigate=0`**

---

## 6. Flatpaks Instalados

```bash
flatpak install -y flathub \
  com.github.tchx84.Flatseal \
  com.mattjakeman.ExtensionManager \
  com.obsproject.Studio \
  hu.irl.cameractrls \
  net.davidotek.pupgui2
```

* **Flatseal** — gerenciar permissões de Flatpaks
* **Extension Manager** — gerenciar extensões do GNOME Shell
* **OBS Studio** — gravação/live
* **Cameractrls** — ajustes de webcam
* **ProtonUp-Qt** — versões customizadas do Proton
