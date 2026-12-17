# orangefox_device_xiaomi_emerald

Дерево устройства OrangeFox Recovery для **emerald** (POCO M6 Pro 4G / Redmi Note 13 Pro 4G):
отдельная recovery-сборка на базе манифеста OrangeFox **`fox_16.0`** (Android 16 / AOSP
`android-16.0.0_r1`), не связанная с деревом LineageOS 24.0.

- **Устройство:** `emerald`, MediaTek MT6789, сток HyperOS 3 `OS3.0.305.0.WNFMIXM`.
- **Ядро:** prebuilt GKI 6.12.30 из стока, репозиторий
  [`emerald-lineage/android_device_xiaomi_emerald-kernel`](https://github.com/emerald-lineage/android_device_xiaomi_emerald-kernel)
  подключается в `device/xiaomi/emerald-kernel`.
- **Recovery:** лежит в `vendor_boot` (отдельного `recovery`-раздела нет), устройство A/B,
  dynamic partitions (`super`), `system`/`product`/`system_ext`/`vendor` — erofs.

## Что где лежит

```
AndroidProducts.mk            продукт twrp_emerald
twrp_emerald.mk               подключение vendor/twrp/config/common.mk
device-emerald.mk             recovery-файлы и product-настройки
BoardConfig.mk                ядро/prebuilts, vendor_boot, A/B, super/erofs, AVB, флаги OrangeFox
vendorsetup.sh                FOX_BUILD_DEVICE=emerald и FOX_*-флаги
recovery/root/                init.recovery.mt6789.rc, recovery.fstab
local_manifests/emerald.xml   local manifest для дерева fox_16.0
```

Часть настроек перенесена из дерева LineageOS 24.0
(`emerald-lineage/android_device_xiaomi_emerald`, ветка `vendor-v2`): параметры заголовка
`vendor_boot`, список модулей vendor-ramdisk, `fstab.mt6789`, `init.recovery.mt6789.rc`.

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
source build/envsetup.sh
lunch twrp_emerald-bp2a-eng
mka vendorbootimage
```

Ожидаемый результат: `out/target/product/emerald/vendor_boot.img` (имя/путь проверить после
первой сборки; для устройств с recovery в `vendor_boot` цель — `vendorbootimage`, не
`recoveryimage`).

## Статус

**Каркас, сборкой не проверен.** Известные вопросы, которые предстоит закрыть на VDS и телефоне:

1. Упаковка recovery в `vendor_boot` header v4 (64 МБ) и загрузка vendor-ramdisk с модулями
   из `emerald-kernel/vendor_ramdisk` (тач `ft3683g`/`gt9916`, дисплей, хранилище).
2. Fstab/flags для TWRP: current `recovery/root/system/etc/recovery.fstab` — копия стокового
   `fstab.mt6789`, нужна адаптация под OrangeFox (logical/erofs/super, `/data` с FBE).
3. FBE-дешифровка на MTK: KeyMint/keymaster, vold/metadata в recovery.
4. A/B: слоты, флаг `OF_AB_DEVICE_WITH_RECOVERY_PARTITION` намеренно не выставлен (отдельного
   recovery-раздела нет), проверить переключение слотов и установку zip/OTA.
5. Подключение `android.hardware.boot-service.default_recovery` / bootctl при необходимости.

## Важно при прошивке

- Загрузчик **никогда не блокировать** — с прошивкой 3.x это кирпич.
- Прошивать только в **неактивный слот** (`fastboot --set-active` не трогать без необходимости,
  образ сначала проверять на резервном слоте/после бэкапа).
- В recovery входить кнопками, не `fastboot reboot recovery`.
- Перед экспериментами — бэкап рабочего `vendor_boot`/`boot`/`dtbo` и текущей OTA.
