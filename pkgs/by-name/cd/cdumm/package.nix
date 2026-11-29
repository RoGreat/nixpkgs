{
  lib,
  fetchFromGitHub,
  copyDesktopItems,
  makeDesktopItem,
  nix-update-script,
  python3Packages,
  qt6,
  rustPlatform,
  xvfb,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "cdumm";
  version = "3.17.25";

  src = fetchFromGitHub {
    owner = "faisalkindi";
    repo = "CrimsonDesert-UltimateModsManager";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GAdz1T7b+WSgAq5HB0HeOu2GPwqpXob/OI2QrwdgPz8=";
  };

  postPatch = ''
    substituteInPlace src/cdumm/main.py \
      --replace-fail "Path(__file__).resolve().parents[2]" "Path(__file__).resolve().parents[1]"

    substituteInPlace src/cdumm/engine/nxm_handler.py \
      --replace-fail "{exe} -m cdumm.main" "cdumm"
  '';

  nativeBuildInputs = [
    copyDesktopItems
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
  ];

  nativeCheckInputs = [
    xvfb
  ]
  ++ (with python3Packages; [
    pytestCheckHook
    pytest-qt
    pytest-xvfb
  ]);

  postInstall = ''
    cp -a src/cdumm/translations $out/${python3Packages.python.sitePackages}/cdumm
    cp -a schemas $out/${python3Packages.python.sitePackages}
    cp -a field_schema $out/${python3Packages.python.sitePackages}
    cp -a assets $out/${python3Packages.python.sitePackages}
    install -D assets/cdumm-icon-square.png $out/share/icons/hicolor/512x512/apps/cdumm.png
  '';

  preFixup = ''
    makeWrapper ${python3Packages.python.interpreter} $out/bin/cdumm \
        --add-flags "-m cdumm.main" \
        ''${qtWrapperArgs[@]} \
        --set PYTHONPATH "$out/${python3Packages.python.sitePackages}:$PYTHONPATH"
  '';

  build-system = with python3Packages; [
    setuptools
  ];

  cdumm-native = python3Packages.buildPythonPackage rec {
    inherit (finalAttrs) src;
    pname = "cdumm-native";
    version = "0.1.0";
    nativeBuildInputs = with rustPlatform; [
      cargoSetupHook
      maturinBuildHook
    ];
    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit
        pname
        version
        src
        sourceRoot
        ;
      hash = "sha256-TVLNTlC2gKigeyyj09iH0MKOlmBIs6rCeeUHP+Nm3Ds=";
    };
    pyproject = true;
    sourceRoot = "${finalAttrs.src.name}/native";
  };

  dependencies = [
    finalAttrs.cdumm-native
  ]
  ++ (with python3Packages; [
    pyside6
    pyside6-fluent-widgets
    bsdiff4
    lz4
    cryptography
    privatebin
    lxml
    psutil
    certifi
    py7zr
    xxhash
    websocket-client
    pillow
  ]);

  desktopItems = [
    (makeDesktopItem {
      name = "cdumm";
      desktopName = "CDUMM";
      genericName = "Mod Manager";
      comment = "Crimson Desert Ultimate Mods Manager (native Linux build)";
      exec = "cdumm";
      icon = "cdumm";
      terminal = false;
      categories = [
        "Game"
        "Utility"
      ];
      startupWMClass = "cdumm";
      startupNotify = true;
    })
  ];

  disabledTestMarks = [ "slow" ];
  disabledTestPaths = [
    "tests/test_schema_verify.py" # Tests failed
    "tests/test_storeinfo_exchange_item_field.py" # Tests failed
  ];

  dontWrapQtApps = true;

  pyproject = true;

  pythonRemoveDeps = [
    "pyside6-essentials"
  ];

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "cdumm-native"
      ];
    };
  };

  meta = {
    description = "Crimson Desert Ultimate Mods Manager";
    homepage = "https://github.com/faisalkindi/CrimsonDesert-UltimateModsManager";
    changelog = "https://github.com/faisalkindi/CrimsonDesert-UltimateModsManager/blob/master/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ RoGreat ];
    platforms = lib.platforms.linux;
    mainProgram = "cdumm";
  };
})
