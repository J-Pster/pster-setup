# pster-setup

Documentação viva e scripts reproduzíveis do meu setup desktop no **Ubuntu 26.04 LTS** — cobrindo criptografia de disco (LUKS2 + FIDO2/YubiKey), boot instantâneo, otimizações de kernel/GPU/memória/NVMe, nitidez de fontes em monitores mistos (100% + 4K 150% vertical), áudio PipeWire, GNOME 50 e stack completa de desenvolvimento e gaming.

Feito para servir tanto como referência pública quanto como guia pessoal para recriar este PC do zero no futuro (sem nenhum segredo, chave, serial ou identificador sensível).

---

## Hardware & Sistema

| Componente | Spec |
| :--- | :--- |
| **OS** | Ubuntu 26.04 LTS (*Resolute Raccoon*) — GNOME 50 Wayland |
| **Kernel** | Linux 7.0 (`amd-pstate-epp`, MGLRU, `preempt=full`, `pcie_aspm.policy=performance`) |
| **CPU** | AMD Ryzen 7 5700X3D (8C/16T) |
| **GPU** | NVIDIA GeForce RTX 4070 SUPER (`nvidia-open`, ReBAR 16 GB, NVDEC VA-API) |
| **RAM** | 84 GB + ZRAM 4 GB (`zstd`) |
| **Armazenamento** | 2× NVMe — WD_BLACK SN770 1 TB (sistema, LUKS2 + LVM) + Kingston KC3000 2 TB (LUKS2) |
| **Criptografia** | Full-disk encryption LUKS2 + desbloqueio via chave FIDO2/YubiKey (`fido2-device=auto`) + fallback por passphrase |
| **Monitores** | LG UltraWide 34" 3440×1440 @ 160Hz VRR (100%) + AOC 27" 4K @ 60Hz vertical (150%) + HUD secundário 960×640 |

---

## Guias de Referência (`docs/`)

1. **[Criptografia de Disco & Boot](docs/disk-encryption-and-boot.md)** — Particionamento LUKS2 + LVM, desbloqueio com FIDO2/YubiKey (`systemd-cryptenroll`), GRUB instant boot e USB sem autosuspend.
2. **[Kernel, Memória, NVMe & Rede](docs/kernel-memory-network.md)** — `preempt=full`, `pcie_aspm=performance`, ZRAM `zstd` (`page-cluster=0`), `dirty_bytes`, `noatime`, `inotify`, `split_lock_mitigate=0`, TCP `BBR` + `fq` + `fastopen` + buffers de 16 MB.
3. **[Telas, Fontes, Wayland & GPU](docs/display-fonts-wayland.md)** — Matemática de PPI (100% + 4K 150% vertical), `grayscale` + *FreeType stem darkening*, `Inter`/`Carlito`/`Caladea`/`JetBrainsMono`, Wayland nativo (Brave, Electron, Qt, GTK4 Vulkan, Flatpak), NVDEC e VRR 160Hz.
4. **[Áudio, GNOME 50 & UX](docs/audio-desktop-ux.md)** — PipeWire multi-rate (`44.1 / 48 / 88.2 / 96 kHz`), `filter-chain`, teclado ágil, perfil `performance`, `journald` em 200 MB e GameMode.
5. **[Extensões GNOME & Workflow](docs/gnome-extensions-and-workflow.md)** — Extensões instaladas, ajustes anti-stutter em 160Hz e workflow multimonitor.
6. **[Stack de Dev, CLIs & Apps](docs/dev-stack-and-apps.md)** — Ferramentas de terminal, runtimes, IDEs, Flatpaks, serviços de usuário e checklist de instalação limpa.

---

## Estrutura do Repositório

```text
pster-setup/
├── README.md
├── configs/
│   ├── 10-rates.conf                    # PipeWire multi-rate (44.1 / 48 / 88.2 / 96 kHz)
│   ├── 52-disable-suspend.conf          # WirePlumber sem suspensão após 5s (zero estalos)
│   ├── 60-dev-inotify.conf              # inotify watches/instances para IDEs e builds
│   ├── 90-font-rendering.conf           # FreeType stem darkening + Electron Wayland
│   ├── 95-wayland-gpu.conf              # NVDEC VA-API + Qt Wayland + GTK4 Vulkan
│   ├── 96-dev-perf.conf                 # NODE_OPTIONS 8 GB V8 heap
│   ├── 99-bbr.conf                      # TCP BBR + fq + no slow start after idle
│   ├── 99-desktop-responsiveness.conf   # ZRAM, dirty_bytes, nmi_watchdog, TCP fastopen/buffers
│   ├── 99-instant-boot.cfg              # GRUB sem delay (timeout 0, sem os-prober)
│   ├── 99-ntsync.rules                  # Regra udev /dev/ntsync (Kernel 7.0 gaming)
│   ├── 99-splitlock.conf                # Split-lock mitigate off (gaming/Proton)
│   ├── 99-thp-defrag.conf               # THP defrag=defer+madvise (menos micro-stutters)
│   ├── cargo-config.toml                # Rust com linker mold + sccache
│   ├── docker-daemon.json               # Rotação de logs, live-restore, MTU 1420, pools /24
│   ├── fonts.conf                       # Fontconfig grayscale + Inter + JetBrainsMono + fallbacks
│   ├── journald-size.conf               # Limite de 200 MB para logs do systemd
│   └── zram-generator.conf              # Swap comprimida na RAM (zstd, prioridade 100)
├── docs/
│   ├── audio-desktop-ux.md
│   ├── dev-stack-and-apps.md
│   ├── disk-encryption-and-boot.md
│   ├── display-fonts-wayland.md
│   ├── gnome-extensions-and-workflow.md
│   └── kernel-memory-network.md
└── scripts/
    ├── audit.sh                         # Diagnóstico read-only do estado atual do sistema
    ├── 01-sysctl-and-zram.sh            # Sysctl, ZRAM, THP, ntsync, grupos, Git, Rust, Docker
    ├── 02-fonts-and-wayland.sh          # Fontes, GTK4 manual, Mutter, Wayland, VA-API, Brave, Flatpak
    ├── 03-gnome-and-ux.sh               # Perfil performance, teclado, limpeza, Alt+Tab, Vitals
    ├── 04-pipewire-and-journald.sh      # PipeWire multi-rate, WirePlumber anti-pop e journald
    ├── 05-grub-and-nvme.sh              # GRUB, fstab noatime, LUKS2 NVMe flags + dracut, ext4 1%, boot
    └── apply-all.sh                     # Executa tudo na ordem (com confirmação no GRUB/fstab)
```

---

## Como Reproduzir em um PC Novo

```bash
git clone https://github.com/J-Pster/pster-setup.git
cd pster-setup

# 1. Ver estado atual do sistema (somente leitura)
./scripts/audit.sh

# 2. Aplicar todas as otimizações (ou rodar cada script individualmente)
./scripts/apply-all.sh
```

> **Nota:** Mudanças de GRUB (`preempt=full`, `pcie_aspm.policy=performance`), variáveis em `~/.config/environment.d/` e extensões recém-instaladas entram em vigor após reiniciar o PC.
