# Telas, Fontes, Wayland e GPU (NVIDIA)

Guia de nitidez e fluidez para setups com monitores de densidades diferentes (ex.: UltraWide 1440p em 100% + 4K vertical em 150%).

---

## 1. Matemática de Escala (PPI)

| Monitor | Resolução Física | Escala | Área Lógica | PPI Efetivo |
| :--- | :--- | :--- | :--- | :--- |
| LG UltraWide 34" | 3440×1440 @ 160Hz | **100%** | 3440×1440 | ~109 PPI |
| AOC 27" 4K (vertical) | 3840×2160 @ 60Hz | **150%** | 1440×2560 | ~109 PPI |

Com 150% no 27" 4K, o tamanho físico de janelas e fontes fica praticamente idêntico ao UltraWide 34" em 100%.

---

## 2. Por que `grayscale` em vez de subpixel `rgb`?

* O antialiasing subpixel (`rgba = rgb`) assume subpixels organizados **horizontalmente** (R-G-B).
* Quando um monitor está **rotacionado 90° (vertical)**, os subpixels físicos ficam na vertical — forçar `rgb` horizontal causa *color fringing* (bordinha colorida/borrada nas letras).
* Combinar **`grayscale`** (`rgba = none` no `fontconfig`) com **FreeType stem darkening** (`FREETYPE_PROPERTIES=cff:no-stem-darkening=0 autofitter:no-stem-darkening=0`) entrega texto limpo, encorpado e consistente em ambos os monitores (estilo macOS).

---

## 3. Fontes Recomendadas

* **UI / Sans-serif:** `Inter` (`fonts-inter`, `fonts-inter-variable`) — mapeada também para `Segoe UI`, `-apple-system`, `BlinkMacSystemFont` e `system-ui`.
* **Monospace:** `JetBrainsMono Nerd Font` (instalada em `~/.local/share/fonts`).
* **Compatibilidade Web/Office:**
  * `ttf-mscorefonts-installer` (Arial, Times New Roman, Verdana, Georgia, Courier New, Impact, etc.)
  * `fonts-crosextra-carlito` (equivalente métrico exato de **Calibri**)
  * `fonts-crosextra-caladea` (equivalente métrico exato de **Cambria**)

---

## 4. Wayland Nativo em Todos os Ecossistemas

Apps rodando em XWayland podem parecer levemente borrados em escala fracionária (150%). Para garantir Wayland nativo:

* **Electron (VS Code, Discord, Orca, etc.):** `ELECTRON_OZONE_PLATFORM_HINT=auto`
* **Qt (Wireshark, qpwgraph, etc.):** `QT_QPA_PLATFORM=wayland;xcb`
* **GTK4 (Nautilus, Settings, etc.):** `GSK_RENDERER=vulkan`
* **Brave / Chromium:** override em `~/.local/share/applications/brave-browser.desktop` com:
  ```text
  --ozone-platform-hint=auto --enable-features=SmoothScrolling
  ```
* **Flatpak:**
  ```bash
  flatpak override --user --filesystem=xdg-config/fontconfig:ro --env=ELECTRON_OZONE_PLATFORM_HINT=auto
  ```

---

## 5. NVIDIA Wayland + NVDEC + VRR

* **Kernel module:** `nvidia-open` + `nvidia_drm.modeset=1 nvidia_drm.fbdev=1`
* **Shader cache:** `__GL_SHADER_DISK_CACHE_SIZE=10000000000` (10 GB)
* **Decodificação de vídeo por hardware (NVDEC):** pacote `nvidia-vaapi-driver` + `LIBVA_DRIVER_NAME=nvidia` + `NVD_BACKEND=direct`.
* **VRR (Adaptive Sync / G-Sync Compatible):** ativado no LG 160Hz (`3440x1440@159.962+vrr`) via Configurações de Tela do GNOME 50.
