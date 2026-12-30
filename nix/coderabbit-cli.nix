{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  autoPatchelfHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "coderabbit-cli";
  version = "1.20261221.1";

  src = fetchurl {
    url = "https://cli.coderabbit.ai/releases/${finalAttrs.version}/coderabbit-linux-x64.zip";
    hash = "sha256-oNyulT7anFVfnOuo/JfyCWtRo7tH16gCHeB7loZ9La0=";
  };

  nativeBuildInputs = [
    unzip
    autoPatchelfHook
  ];
  sourceRoot = ".";
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 coderabbit "$out/bin/coderabbit"
    ln -s coderabbit "$out/bin/cr"
    runHook postInstall
  '';

  meta = {
    description = "CodeRabbit command-line interface";
    homepage = "https://docs.coderabbit.ai/cli";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "coderabbit";
    platforms = [ "x86_64-linux" ];
  };
})
