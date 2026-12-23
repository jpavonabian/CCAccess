# Uso sin flakes: nix-build   (o nix-env -if .)  ·  nix-shell para desarrollar (shell.nix)
{ pkgs ? import <nixpkgs> { } }:

let
  mkPythonEnv = extra: pkgs.python3.withPackages (ps: extra ps ++ (with ps; [
    pyside6
    caldav
    icalendar
    python-dateutil
    recurring-ical-events
    vobject
    keyring
    secretstorage # backend Secret Service de keyring (GNOME Keyring, KeePassXC, KWallet)
    requests
  ]));
  pythonEnv = mkPythonEnv (_: [ ]);
  version = builtins.head (builtins.match ''.*__version__ = "([^"]+)".*'' (builtins.readFile ./ccaccess/__init__.py));
in
pkgs.stdenv.mkDerivation {
  pname = "ccaccess";
  inherit version;

  src = pkgs.lib.cleanSourceWith {
    src = ./.;
    filter = path: type:
      let b = baseNameOf path; in
      !(builtins.elem b [ ".git" ".venv" "tests" "graphify-out" ".claude" "build" "dist" "result" "__pycache__" ]);
  };

  nativeBuildInputs = [ pkgs.qt6.wrapQtAppsHook ];
  buildInputs = [ pkgs.qt6.qtbase ] ++ pkgs.lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.qt6.qtwayland;

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/ccaccess $out/bin
    cp -r ccaccess run_ccaccess.py README.md $out/lib/ccaccess/
    cat > $out/bin/ccaccess <<EOS
    #!${pkgs.runtimeShell}
    exec ${pythonEnv}/bin/python $out/lib/ccaccess/run_ccaccess.py "\$@"
    EOS
    chmod +x $out/bin/ccaccess
    runHook postInstall
  '';

  # Orca/NVDA-like: que Qt exponga siempre la accesibilidad por AT-SPI.
  qtWrapperArgs = [ "--set-default QT_LINUX_ACCESSIBILITY_ALWAYS_ON 1" ];

  passthru = { inherit pythonEnv mkPythonEnv; };

  meta = {
    description = "Contactos (CardDAV) y calendario (CalDAV) accesibles con lector de pantalla";
    homepage = "https://github.com/jpavonabian/CCAccess";
    license = pkgs.lib.licenses.mit;
    mainProgram = "ccaccess";
    platforms = pkgs.lib.platforms.linux;
  };
}
