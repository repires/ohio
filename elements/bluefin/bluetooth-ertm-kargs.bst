# Explicitly enable ERTM (Enhanced Retransmission Mode) for L2CAP
# sockets. Users migrating from Dakota may inherit
# `bluetooth.disable_ertm=1` in their kernel command line, which
# causes BlueZ 5.88 to fail L2CAP profile listeners with:
#   setsockopt(L2CAP_OPTIONS): Invalid argument (22)
#
# Adding `bluetooth.disable_ertm=0` here ensures ERTM is enabled
# by default. The kernel parses cmdline left-to-right; the last
# occurrence wins. Since bootc applies image kargs after machine-local
# ones, this overrides any inherited `disable_ertm=1`.
#
# bootc applies these from /usr/lib/bootc/kargs.d/ on install, switch,
# and upgrade.
kind: manual

build-depends:
- core/sandbox-tools.bst

variables:
  strip-binaries: ''

config:
  install-commands:
  - |
    install -d "%{install-root}/usr/lib/bootc/kargs.d"
    cat > "%{install-root}/usr/lib/bootc/kargs.d/10-bluetooth-ertm.toml" <<'EOF'
    kargs = ["bluetooth.disable_ertm=0"]
    EOF