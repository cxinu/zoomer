{ stdenv, fetchFromGitHub, nim, pkg-config, makeWrapper, wayland, wayland-protocols, libGL, grim, lib }:

let
  x11-nim = fetchFromGitHub {
    owner = "nim-lang";
    repo = "x11";
    rev = "1.2";
    sha256 = "sha256-jBNsv8meDvF2ySKewbA+rF2XS+gqydZUl1xhEevD15o=";
  };
  opengl-nim = fetchFromGitHub {
    owner = "nim-lang";
    repo = "opengl";
    rev = "1.2.9";
    sha256 = "sha256-v3bMDobYQZqX0anBFIUfZx5q5/vxTHO6PDtKQlf5mgU=";
  };
in stdenv.mkDerivation rec {
  pname = "boomer";
  version = "0.0.1";

  src = ../.;

  nativeBuildInputs = [ nim pkg-config makeWrapper ];
  buildInputs = [ wayland wayland-protocols libGL ];

  buildPhase = ''
    export HOME=$TMPDIR
    nim -p:${x11-nim}/ -p:${opengl-nim}/src -d:release -d:wayland c src/boomer.nim
  '';

  installPhase = ''
    install -Dt $out/bin src/boomer
    install -Dm644 LICENSE -t $out/share/licenses/${pname}/
    install -Dm644 README.md -t $out/share/doc/${pname}/
  '';

  postInstall = ''
    wrapProgram $out/bin/boomer \
      --prefix PATH : ${lib.makeBinPath [ grim ]}
  '';

  meta = with lib; {
    description = "A zooming tool for Linux - Native Wayland version";
    homepage = "https://github.com/cxinu/zoomer";
    license = licenses.mit;
    platforms = platforms.linux;
  };
}
