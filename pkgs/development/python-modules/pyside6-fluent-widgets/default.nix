{
  lib,
  buildPythonPackage,
  darkdetect,
  fetchPypi,
  pyside6,
  pysidesix-frameless-window,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyside6-fluent-widgets";
  version = "1.11.3";

  src = fetchPypi {
    inherit (finalAttrs) version;
    hash = "sha256-v7hqEuDYjt8aG0Mnt56Edndxug0qKUxMsf4XDgJuvBY=";
    pname = "pyside6_fluent_widgets";
  };

  doCheck = false;

  build-system = [ setuptools ];

  dependencies = [
    darkdetect
    pyside6
    pysidesix-frameless-window
  ];

  pyproject = true;

  pythonImportsCheck = [ "qfluentwidgets" ];

  meta = {
    description = "Fluent design widgets library based on PySide6";
    homepage = "https://github.com/zhiyiYo/PyQt-Fluent-Widgets";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ RoGreat ];
  };
})
