# Package a Deno script with vendored dependencies
{
  lib,
  stdenv,
  deno,
  jq,
  runtimeShell,
  runCommandNoCC,
}:

{
  name,
  src,
  lockFile,
  denoArgs ? [ ],
  denoDepsHash,
}:

let
  deps = stdenv.mkDerivation {
    name = "${name}-deps";
    inherit src;
    nativeBuildInputs = [ deno jq ];
    outputHashMode = "recursive";
    outputHashAlgo = "sha256";
    outputHash = denoDepsHash;

    phases = [
      "buildPhase"
      "installPhase"
    ];

    buildPhase = ''
      cp ${lockFile} deno.lock
      deno install --frozen --lock=deno.lock --vendor --entrypoint $src

      jq -r '.jsr | keys[]' deno.lock | while read -r specifier; do
        package="''${specifier%@*}"
        version="''${specifier##*@}"
        scope="''${package%/*}"
        jq -n --arg scope "''${scope#@}" --arg name "''${package##*/}" \
          --arg version "$version" \
          '{scope: $scope, name: $name, latest: $version, versions: {($version): {}}}' \
          > "vendor/jsr.io/$package/meta.json"
      done
    '';

    installPhase = ''
      cp -r vendor/ $out
    '';
  };

  extraArgs = lib.concatStringsSep " " denoArgs;
in
runCommandNoCC name
  {
    passthru = {
      inherit deps;
    };
  }
  ''
    mkdir -p $out/lib
    mkdir -p $out/bin

    ln -s ${deps} $out/lib/vendor

    fullpath="${src}"
    filename="''${fullpath##*/}"
    cp "${src}" $out/lib/$filename
    cp ${lockFile} $out/lib/deno.lock

    cat > $out/bin/${name} << EOF
    #!${runtimeShell}
    cd $out/lib
    exec ${deno}/bin/deno run --cached-only --frozen --lock=deno.lock --vendor=true ${extraArgs} $filename "\$@"
    EOF

    chmod +x $out/bin/${name}
  ''
