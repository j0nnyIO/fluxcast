{
  lib,
  python3,
  fetchFromGitHub,
  makeWrapper,
  wrapGAppsHook3,
  gobject-introspection,
  ffmpeg,
  wf-recorder,
  networkmanager,
  wpa_supplicant,
  iw,
  dnsmasq,
  pulseaudio,
  glib,
  libnotify,
  xrandr,
  gst_all_1,
}:
python3.pkgs.buildPythonApplication rec {
  pname = "fluxcast";
  version = "0.2.7";

  src = fetchFromGitHub {
    owner = "IlyaP358";
    repo = "fluxcast";
    rev = "v${version}";
    hash = "sha256-QNx5CVSHA/rUhqQ/l916GaqVnkEcSUfvy6i2SDIbfbo=";
  };

  pyproject = true;
  build-system = with python3.pkgs; [hatchling];

  dependencies = with python3.pkgs; [
    upnpclient
    pychromecast
    dbus-next
    pillow
    pystray
    pygobject3
    gst-python
  ];

  nativeBuildInputs = [
    makeWrapper
    wrapGAppsHook3
    gobject-introspection
  ];

  postPatch = ''
    substituteInPlace src/version.py \
      --replace-fail '__installed_version__ = "dev"' '__installed_version__ = "${version}"'
  '';

  makeWrapperArgs = [
    "--prefix PATH : ${lib.makeBinPath [
      ffmpeg
      wf-recorder
      networkmanager
      wpa_supplicant
      iw
      dnsmasq
      pulseaudio
      glib
      libnotify
      xrandr
    ]}"
    "--prefix GST_PLUGIN_SYSTEM_PATH : ${lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" (
      with gst_all_1; [
        gstreamer
        gst-plugins-base
        gst-plugins-good
        gst-plugins-bad
        gst-plugins-ugly
        gst-libav
      ]
    )}"
  ];

  postInstall = ''
    install -Dm644 meta/fluxcast.desktop $out/share/applications/fluxcast.desktop
    substituteInPlace $out/share/applications/fluxcast.desktop \
      --replace-fail "Exec=fluxcast" "Exec=$out/bin/fluxcast"
    install -Dm644 src/assets/flcast_logo_512x512.png $out/share/icons/hicolor/512x512/apps/fluxcast.png
    install -Dm644 meta/zz-dev.fluxcast.wpa-supplicant.conf $out/share/dbus-1/system.d/zz-dev.fluxcast.wpa-supplicant.conf
  '';

  meta = with lib; {
    description = "Stream Linux desktop to TV via Miracast/WFD, DLNA, or Cast";
    homepage = "https://github.com/IlyaP358/fluxcast";
    license = licenses.gpl3Plus;
    platforms = ["x86_64-linux"];
    mainProgram = "fluxcast";
  };
}
