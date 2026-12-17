# OrangeFox Recovery Device Tree — Xiaomi emerald

Дерево устройства для сборки неофициального **OrangeFox Recovery R12.0** для
**POCO M6 Pro 4G / Redmi Note 13 Pro 4G** (`emerald`, MediaTek MT6789).

- **База:** манифест OrangeFox `fox_16.0` (Android 16 / AOSP `android-16.0.0_r1`).
- **Ядро:** prebuilt GKI 6.12.30 из стока, подключается из
  [`emerald-lineage/android_device_xiaomi_emerald-kernel`](https://github.com/emerald-lineage/android_device_xiaomi_emerald-kernel)
  (`device/xiaomi/emerald-kernel`).
- **Recovery:** лежит в `vendor_boot` (header v4, отдельного `recovery`-раздела нет),
  устройство A/B, dynamic partitions (`super`), `system`/`product`/`system_ext`/`vendor` — erofs,
  `userdata` — f2fs.
- **Совместимость:** собрано и проверено на LineageOS 2.25.1 (2026-12-17), слот `_a`.

## Скачать

Готовые образы публикуются в разделе
[**Releases**](https://github.com/emerald-lineage/orangefox_device_xiaomi_emerald/releases).

- `OrangeFox-R12.0-Unofficial-emerald.img` — образ `vendor_boot` для прошивки через fastboot.
- `OrangeFox-R12.0-Unofficial-emerald.zip` — установщик для прошивки из recovery.

## Установка

Загрузчик должен быть **разблокирован**. Никогда не блокируйте загрузчик обратно.

```bash
fastboot getvar current-slot
# для активного слота _a:
fastboot flash vendor_boot_a OrangeFox-R12.0-Unofficial-emerald.img
# для слота _b используйте vendor_boot_b

fastboot reboot
```

В OrangeFox входите кнопками (Power + Volume Down / комбинацией для устройства),
не через `fastboot reboot recovery`.

> Образ заменяет `vendor_boot` целиком: platform-фрагмент `vendor_ramdisk` взят из
> LineageOS 2.25.1. Перед прошивкой сделайте бэкап своего `vendor_boot`
> (`vendor_boot_a` / `vendor_boot_b`). На стоковой HyperOS и других прошивках сборка
> не проверялась.

## Что где лежит

```
AndroidProducts.mk            продукт twrp_emerald
twrp_emerald.mk               подключение vendor/twrp/config/common.mk
device-emerald.mk             recovery-файлы и product-настройки
BoardConfig.mk                ядро/prebuilts, vendor_boot, A/B, super/erofs, AVB, флаги OrangeFox
vendorsetup.sh                FOX_BUILD_DEVICE=emerald и FOX_*-флаги
recovery/root/                init.recovery.mt6789.rc, system/etc/recovery.fstab
local_manifests/emerald.xml   local manifest для дерева fox_16.0
```

## Сборка

Требуется Linux с Android build environment (Ubuntu 22.04/24.04, ~150 ГБ NVMe, 16 ГБ RAM,
`repo`, `git-lfs`, JDK из требований AOSP 16).

```bash
mkdir -p ~/fox_16.0 && cd ~/fox_16.0
repo init --depth=1 -u https://gitlab.com/OrangeFox/Manifest.git -b fox_16.0
mkdir -p .repo/local_manifests
cp <этот репозиторий>/local_manifests/emerald.xml .repo/local_manifests/emerald.xml
repo sync -c -j6 --no-clone-bundle --no-tags

export FOX_BUILD_DEVICE=emerald
# Обязательно: родной vendor_boot установленной прошивки, из которого OrangeFox
# возьмёт platform vendor_ramdisk и заменит только recovery-фрагмент.
export FOX_REFERENCE_VENDOR_BOOT_IMAGE=/path/to/stock/vendor_boot.img

source build/envsetup.sh
lunch twrp_emerald-bp2a-eng
mka vendorbootimage
```

Результат: `out/target/product/emerald/vendor_boot.img`
(= `OrangeFox-R12.0-Unofficial-emerald.img`) и установочный zip.

> `FOX_REFERENCE_VENDOR_BOOT_IMAGE` обязателен: без него в `vendor_boot` попадёт
> recovery-only vendor_ramdisk без first-stage `init`, и обычный Android перестанет
> загружаться (`VFS: Unable to mount root fs on "/dev/ram"`).
>
> Если `OrangeFox_vendor.sh` пишет `Error unpacking ...`, проверьте обработку кода возврата
> `magiskboot unpack`: для vendor_boot `magiskboot` возвращает `3` (`RETURN_VENDOR`),
> поэтому проверка должна принимать и `0`, и `3`.
