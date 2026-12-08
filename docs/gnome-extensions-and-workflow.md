# Extensões GNOME 50 & Workflow

Configuração visual e funcional do GNOME 50 Wayland para trabalhar com 3 telas sem perder a fluidez dos 160Hz.

---

## 1. Extensões Ativas

| Extensão | Função | Ajuste recomendado |
| :--- | :--- | :--- |
| **Tiling Shell** (`tilingshell@ferrarodomenico.com`) | Tiling avançado estilo FancyZones para UltraWide e monitor vertical | Layouts dedicados para 3440×1440 e 1440×2560 |
| **Just Perfection** (`just-perfection-desktop@just-perfection`) | Controle fino de UI e velocidade das animações | `animation=4` (rápido e responsivo em 160Hz) |
| **Blur my Shell** (`blur-my-shell@aunetx`) | Blur na Overview, painel superior e dock | Manter blur dinâmico de janelas/apps **desligado** para zero overhead |
| **Vitals** (`Vitals@CoreCoding.com`) | Sensores de temperatura/rede na barra superior | `update-time=4` (4s evita micro-stutter síncrono no compositor) |
| **Caffeine** (`caffeine@patapon.info`) | Impede suspensão/bloqueio quando necessário | Toggle rápido na barra |
| **Clipboard Indicator** (`clipboard-indicator@tudmotu.com`) | Histórico da área de transferência | — |
| **Tray Drawer** (`tray-drawer@igorcardosoy`) | Organiza ícones de bandeja | — |
| **GSConnect** (`gsconnect@andyholmes.github.io`) | Integração com celular (KDE Connect no GNOME) | — |

### Extensões padrão desativadas (para Overview mais rápida)
* `snapd-search-provider@canonical.com`
* `web-search-provider@ubuntu.com`

---

## 2. Workflow Multimonitor

* **Tela Principal (LG UltraWide 34" @ 160Hz VRR, 100%):** IDE, navegador, trabalho principal e jogos.
* **Tela Lateral (AOC 27" 4K vertical @ 60Hz, 150%):** terminais, logs, docs, chat e code review — mesmo PPI efetivo (~109 PPI) do LG.
* **Tela 3 (HUD secundário 960×640 @ 60Hz, 100%):** `usb-dashboard` rodando como `systemd --user` service exibindo métricas do PC e integrações em tempo real.

---

## 3. Comportamento de Janelas & Input

* **`Alt+Tab`:** restrito ao workspace atual (`org.gnome.shell.app-switcher current-workspace-only = true`).
* **Teclado:** repetição rápida (`delay = 230ms`, `repeat-interval = 20ms`).
* **Mouse:** perfil `default` (aceleração padrão do GNOME — evitar `flat` se você já está acostumado com a curva padrão).
* **Centralizar novas janelas:** `org.gnome.mutter center-new-windows = true`.
