# Honey Bun: the app and the server.
# Copyright (C) 2026 Carol and Josh (jhdrummer3). AGPL-3.0-or-later.
{ pkgs ? (let found = builtins.tryEval (import <nixpkgs> { }); in
    if found.success then found.value
    else import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/nixos-unstable.tar.gz") { }) }:
let py = pkgs.python3.withPackages (p: [ p.wxpython p.pygobject3 ]);
in pkgs.stdenv.mkDerivation {
  pname = "honey-bun";
  version = "1.3.0";
  src = pkgs.lib.fileset.toSource {
    root = ./.;
    fileset = pkgs.lib.fileset.unions [ ./honey_bun ./data ./tests ./LICENSE ./README.md ];
  };
  nativeBuildInputs = [ pkgs.wrapGAppsHook3 pkgs.gobject-introspection ];
  buildInputs = [ pkgs.gtk3 py ];
  dontBuild = true;
  doCheck = true;
  checkPhase = ''
    patchShebangs tests
    PATH=${py}/bin:$PATH tests/run.sh
  '';
  installPhase = ''
    lib=$out/lib/honey-bun
    mkdir -p $lib $out/bin
    cp -r honey_bun data $lib/
    find $lib -name __pycache__ -prune -exec rm -r {} +
    install -Dm644 data/honey-bun.desktop $out/share/applications/honey-bun.desktop
    install -Dm644 LICENSE $out/share/doc/honey-bun/LICENSE
    makeWrapper ${py}/bin/python3 $out/bin/honey-bun-server \
      --add-flags $lib/honey_bun/server.py
  '';
  dontWrapGApps = true;
  postFixup = ''
    makeWrapper ${py}/bin/python3 $out/bin/honey-bun \
      --add-flags $out/lib/honey-bun/honey_bun/__main__.py \
      --set HONEY_BUN_COMMAND $out/bin/honey-bun \
      "''${gappsWrapperArgs[@]}" \
      --suffix PATH : ${pkgs.lib.makeBinPath [ pkgs.speechd pkgs.pipewire pkgs.xdg-utils ]}
  '';
  meta = {
    description = "Shared folders for Sona people, made for screen readers";
    homepage = "https://github.com/sona-groop/honey-bun";
    license = pkgs.lib.licenses.agpl3Plus;
    mainProgram = "honey-bun";
  };
}
