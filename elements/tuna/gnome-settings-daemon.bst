# Overrides gnome-build-meta's core/gnome-settings-daemon.bst (see the
# junction in elements/gnome-build-meta.bst): the same 51.1 release with
# the patches Ohio carries in patches/gnome-settings-daemon/:
#
# - 0001 guards g_variant_unref against NULL in gsd-keyboard-manager.c:
#   g_settings_get_user_value() returns NULL when xkb-options has no user
#   value, and maybe_create_initial_settings() unref'd it unconditionally,
#   logging "g_variant_unref: assertion 'value != NULL' failed"
#   (tuna-os/ohio#184). Carried until fixed upstream.
#
# Keep the source and dependencies in step with upstream's element; when
# gnome-build-meta moves settings daemon to a new release, rebase the
# patches onto it. The build tools are freedesktop-sdk's meson stack in
# place of GNOME's recc wrapper.
kind: meson

sources:
- kind: tar
  url: gnome_downloads:gnome-settings-daemon/51/gnome-settings-daemon-51.1.tar.xz
  ref: e7de8d30ae2d63c7a9a21f8f0247219275cbc1d7f5ed09205e4a47642666f6ae
- kind: patch_queue
  path: patches/gnome-settings-daemon

build-depends:
- freedesktop-sdk.bst:public-stacks/buildsystem-meson.bst
- freedesktop-sdk.bst:components/perl.bst
- freedesktop-sdk.bst:components/systemd.bst

depends:
- gnome-build-meta.bst:core-deps/NetworkManager.bst
- gnome-build-meta.bst:core-deps/colord.bst
- gnome-build-meta.bst:core-deps/cups-pk-helper.bst
- gnome-build-meta.bst:core-deps/geocode-glib.bst
- gnome-build-meta.bst:core-deps/ibus-daemon.bst
- gnome-build-meta.bst:core-deps/libcanberra.bst
- gnome-build-meta.bst:core-deps/libgweather.bst
- gnome-build-meta.bst:core-deps/upower.bst
- gnome-build-meta.bst:core/gnome-desktop.bst
- gnome-build-meta.bst:sdk/gcr.bst
- gnome-build-meta.bst:sdk/glib.bst
- gnome-build-meta.bst:sdk/gsettings-desktop-schemas.bst
- gnome-build-meta.bst:sdk/gtk.bst
- gnome-build-meta.bst:sdk/libnotify.bst
- freedesktop-sdk.bst:components/alsa-lib.bst
- freedesktop-sdk.bst:components/geoclue-libs.bst
- freedesktop-sdk.bst:components/libgudev.bst
- freedesktop-sdk.bst:components/libwacom.bst
- freedesktop-sdk.bst:components/modemmanager.bst
- freedesktop-sdk.bst:components/systemd-libs.bst
- freedesktop-sdk.bst:components/xorg-lib-xtst.bst
- freedesktop-sdk.bst:public-stacks/runtime-minimal.bst

variables:
  meson-options:
  - -Dalsa=true
  - -Dbuildsystem=systemd
  - -Dcolord=true
  - -Dgudev=true
  - -Dhostname=true
  - -Dlibxklavier=true
  - -Dnetwork_manager=true
  - -Dsystemd=true
  - -Dudev=true
  - -Dpackagekit=false
  - -Drfkill=false
  - -Dsession-tracking=systemd
  - -Dsmartcard=true
  - -Dsystemd=true
  - -Dtests=false
  - -Dudev=true
  - -Dwayland=true
  - -Dx11=true
