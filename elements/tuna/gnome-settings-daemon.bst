kind: meson

description: |
  Local override of gnome-build-meta's gnome-settings-daemon (51.1 tarball,
  same sha256 as the junction pin), with the session-start NULL unref fix in
  plugins/keyboard/gsd-keyboard-manager.c (see
  patches/gnome-settings-daemon/0001-keyboard-dont-unref-null-options.patch).
  Dependency set matches upstream at the pinned junction ref, translated:
  gbmeta-local elements via the gnome-build-meta junction, everything else
  from freedesktop-sdk.

sources:
- kind: tar
  url: https://download.gnome.org/sources/gnome-settings-daemon/51/gnome-settings-daemon-51.1.tar.xz
  sha256: e7de8d3be9c85bd40958c2c92260a1a9b17b97caab3a8eb311eaccc9ea77596a

- kind: patch_queue
  path: patches/gnome-settings-daemon

build-depends:
- freedesktop-sdk.bst:components/buildsystem-meson.bst
- freedesktop-sdk.bst:components/perl.bst
- freedesktop-sdk.bst:components/systemd.bst

depends:
- gnome-build-meta.bst:core-deps/gsettings-desktop-schemas.bst
- gnome-build-meta.bst:core-deps/dconf.bst
- gnome-build-meta.bst:core-deps/chromaprint.bst
- gnome-build-meta.bst:core-deps/clutter.bst
- gnome-build-meta.bst:core-deps/colord.bst
- gnome-build-meta.bst:core-deps/cups.bst
- gnome-build-meta.bst:core-deps/dbus-glib.bst
- gnome-build-meta.bst:core-deps/geocode-glib-2.bst
- gnome-build-meta.bst:core-deps/geoclue.bst
- gnome-build-meta.bst:core-deps/glib.bst
- gnome-build-meta.bst:core-deps/gtk.bst
- gnome-build-meta.bst:core-deps/ibus.bst
- gnome-build-meta.bst:core-deps/iio-sensor-proxy.bst
- gnome-build-meta.bst:core-deps/inputplumber.bst
- gnome-build-meta.bst:core-deps/libcanberra.bst
- gnome-build-meta.bst:core-deps/libgweather.bst
- gnome-build-meta.bst:core-deps/libnotify.bst
- gnome-build-meta.bst:core-deps/libgtop.bst
- gnome-build-meta.bst:core-deps/libwacom.bst
- gnome-build-meta.bst:core-deps/libinput.bst
- gnome-build-meta.bst:core-deps/libxkbfile.bst
- gnome-build-meta.bst:core-deps/upower.bst
- gnome-build-meta.bst:core-deps/lcms2.bst
- gnome-build-meta.bst:core-deps/fontconfig.bst
- gnome-build-meta.bst:core/gnome-desktop.bst
- gnome-build-meta.bst:core-deps/libnma.bst
- freedesktop-sdk.bst:components/alsa-lib.bst
- freedesktop-sdk.bst:components/dotconf.bst
- freedesktop-sdk.bst:components/libexif.bst
- freedesktop-sdk.bst:components/libpulseaudio.bst
- freedesktop-sdk.bst:components/libx11.bst
- freedesktop-sdk.bst:components/libxkbcommon.bst
- freedesktop-sdk.bst:components/pango.bst
- freedesktop-sdk.bst:components/polkit.bst
- freedesktop-sdk.bst:components/wayland.bst
- freedesktop-sdk.bst:components/wireplumber.bst
- freedesktop-sdk.bst:components/runtime-minimal.bst
