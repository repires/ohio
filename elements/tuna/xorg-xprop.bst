# X11 property utility. at-spi2-core's Xwayland session hook
# (/etc/xdg/Xwayland-session.d/00-at-spi) execs `xprop -root -format
# AT_SPI_BUS 8s -set AT_SPI_BUS "$ADDR"` on every Xwayland start;
# FDSDK 26.08 ships no xprop, so the hook fails and X11 AT-SPI apps
# never see the bus address. Ohio builds it like the other X libs
# FDSDK lacks (gaming/xorg-lib-xmu.bst).
kind: autotools

sources:
- kind: git_repo
  url: freedesktop:xorg/app/xprop.git
  track: xprop-*
  ref: xprop-1.2.8-0-ga6906a8a067bbfaf2f4a47af1521a85340461714

build-depends:
- freedesktop-sdk.bst:public-stacks/buildsystem-autotools.bst
- freedesktop-sdk.bst:components/xorg-util-macros.bst
- freedesktop-sdk.bst:components/xorg-proto-xorgproto.bst

depends:
- freedesktop-sdk.bst:public-stacks/runtime-minimal.bst
- freedesktop-sdk.bst:components/xorg-lib-x11.bst
