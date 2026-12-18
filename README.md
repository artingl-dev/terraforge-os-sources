# TF OS sources

TF OS is the operating system of the computers in TerraForge: Alpine Linux for riscv64 with its own kernel
configuration and tools. This repository holds the source code that the licences of its free software require us to
publish, for every TF OS build TerraForge ships.

## Builds

| TF OS build | Shipped with TerraForge | Images |
|---|---|---|
| [tfos-2026-12-07](tfos-2026-12-07) | 2026.20 alpha, 2026.21 alpha, 2026.21.1 alpha | tfos-install.img, tfos-server.img, tfos-lite.img, tfos-router.img |

Each build's folder holds:

- `kernel/` - Linux 6.18.63 as shipped: our patches (`patches/`), our configuration fragments (`fragments/`), the full
  configuration each kernel was built with (`config-board`, `config-lite`, `config-router`) and `build-kernel.sh`, which
  builds all three from them.
- `PACKAGES.md` - every Alpine package in each image, with its version, licence and origin.
- `sources/` - the source of every package licensed under the GPL, LGPL or MPL, one folder per package: Alpine's build
  recipe (`recipe/`: its APKBUILD and patches, from aports at the exact commit the package was built from, named in
  `SOURCE.txt`) and the upstream files it builds from, each checked against the recipe's sha512sums. `LIST.txt` names
  them with their versions, licences and aports commits.

## Linux

`linux/` holds the kernel's source exactly as released on kernel.org, split in two because GitHub takes files of up to
100 MB. Join and check it with:

    cat linux/linux-6.18.63.tar.xz.part-* > linux-6.18.63.tar.xz
    sha256sum -c linux/SHA256SUMS --ignore-missing

Our four patches to it are licensed under GPL-2.0, like the kernel:

- `0001` virtio-gpu: damage clips are honoured after the first frame
- `0002` sched: the fair server stays off unless asked for
- `0003` virtio-net: wake-on-LAN and ARP offload
- `0004` riscv timer: the clock keeps counting through suspend

## Licences

Every package keeps its own licence: `PACKAGES.md` lists them, and each source carries its licence texts. TF OS's
own programs (the installer, the desktop, the `tf` tools) are not part of this repository.

TF OS is based on Alpine Linux, but it is not Alpine Linux. Linux® is the registered trademark of Linus Torvalds in
the U.S. and other countries.
