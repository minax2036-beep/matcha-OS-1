まず作業用フォルダ作成
```text
mkdir boot
cd boot
```
次にnasmでビルド
```text
nasm -f bin boot.asm -o BOOTX64.EFI
mkdir -p esp/EFI/BOOT
cp BOOTX64.EFI esp/EFI/BOOT/
```
