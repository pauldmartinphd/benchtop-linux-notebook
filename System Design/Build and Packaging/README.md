# Building Technicomp Benchtop Linux

[Notebook](../../README.md) · [System design](../README.md) · [Installation](../Installation/README.md) · [Build log](../../Build%20Log/README.md) · [Tests](../../Test%20Results/Agama%20VM/README.md)

I use the openSUSE Build Service (OBS) to build the RPMs and the [Agama installation medium](../Installation/README.md). A successful image build establishes that OBS could assemble the installer. Agama resolves the packages for the workstation later, when it connects to the repositories. I therefore check both the build results and the [installed system](../../Test%20Results/Agama%20VM/README.md).

## Base distribution

I first tried Slowroll. OBS made its packages available on demand through `openSUSE:Tumbleweed/slowroll` and `openSUSE:Tumbleweed/slowroll-next`. KIWI requires the binaries to be present when it assembles an image. To build the Slowroll medium, openSUSE first copies the binaries to a staging project.

I switched to [Tumbleweed on September 7](../../Build%20Log/2026-09-07.md). Its `openSUSE:Factory/snapshot` repository contains the binaries that passed openQA. Aeon, from which I derived the package selection, uses the same base.

## Source repositories

I keep each package’s source on GitHub. Most packages use the `scmsync` entry below. The scheduler and themes repositories use `?subdir=` to select a package. I maintain the patched OBS link for `agama-installer` by hand.

