#!/usr/bin/env bash
set -e

VM="xFw-1"
SRC="/home/expert/work/1. for students/day_1/xFw dst/xFw-1/abn_0003.dst"
IMG="/home/user_04/xfw1-usb.img"
MNT="/tmp/xfw1usb"

echo "[+] Checking source DST..."
ls -lh "$SRC"

echo "[+] Creating 32MB FAT USB image..."
rm -f "$IMG"
dd if=/dev/zero of="$IMG" bs=1M count=32
mkfs.vfat -n XFWKEYS "$IMG"

echo "[+] Mounting image..."
mkdir -p "$MNT"
sudo mount -o loop "$IMG" "$MNT"

echo "[+] Copying DST file..."
sudo cp "$SRC" "$MNT/"
sudo sync
sudo umount "$MNT"

echo "[+] Converting raw image to VDI..."
rm -f /home/user_04/xfw1-usb.vdi
VBoxManage convertfromraw "$IMG" /home/user_04/xfw1-usb.vdi --format VDI

echo "[+] Attaching USB-like disk to $VM as SATA disk..."
VBoxManage storagectl "$VM" --name "XFWKEYS" --add sata --controller IntelAhci || true
VBoxManage storageattach "$VM" \
  --storagectl "XFWKEYS" \
  --port 0 \
  --device 0 \
  --type hdd \
  --medium /home/user_04/xfw1-usb.vdi

echo "[+] Done. Start xFw-1 and select USB in the key wizard."
