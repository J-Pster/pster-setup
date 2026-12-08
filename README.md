# pster-linux-otimizations

Coleção de otimizações práticas, documentadas e reproduzíveis para desktop Linux focado em **fluidez (160Hz + VRR)**, **baixa latência**, **nitidez de fontes em monitores mistos (100% + 4K 150% vertical)** e **produtividade para dev + gaming**.

Sem placebo: cada ajuste aqui foi validado na prática e vem com script idempotente, explicação técnica e forma simples de reverter.

---

## Hardware & Stack de Referência

| Componente | Spec |
| :--- | :--- |
| **OS** | Ubuntu 26.04 LTS (GNOME 50 Wayland) |
| **Kernel** | Linux 7.0 (`amd-pstate-epp`, MGLRU, `CONFIG_PREEMPT_DYNAMIC`) |
| **CPU** | AMD Ryzen 7 5700X3D (8C/16T) |
| **GPU** | NVIDIA GeForce RTX 4070 SUPER (`nvidia-open`, ReBAR 16 GB) |
| **RAM** | 84 GB + ZRAM 4 GB (`zstd`) |
| **Armazenamento** | 2× NVMe (Kingston KC3000 2 TB + WD_BLACK SN770 1 TB) |
| **Monitores** | LG UltraWide 34" 3440×1440 @ 160Hz VRR (100%) + AOC 27" 4K @ 60Hz vertical (150%) + HUD secundário 960×640 |

---

## Estrutura do Repositório

```text
pster-linux-otimizations/
├── README.md
├── configs/
│   ├── 10-rates.conf                    # PipeWire multi-rate (44.1 / 48 / 88.2 / 96 kHz)
│   ├── 60-dev-inotify.conf              # inotify watches/instances para IDEs e builds
│   ├── 90-font-rendering.conf           # FreeType stem darkening + Electron Wayland
│   ├── 95-wayland-gpu.conf              # NVDEC VA-API + Qt Wayland + GTK4 Vulkan
│   ├── 99-bbr.conf                      # TCP BBR + fq + no slow start after idle
│   ├── 99-desktop-responsiveness.conf   # ZRAM, dirty_bytes, nmi_watchdog, TCP fastopen/buffers
│   ├── 99-splitlock.conf                # Split-lock mitigate off (gaming/Proton)
│   ├── fonts.conf                       # Fontconfig grayscale + Inter + fallbacks limpos
│   ├── journald-size.conf               # Limite de 200 MB para logs do systemd
│   └── zram-generator.conf              # Swap comprimida na RAM (zstd, prioridade 100)
├── docs/
│   ├── audio-desktop-ux.md              # PipeWire, GNOME 50, teclado, extensões, GameMode
│   ├── display-fonts-wayland.md         # Matemática PPI, grayscale vs RGB vertical, VRR, Wayland
│   └── kernel-memory-network.md         # Kernel preempt=full, MGLRU, ZRAM, NVMe, TCP BBR
└── scripts/
    ├── audit.sh                         # Diagnóstico read-only do estado atual do sistema
    ├── 01-sysctl-and-zram.sh            # Kernel sysctl + ZRAM + limites dev/rede
    ├── 02-fonts-and-wayland.sh          # Fontes, fontconfig, environment.d, Brave, Flatpak, VA-API
    ├── 03-gnome-and-ux.sh               # Perfil performance, teclado, limpeza, Alt+Tab, Vitals
    ├── 04-pipewire-and-journald.sh      # PipeWire multi-rate + cap do journald
    ├── 05-grub-and-nvme.sh              # preempt=full, pcie_aspm=performance, noatime (com backup)
    └── apply-all.sh                     # Executa tudo na ordem (com confirmação no GRUB/fstab)
```

---

## Como Usar

### 1. Auditar o estado atual (somente leitura)
```bash
./scripts/audit.sh
```

### 2. Aplicar módulos individualmente
```bash
./scripts/01-sysctl-and-zram.sh
./scripts/02-fonts-and-wayland.sh
./scripts/03-gnome-and-ux.sh
./scripts/04-pipewire-and-journald.sh
./scripts/05-grub-and-nvme.sh   # faz backup de /etc/fstab e /etc/default/grub antes
```

### 3. Ou aplicar tudo de uma vez
```bash
./scripts/apply-all.sh
```

> **Nota:** Mudanças de GRUB (`preempt=full`, `pcie_aspm.policy=performance`) e variáveis de sessão em `~/.config/environment.d/` entram em vigor após reiniciar o PC.

---

## Resumo dos Principais Ganhos

* **Fluidez em 160Hz:** `preempt=full`, `powerprofilesctl performance`, `VRR`, `GSK_RENDERER=vulkan`, `kernel.nmi_watchdog=0`, `pcie_aspm.policy=performance`, `Vitals` com polling de 4s.
* **Memória e I/O sem engasgos:** ZRAM 4 GB (`zstd`) com `vm.page-cluster=0`, `vm.watermark_boost_factor=0`, `vm.compaction_proactiveness=0`, `vm.dirty_bytes=256 MB`, NVMe em `noatime`, `journald` limitado a 200 MB.
* **Nitidez em monitores mistos (100% + 4K 150% vertical):** `grayscale` + *FreeType stem darkening* (elimina *color fringing* no monitor rotacionado), `Inter` + `Carlito`/`Caladea` (Calibri/Cambria) + `JetBrainsMono Nerd Font`, Brave/Electron/Qt/Flatpak em Wayland nativo, NVDEC por hardware (`nvidia-vaapi-driver`).
* **Áudio e Rede:** PipeWire multi-rate (`44.1 / 48 / 88.2 / 96 kHz` sem resampling), TCP `BBR` + `fq` + `tcp_fastopen=3` + `tcp_mtu_probing=1` + buffers de 16 MB.

Veja os detalhes completos e comandos de reversão em [`docs/`](docs/).