| Repository | Build products and purpose |
|---|---|
| [benchtop-settings](https://github.com/TechnicompLabs/benchtop-settings) | `tc-benchtop-settings` installs the system configuration, `repo-tcbl` at priority 90, its signing key, hardware rules and the per-user Homebrew installer. |
| [benchtop-patterns](https://github.com/TechnicompLabs/benchtop-patterns) | `patterns-tc-benchtop` produces the [three metapackages](#patterns) that Agama offers. |
| [benchtop-installer](https://github.com/TechnicompLabs/benchtop-installer) | `agama-products-tcbl` contains the product definition and settings profile. `tc-benchtop-build-key` supplies the OBS public key. The repository also holds the source for the patched Factory installer. |
| [benchtop-branding](https://github.com/TechnicompLabs/benchtop-branding) | `tc-benchtop-branding` supplies the wallpaper. `distribution-logos-tc-benchtop` replaces `distribution-logos-openSUSE-Tumbleweed` for the splash, login and icons. I added `grub2-branding-tc-benchtop` for the [installer menu](../Bootloader/README.md) on December 4. |
| [benchtop-scheduler](https://github.com/TechnicompLabs/benchtop-scheduler) | `system76-scheduler` and `gnome-shell-extension-benchtop-focus-priority`. Benchtop Focus Priority reports the focused window to the scheduler. |
| [benchtop-themes](https://github.com/TechnicompLabs/benchtop-themes) | [Themes](../UX%20and%20Desktop/Theming.md), [fonts](../UX%20and%20Desktop/Fonts.md) and the GNOME extension that follows light and dark style changes. |
| [benchtop-image](https://github.com/TechnicompLabs/benchtop-image) | Historical KIWI description of `tc-benchtop-image`, the self-installing OEM image derived from Aeon. I retired it and `tik-config-benchtop` on [December 5](../../Build%20Log/2026-12-05.md). |

I install the settings files directly from `Source0` onward without a tarball. For the programs and udev rules I copy unchanged, `upstream.list` records their sources. A pre-push hook runs `scripts/check-upstream` against those sources. I document that check in the repository’s `UPSTREAM.md`.

I added the scheduler and themes on [November 5](../../Build%20Log/2026-11-05.md). I pinned the scheduler to an upstream commit with 2.0.2 and subsequent fixes. `update-sources.sh` prepares the sources and vendored crates. I based the focus extension on Ossian Winter’s s76-scheduler extension. The base pattern requires both packages and the settings package enables them.

In the themes project OBS downloads and verifies remote assets marked with `#!RemoteAsset` before a `Source:` URL. A daily GitHub Actions job follows upstream releases or commits. The packages include `adw-gtk3-theme`, `yaru-theme` (replacing openSUSE’s 24.04.0), `kvantum-theme-libadwaita`, `kvantum-theme-yaru-colors`, `ubuntu-sans-fonts`, `ubuntu-sans-mono-fonts`, `sarasa-gothic-fonts` (added November 17) and `gnome-shell-extension-benchtop-theme-switcher`, my fork of Mukul Joshi’s switcher.

For a package that follows the entire repository, I use this entry in `_meta`.

```
<scmsync>https://github.com/TechnicompLabs/<repo>#main</scmsync>
```

## Build Service project structure

```
home:technicomp:benchtop            # repository openSUSE_Tumbleweed -> path openSUSE:Factory/snapshot
  tc-benchtop-settings
  patterns-tc-benchtop
  tc-benchtop-branding
  agama-products-tcbl
  tc-benchtop-build-key
  000release-packages               #   link to openSUSE:Factory, one patch
  nmap                              #   link to openSUSE:Factory:NonFree, one patch (no zenmap)
  ...                               #   the scheduler, themes and fonts, and branches of openSUSE packages
home:technicomp:benchtop:installer  # Type: kiwi; repository images
  agama-installer                   #   link to openSUSE:Factory, flavor TCBL
                                    #   paths: home:technicomp:benchtop/openSUSE_Tumbleweed, openSUSE:Factory/snapshot
```

The installer image resides in its own subproject because a KIWI build requires `Type: kiwi` in the project configuration, and applying that setting to the base project would interfere with the ordinary RPM builds there.

## Provider preferences

A capability that a build requires can be satisfied by more than one package. The Build Service reports this as "have choice" and does not choose on its own. A `Prefer` line in the project configuration resolves it, or the package names the provider itself.

- home:technicomp:benchtop:installer has `Prefer: openSUSE-release-ftp`, for the installer image.
- `tc-benchtop-branding` has `BuildRequires: grub2-common`, because `grub2-branding-openSUSE`, whose fonts its boot menu theme copies, can be satisfied by `grub2` or `grub2-common` (December 4).
- The retired image's project had four such lines: `helm` (over `helm3`), `plymouth-branding-openSUSE`, `openSUSE-release-appliance` and `tik-config-benchtop`. An installation needs none of them: zypper chooses among providers on its own, where the Build Service does not.

## Automatic rebuilds

For packages connected through scmsync I use one OBS workflow token and one GitHub organization webhook. A push to main triggers the source service without waiting for the next poll. The GitHub token requires only the `repo:status` scope, so that the Build Service can report build results back onto the commits.

```
osc token --create --operation workflow --scm-token <GITHUB_PAT>   # prints an id and a secret
```

I used the resulting ID and secret in the TechnicompLabs organization’s webhook settings.

- Payload URL: `https://build.opensuse.org/trigger/workflow?id=<id>`
- Content type: `application/json`
- Secret: `<secret>`
- Event: push

The first classic token, “OBS Workflow”, expired on October 24, 2026. Pushes from October 25 through 27 stopped reaching OBS. I saw no error on GitHub. On October 27 I replaced the token with one that had no expiration date. Both had only the `repo:status` scope.

When replacing the token, I create a classic GitHub token with that scope and use it to create a workflow token with the command above. I put the new ID and secret in the webhook, then delete the previous OBS token with `osc token --delete <id>` and remove the old GitHub token. I keep both tokens out of the repositories. I can use [`osc service remoterun`](#common-commands) to synchronize a package while the webhook is unavailable.

In each connected repository, `.obs/workflows.yml` names the project and package. I use `trigger_services` to fetch the pushed commit. A request for `rebuild_package` would rebuild the revision OBS already has.

```yaml
rebuild_on_push:
  steps:
    - trigger_services:
        project: <project>
        package: <package>
  filters:
    event: push
    branches:
      only:
        - main
```

## Common commands

```
osc results home:technicomp:benchtop                                           # package status
osc results home:technicomp:benchtop:installer                                 # installer image status
osc buildinfo -M TCBL home:technicomp:benchtop:installer agama-installer images x86_64 \
  2>&1 | grep -iE "nothing provides|unresolvable|have choice"                   # unmet dependencies or provider choices (-M form not tried)
osc rbl <project> <package>:<flavor> <repository> x86_64                        # the build log
osc commit --noservice                                                          # commit a link package from the Mac (osc there lacks the source services)
osc service remoterun home:technicomp:benchtop <package>                        # force scmsync to retrieve source again
osc rebuild <project> <package>                                                 # force a rebuild
osc cat <project> <package> <file>                                             # display the source the Build Service holds
```

## Notes on build behaviour

The retired image carried a single set of packages. With the network installer, the repository contents at installation time also determine the result. For example, I can change the base pattern without changing the installer ISO. I record the package versions and the installer build separately in the [installation tests](../../Test%20Results/Agama%20VM/README.md).

## Current state

### Installer

I installed the system twice in an emulated x86-64 machine on December 4 and checked the second installation on December 5. Both completed. I kept the existing tik installation on silversurfer, which I use for development. My [December 5 plan](../../Build%20Log/2026-12-05.md) was to use wolverine for the first Agama installation on physical hardware.

The [installer configuration](../Installation/README.md) describes what a user can select. I recorded the [migration decisions](../Installation/Development.md), [first installation](../../Test%20Results/Agama%20VM/Build15.8.md) and [second installation](../../Test%20Results/Agama%20VM/Build16.1.md) separately.

### Patterns

| Pattern | Selection | Direct `Requires` in the recorded spec |
|---|---|---:|
| `patterns-tc-benchtop-base` | Required workstation packages | 468 |
| `patterns-tc-benchtop-admin` | Optional remote administration, Cockpit, Samba and NFS servers, container and infrastructure tools, database clients | 24 |
| `patterns-tc-benchtop-languages` | Optional programming languages | 70 |

Agama offers the optional patterns through `user_patterns`. I can also install either set later. The counts describe the declarations in the pattern. The solver also installs their dependencies. For example, I found both `cmake-full` and `rocm-llvm-static` in the base installation. The pattern required the former directly and `rocm-device-libs` pulled in the latter.

I added the scheduler, focus extension, adw-gtk3, Yaru, Kvantum for Qt 5 and 6, KvLibadwaita, KvYaru-Colors and Ubuntu Sans to the base. I still need to decide which additions warrant their own optional patterns.

### Build monitoring

The image remained unresolvable from October 31 through November 5 after Factory removed `malcontent`. I received no notification. [Build 37.5](../../Build%20Log/2026-11-06.md) completed on November 6 after I removed the dependency. I am considering a daily GitHub Actions job that checks both projects at `https://build.opensuse.org/public/build/<project>/_result` and fails when it finds `unresolvable`, `failed` or `broken`. The results are public. I have yet to select the repository or notification method.

### Custom kernel

I am evaluating a [Benchtop kernel](../Kernel/README.md) primarily for hardware support. I also plan to maintain the preceding supported GNOME release. Freezing the whole snapshot would hold back the rest of the distribution. I have yet to decide whether to replace the patched `openSUSE-release` with a separate `tc-benchtop-release` package.

The [openSUSE integration notes](openSUSE%20Integration.md) cover additional packages and kernel requirements. I track patches and reports in the [upstream record](../../Reference/Upstream%20Reports.md).
