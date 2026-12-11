# mutter-crash-fixes

Fixes for two crashes that take down GNOME Shell and log you out, on Ubuntu 26.04 (mutter 50.1-0ubuntu2.6).

## 1. Crash when a window closes under the pointer

`gnome-shell` segfaults in `meta_surface_actor_wayland_get_cursor_for_sprite`.

This is a backport of the [upstream fix](https://gitlab.gnome.org/GNOME/mutter/-/commit/666b52b16ec5ad06f7798513ee0552004f5b0ac0) by Carlos Garnacho.

- Ubuntu bug: [LP #2153399](https://bugs.launchpad.net/ubuntu/+source/mutter/+bug/2153399), with a debdiff attached
- Upstream: [mutter#4814](https://gitlab.gnome.org/GNOME/mutter/-/work_items/4814)
- Patch: [patches/compositor-Handle-destroyed-surfaces-when-updating-cursor.patch](patches/compositor-Handle-destroyed-surfaces-when-updating-cursor.patch)

## 2. Assertion failure in gesture handling

```
clutter-gesture.c:544:set_state: assertion failed: (new_state == CLUTTER_GESTURE_STATE_POSSIBLE)
```

A `::may-recognize` handler can disable the gesture, which moves it back to WAITING. `set_state()` then tries to cancel it again and aborts.

The patch comes with a test that hits this assertion without the fix and passes with it. It has been tested on 50.1, not on mutter's main branch.

- Upstream report: [mutter#5085](https://gitlab.gnome.org/GNOME/mutter/-/issues/5085)
- Patch for Ubuntu's package: [patches/clutter-gesture-Do-not-crash-if-disabled-while-recognizing.patch](patches/clutter-gesture-Do-not-crash-if-disabled-while-recognizing.patch)
- Same change as a git patch: [upstream/clutter-gesture-Dont-crash-if-disabled-while-recognizing.patch](upstream/clutter-gesture-Dont-crash-if-disabled-while-recognizing.patch)

## Build and install

These replace your compositor, so read `rollback.sh` first.

```bash
sudo apt install devscripts
```

```bash
git clone https://github.com/sudsarkar13/mutter-crash-fixes.git
```

```bash
dget -xu https://launchpad.net/ubuntu/+archive/primary/+sourcefiles/mutter/50.1-0ubuntu2.6/mutter_50.1-0ubuntu2.6.dsc
```

```bash
cd mutter-50.1
```

```bash
cp ../mutter-crash-fixes/patches/*.patch debian/patches/
```

```bash
ls ../mutter-crash-fixes/patches >> debian/patches/series
```

```bash
DEBFULLNAME="Local Build" DEBEMAIL=local@localhost dch -v 50.1-0ubuntu2.6+local2 "Fix two compositor crashes."
```

```bash
sudo apt build-dep ./
```

```bash
DEB_BUILD_OPTIONS=nocheck dpkg-buildpackage -b -uc -us
```

```bash
sudo apt install ../libmutter-18-0_*local2*.deb ../mutter-common_*local2*.deb ../mutter-common-bin_*local2*.deb ../gir1.2-mutter-18_*local2*.deb
```

Reboot afterwards.

## Updates

The next mutter update from Ubuntu replaces these packages automatically. Check its changelog to see whether it includes the fixes:

```bash
apt changelog libmutter-18-0
```

## Going back

```bash
sudo sh rollback.sh
```

Then reboot. If you can't log in, press Ctrl+Alt+F3 and run it from there.

## License

GPL-2.0-or-later, the same as mutter.
