# Áudio, GNOME 50 e Dinâmica de Uso

---

## 1. PipeWire Multi-Rate (Sem Resampling Forçado)

Por padrão, o PipeWire fixa a taxa de amostragem em `48000 Hz`, forçando *resampling* em músicas `44.1 kHz` ou Hi-Res (`88.2 / 96 kHz`).

Arquivo: `~/.config/pipewire/pipewire.conf.d/10-rates.conf`
```text
context.properties = {
    default.clock.allowed-rates = [ 44100 48000 88200 96000 ]
}
```

### Zero Estalos / Pops ao Acordar o Áudio + Prioridade Realtime
* **WirePlumber (`~/.config/wireplumber/wireplumber.conf.d/52-disable-suspend.conf`):** define `session.suspend-timeout-seconds = 0` para impedir que o headset/microfone USB entre em suspensão após 5s de silêncio.
* **Limites Realtime:** usuário adicionado aos grupos `pipewire` e `gamemode` (`sudo usermod -aG pipewire,gamemode "$USER"`), ativando `/etc/security/limits.d/25-pw-rlimits.conf` (`rtprio 95`, `nice -19`, `4 GiB memlock`) e `10-gamemode.conf` (`nice -10`).

---

## 2. GNOME 50 Responsivo em 160Hz

* **Perfil de energia:** `powerprofilesctl set performance` (elimina downclock agressivo da CPU entre frames em desktop ligado na tomada).
* **Teclado mais ágil:**
  * `org.gnome.desktop.peripherals.keyboard delay = 230` (padrão: `500ms`)
  * `org.gnome.desktop.peripherals.keyboard repeat-interval = 20` (padrão: `30ms`)
* **`Alt+Tab` focado no workspace atual:** `org.gnome.shell.app-switcher current-workspace-only = true`
* **Overview mais rápida:** desativados `snapd-search-provider` e `web-search-provider`.
* **Polling de extensões:** `Vitals` ajustado para atualizar a cada `4s` (reduz risco de micro-stutter síncrono no compositor a 160Hz).
* **Visual dinâmico:** `Blur my Shell` (Overview, dock e top bar) + `Just Perfection` (`animation=4`).
* **Limpeza automática:** lixeira e arquivos temporários limpos automaticamente após 30 dias (`org.gnome.desktop.privacy`).

---

## 3. Logs (`systemd-journald`)

Sem limite explícito, `/var/log/journal` cresce facilmente para gigabytes.

Arquivo: `/etc/systemd/journald.conf.d/size.conf`
```ini
[Journal]
SystemMaxUse=200M
```

---

## 4. Gaming (Steam / Proton / Kernel 7.0 `ntsync`)

* **`ntsync` (Kernel 7.0):** módulo carregado no boot (`/etc/modules-load.d/ntsync.conf`) com regra `/etc/udev/rules.d/99-ntsync.rules` (`MODE="0666"`) — sincronização NT nativa no kernel para Proton/Wine com menos overhead de CPU.
* **`gamemode`** + **`mangohud`** instalados (`gamemoderun %command%` ou `MANGOHUD=1 gamemoderun %command%`).
* Combinado com **VRR 160Hz**, **ReBAR ativo**, **`preempt=full`**, **THP `defer+madvise`** e **`kernel.split_lock_mitigate=0`**.
