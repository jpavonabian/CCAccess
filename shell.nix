# Entorno de desarrollo sin flakes: nix-shell
{ pkgs ? import <nixpkgs> { } }:
let app = import ./default.nix { inherit pkgs; };
in pkgs.mkShell {
  packages = [ (app.mkPythonEnv (ps: [ ps.pytest ps.defusedxml ps.passlib ps.packaging ])) ];
  inputsFrom = [ app ];
  shellHook = ''
    export QT_PLUGIN_PATH="${pkgs.qt6.qtbase}/${pkgs.qt6.qtbase.qtPluginPrefix}''${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"
    # Radicale (servidor de pruebas) es una aplicación en nixpkgs; se expone su módulo para `python -m radicale`.
    export PYTHONPATH="${pkgs.radicale}/${pkgs.python3.sitePackages}''${PYTHONPATH:+:$PYTHONPATH}"
    export QT_LINUX_ACCESSIBILITY_ALWAYS_ON=1
  '';
}
