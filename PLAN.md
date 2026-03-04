# Assignment 8 — Buildroot Integration Plan

## Overview
Integrate the `aesdchar` kernel driver and updated `aesdsocket` binary into the
Buildroot QEMU image so that `full-test.sh` passes end-to-end.

---

## 1. Packages to Update

### aesd-assignments (existing)
- **File:** `base_external/package/aesd-assignments/aesd-assignments.mk`
- **Change:** Pass `USE_AESD_CHAR_DEVICE=1` when building the `server/` target so
  `aesdsocket` reads/writes `/dev/aesdchar` instead of `/var/tmp/aesdsocketdata`.
- The build line becomes:
  `$(MAKE) $(TARGET_CONFIGURE_OPTS) USE_AESD_CHAR_DEVICE=1 -C $(@D)/server all`

---

## 2. New Package to Create

### aesdchar (kernel module)
- **Directory:** `base_external/package/aesdchar/`
- **Files:**
  - `Config.in` — menu entry for `BR2_PACKAGE_AESDCHAR`
  - `aesdchar.mk` — recipe using Buildroot `kernel-module` infrastructure
- **Source:** Same git repo as aesd-assignments
  (`git@github.com:cu-ecen-aeld/assignments-3-and-later-jsnapoli1.git`)
  at the same pinned commit.
- **Build:** `AESDCHAR_MODULE_SUBDIRS = aesd-char-driver` tells the kernel-module
  infra to run `make -C $(LINUX_DIR) M=$(@D)/aesd-char-driver modules`.
- **Install:** Handled automatically by the kernel-module infrastructure —
  installs `.ko` to `/lib/modules/<version>/extra/` and runs `depmod`.

---

## 3. New Init Scripts

### S98aesdchar (driver loader — runs first)
- **Installed to:** `/etc/init.d/S98aesdchar` (via aesd-assignments install step
  or aesdchar package install step)
- **start:** `modprobe aesdchar` with `insmod` fallback; create `/dev/aesdchar`
  via `mknod` if devtmpfs does not auto-create it.
- **stop:** `rmmod aesdchar`

### S99aesdsocket (socket server — runs after driver)
- Already installed from `$(@D)/server/aesdsocket-start-stop` in the existing
  aesd-assignments recipe.
- No changes needed if the upstream script launches `aesdsocket -d`.
- S99 > S98 guarantees correct ordering.

---

## 4. Boot Ordering
1. **S98aesdchar** loads the kernel module → `/dev/aesdchar` appears.
2. **S99aesdsocket** starts `aesdsocket -d` → daemon opens `/dev/aesdchar`.

---

## 5. Build System Wiring

### base_external/Config.in
Add: `source "$BR2_EXTERNAL_project_base_PATH/package/aesdchar/Config.in"`

### base_external/external.mk
No change needed — the wildcard `package/*/*.mk` already picks up new packages.

### base_external/configs/aesd_qemu_defconfig
Add: `BR2_PACKAGE_AESDCHAR=y`

---

## 6. Validation Checklist
- `./build.sh` completes without interaction
- `./clean.sh` removes artifacts
- `./runqemu.sh` boots the image
- `lsmod | grep aesdchar` shows the module loaded at boot
- `modprobe aesdchar` works after `rmmod`
- `/dev/aesdchar` supports read/write (drivertest.sh)
- `aesdsocket` runs as daemon and passes sockettest.sh
- `./full-test.sh` passes all checks
