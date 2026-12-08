# Kernel, Memória, NVMe e Rede

Detalhes técnicos de cada otimização de baixo nível aplicada neste setup.

---

## 1. Kernel & Latência

### `preempt=full` (GRUB)
* **O que faz:** Em kernels modernos com `CONFIG_PREEMPT_DYNAMIC=y`, ativa preempção total do kernel em vez do modo `lazy`/`voluntary`.
* **Por que importa:** Garante que o compositor (GNOME Shell em 160Hz), entrada de mouse/teclado e áudio PipeWire tenham prioridade imediata mesmo quando builds, Docker ou testes estiverem saturando todos os núcleos da CPU.

### `pcie_aspm.policy=performance` (GRUB)
* **O que faz:** Desativa estados agressivos de economia de energia no barramento PCIe (Active State Power Management).
* **Por que importa:** Em PC desktop ligado na tomada, elimina micro-latências de *wake-up* na GPU, NVMes e controladoras USB.

### `kernel.nmi_watchdog = 0`
* **O que faz:** Desativa o watchdog periódico de interrupções NMI usado apenas para depuração de travamentos duros de kernel.
* **Por que importa:** Remove interrupções de hardware periódicas desnecessárias em todos os núcleos.

### `kernel.split_lock_mitigate = 0`
* **O que faz:** Desativa a penalidade artificial de desempenho em instruções x86 desalinhadas (*split locks*).
* **Por que importa:** Evita quedas bruscas de FPS em alguns jogos rodando via Proton/Wine.

---

## 2. Memória, ZRAM e MGLRU

### ZRAM (`systemd-zram-generator`)
* **Configuração:** `4 GB` (`min(ram / 2, 8192)`), compressão `zstd`, `swap-priority = 100` (acima do swap em disco).
* **Por que importa:** Se o sistema precisar paginar memória, comprime páginas na própria RAM em vez de travar o desktop escrevendo no SSD.

### `vm.page-cluster = 0`
* **Por que importa:** O padrão (`3` = lotes de 8 páginas) existe para otimizar leitura sequencial em disco mecânico/SSD. Com ZRAM em RAM (acesso aleatório instantâneo), ler 1 página por vez (`0`) reduz latência e uso de CPU.

### `vm.watermark_boost_factor = 0` e `vm.compaction_proactiveness = 0`
* **Por que importa:** Evita que `kswapd` e a compactação proativa de memória disparem em segundo plano durante uso intenso/jogos, prevenindo micro-stutters em desktops com muita RAM (84 GB).

### `vm.dirty_background_bytes = 67108864` (64 MB) e `vm.dirty_bytes = 268435456` (256 MB)
* **Por que importa:** Em máquinas com 64–84 GB de RAM, o padrão em porcentagem (`10%`/`20%`) acumula **8 a 16 GB** de escrita pendente antes de despejar no NVMe de uma vez. Valores fixos em bytes mantêm a escrita suave e constante.

### `vm.swappiness = 10` e `vm.vfs_cache_pressure = 50`
* **Por que importa:** Mantém dados ativos e cache de diretório/inodes na RAM pelo máximo de tempo possível (ótimo para repositórios grandes com dezenas de milhares de arquivos).

### MGLRU (`0x0007`)
* Já vem ativo por padrão no Kernel 7.0 (`cat /sys/kernel/mm/lru_gen/enabled`).

---

## 3. NVMe e Filesystem

### `noatime` em `/etc/fstab`
* **O que faz:** Impede o ext4 de gravar o timestamp de último acesso (`atime`) a cada leitura de arquivo.
* **Por que importa:** Menos escrita nos NVMes e leitura mais rápida em `git`, `node_modules`, builds e indexadores.

### `fs.inotify` para desenvolvimento
* `fs.inotify.max_user_watches = 524288`
* `fs.inotify.max_user_instances = 1024`
* Evita erro `ENOSPC` em watchers do Angular, NestJS, Vite, VS Code e containers.

---

## 4. Rede

* `net.core.default_qdisc = fq` + `net.ipv4.tcp_congestion_control = bbr`
* `net.ipv4.tcp_slow_start_after_idle = 0` (mantém conexões intermitentes rápidas)
* `net.ipv4.tcp_fastopen = 3` (cliente e servidor)
* `net.ipv4.tcp_mtu_probing = 1` (evita stalls de MTU em VPN/Tailscale)
* `net.core.rmem_max = 16777216` e `net.core.wmem_max = 16777216` (buffers de 16 MB)

---

## Como Reverter

```bash
# Sysctl
sudo rm -f /etc/sysctl.d/99-desktop-responsiveness.conf
sudo sysctl --system

# ZRAM
sudo systemctl stop systemd-zram-setup@zram0.service
sudo rm -f /etc/systemd/zram-generator.conf

# GRUB e fstab (restaurar backup criado pelo script 05)
# sudo cp /etc/default/grub.bak-* /etc/default/grub && sudo update-grub
# sudo cp /etc/fstab.bak-* /etc/fstab
```
