# fluxcast-flake

Nix packaging for FluxCast: https://github.com/IlyaP358/fluxcast

```sh
nix build
./result/bin/fluxcast --doctor
```

Pinned to `v0.2.7`. To update, bump `version` and `hash` in `package.nix`.

## Module

```nix
inputs.fluxcast-flake.url = "github:YOURHANDLE/fluxcast-flake";
{
  imports = [ inputs.fluxcast-flake.nixosModules.default ];
  services.fluxcast.enable = true;
  # services.fluxcast.openFirewall = true; # TCP 7236, needed for WFD
}
```

`package` defaults to `pkgs.fluxcast`, which is not in nixpkgs yet. Keep the flake import or set it by hand. `nix profile install` gets binaries only; the D-Bus policy needs the module.

## Security

Module installs upstream D-Bus policy for `fi.w1.wpa_supplicant1` to `wheel` and `sudo`. Opt out with `enableWpaSupplicantPolicy = false`. WFD needs `wheel` or `sudo`; `wpas` backend may ask for sudo. Firewall stays closed unless you open it; closed means no WFD session.

## Systems

`x86_64-linux` only. Matches upstream `.deb`. `aarch64` untested.

## Tested

ThinkPad: `p2p-dev-wlp3s0` present, `--doctor` clean except expected Set denied without policy.

Roku Ultra 4800X, FW 15.3.4: no peers on 8s or 20s scans, Prompt mode, close range. One datapoint, not conclusive.

Old Vizio, pre Cast: nothing to test against.

## Licenses

Packaging is MIT. FluxCast is GPL-3.0-or-later: https://github.com/IlyaP358/fluxcast/blob/v0.2.7/LICENSE

`package.nix` has no flake refs. It belongs in `pkgs/by-name/fl/fluxcast/package.nix`.
