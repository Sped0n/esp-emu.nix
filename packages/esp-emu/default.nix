{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
}:
let
  sources = {
    x86_64-linux = {
      target = "x86_64-unknown-linux-gnu";
      hash = "sha256-aRPg3KCAI+0OKYSZoF7wVRj+7PyoxoEsqT69n+Wtuck=";
    };
    aarch64-linux = {
      target = "aarch64-unknown-linux-gnu";
      hash = "sha256-2zVHzYJJY6UXo3LNZGtj5BghEBApNLWgIHKvV96c9I8=";
    };
    aarch64-darwin = {
      target = "aarch64-apple-darwin";
      hash = "sha256-kr5xppUpNM4MRN2WdU/pSzAVaz5yEu3Rha1I3gdvMzY=";
    };
  };
  source =
    sources.${stdenvNoCC.hostPlatform.system}
      or (throw "esp-emu is unsupported on ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "esp-emu";
  version = "1.5.0";

  src = fetchurl {
    url = "https://github.com/espressif/esp-emulator/releases/download/v${finalAttrs.version}/esp-emu-${finalAttrs.version}-${source.target}.tar.gz";
    inherit (source) hash;
  };

  nativeBuildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [ autoPatchelfHook ];

  dontConfigure = true;
  dontBuild = true;
  # Preserve the upstream binaries, including the macOS code signature.
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 esp-emu "$out/bin/esp-emu"
    runHook postInstall
  '';

  doInstallCheck = stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/esp-emu" --version
    "$out/bin/esp-emu" --help > /dev/null
    runHook postInstallCheck
  '';

  meta = {
    description = "Prebuilt emulator for Espressif ESP32 series SoCs";
    homepage = "https://github.com/espressif/esp-emulator";
    license = lib.licenses.asl20;
    mainProgram = "esp-emu";
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
