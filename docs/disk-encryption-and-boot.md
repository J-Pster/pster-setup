# Criptografia de Disco (LUKS2 + FIDO2) & Boot

Como o armazenamento e o boot estão configurados no Ubuntu 26.04 LTS — segurança forte com desbloqueio rápido no dia a dia.

---

## 1. Layout de Discos & Criptografia

* **NVMe 1 (Sistema — 1 TB):**
  * `EFI` (`vfat`, 1 GB) → `/boot/efi`
  * `/boot` (`ext4`, 2 GB, `noatime`) — não criptografado para o GRUB carregar kernel/initrd
  * `LUKS2` → `LVM` (`ubuntu-vg/ubuntu-lv`, `ext4`, `noatime`) → `/`
* **NVMe 2 (Dados / Secundário — 2 TB):**
  * Partição dedicada criptografada com `LUKS2`.

---

## 2. Desbloqueio com Chave FIDO2 / YubiKey (+ Fallback por Senha)

Em vez de digitar uma passphrase longa toda vez que liga o PC, o volume LUKS2 é desbloqueado com uma chave de hardware **FIDO2** (ex.: YubiKey), mantendo uma passphrase forte salva em outro keyslot como backup de recuperação.

### Como configurar em uma instalação nova do Ubuntu

1. **Garantir suporte FIDO2/systemd-cryptenroll:**
   ```bash
   sudo apt install -y fido2-tools libfido2-1
   ```
2. **Registrar a chave FIDO2 no volume LUKS2** (substitua `/dev/nvmeXpY` pela partição LUKS):
   ```bash
   sudo systemd-cryptenroll --fido2-device=auto /dev/nvmeXpY
   ```
   *(Opcional: adicionar `--fido2-with-client-pin=yes` se quiser exigir PIN além do toque, ou `--fido2-with-user-presence=yes` para exigir toque físico.)*
3. **Atualizar `/etc/crypttab`** para incluir `fido2-device=auto` e as flags de performance para NVMe (`no-read-workqueue,no-write-workqueue,discard`):
   ```text
   dm_crypt-0 UUID=<UUID-DA-PARTICAO-LUKS> none luks,fido2-device=auto,no-read-workqueue,no-write-workqueue,discard
   ```
   * `no-read-workqueue,no-write-workqueue`: elimina filas assíncronas `kworker` no `dm-crypt`, aumentando IOPS e reduzindo latência em NVMe.
   * `discard`: libera TRIM ponta a ponta através do volume criptografado para o `fstrim.timer` realmente alcançar o SSD.
4. **Regenerar o initramfs** para embutir o novo `/etc/crypttab` e suporte FIDO2 no boot (no Ubuntu 26.04 com `dracut`):
   ```bash
   sudo dracut --force "/boot/initrd.img-$(uname -r)" "$(uname -r)"
   ```
5. **Liberar blocos reservados do ext4** (5% → 1%, recupera ~37 GB num disco de 1 TB):
   ```bash
   sudo tune2fs -m 1 /dev/mapper/ubuntu--vg-ubuntu--lv
   ```
6. **Reaver 2 GB de RAM e acelerar boot:** desativar `kdump-tools` (remove `crashkernel=2048M`) e `NetworkManager-wait-online.service` (~7.5s a menos no boot).
7. **Sempre mantenha uma passphrase de recuperação** registrada em outro slot (`sudo cryptsetup luksDump /dev/nvmeXpY` para conferir os keyslots ativos).

---

## 3. Boot Rápido (`GRUB`)

* Drop-in [`configs/99-instant-boot.cfg`](../configs/99-instant-boot.cfg) instalado em `/etc/default/grub.d/99-instant-boot.cfg`:
  * `GRUB_TIMEOUT=0` e `GRUB_TIMEOUT_STYLE=hidden` (pula o menu do GRUB)
  * `GRUB_RECORDFAIL_TIMEOUT=0` (evita travar 30s no menu após desligamento forçado)
  * `GRUB_DISABLE_OS_PROBER=true` (acelera `update-grub` em máquinas single-OS)
* Flags de kernel recomendadas em `GRUB_CMDLINE_LINUX_DEFAULT`:
  * `nvidia_drm.modeset=1 nvidia_drm.fbdev=1` (Wayland + console framebuffer limpo)
  * `preempt=full` (baixa latência de desktop/áudio/160Hz)
  * `pcie_aspm.policy=performance` (sem sleep agressivo no PCIe em desktop)
  * `usbcore.autosuspend=-1` (evita desconexão/atraso em periféricos USB, áudio, hubs e chaves FIDO2)
* Depois de editar o GRUB:
  ```bash
  sudo update-grub
  ```
