description: Remove stale NVIDIA module settings left in /etc by an earlier NVIDIA image (ohio#155)

kind: manual

config:
  - |
    install -d "%{install-root}%{indep-libdir}/tmpfiles.d"
    printf '%s\n' \
      '# Stale NVIDIA module settings from an earlier NVIDIA image.' \
      '# The NVIDIA image now ships these settings in /usr/lib, where an' \
      '# image switch removes them. Files an older image wrote to /etc' \
      '# survive a switch, because bootc keeps /etc. On a non-NVIDIA image' \
      '# they make systemd-modules-load request modules that are absent.' \
      'r /etc/modules-load.d/nvidia.conf' \
      'r /etc/modprobe.d/nvidia.conf' \
      'r /etc/modprobe.d/blacklist-nouveau.conf' \
      > "%{install-root}%{indep-libdir}/tmpfiles.d/ohio-nvidia-stale-config.conf"
