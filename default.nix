{ pkgs ? import <nixpkgs> {} }:

let
  x11-nim = pkgs.fetchFromGitHub {
    owner = "nim-lang";
    repo = "x11";
    rev = "1.2";
    sha256 = "sha256-jBNsv8meDvF2ySKewbA+rF2XS+gqydZUl1xhEevD15o=";
  };
  opengl-nim = pkgs.fetchFromGitHub {
    owner = "nim-lang";
    repo = "opengl";
    rev = "1.2.9";
    sha256 = "sha256-v3bMDobYQZqX0anBFIUfZx5q5/vxTHO6PDtKQlf5mgU=";
  };
in
pkgs.stdenv.mkDerivation rec {
  pname = "boomer";
  version = "0.0.1";

  src = ./.;

  nativeBuildInputs = [
    pkgs.nim
    pkgs.pkg-config
    pkgs.makeWrapper
  ];

  buildInputs = [
    pkgs.wayland
    pkgs.wayland-protocols
    pkgs.libGL
  ];

  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR
    nim -p:${x11-nim}/ -p:${opengl-nim}/src -d:release -d:wayland c src/boomer.nim
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dt $out/bin src/boomer
    install -Dm644 LICENSE -t $out/share/licenses/${pname}/
    install -Dm644 README.md -t $out/share/doc/${pname}/
    runHook postInstall
  '';

  postInstall = ''
    wrapProgram $out/bin/boomer \
      --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.grim ]}
  '';

  meta = with pkgs.lib; {
    description = "A zooming tool for Linux - Native Wayland version";
    homepage = "https://github.com/cxinu/zoomer";
    license = licenses.mit;
    platforms = platforms.linux;
    maintainers = [ ];
  };
}
