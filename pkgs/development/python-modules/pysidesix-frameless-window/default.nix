{
  lib,
  buildPythonPackage,
  fetchPypi,
  pyside6,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pysidesix-frameless-window";
  version = "0.8.2";

  src = fetchPypi {
    inherit (finalAttrs) version;
    hash = "sha256-PLv4r9OQ2p6kP8l9SjpCxTaq8I0kSnIrEU7/AFS3/ww=";
    pname = "pysidesix_frameless_window";
  };

  doCheck = false;

  build-system = [ setuptools ];

  dependencies = [ pyside6 ];

  pyproject = true;

  pythonImportsCheck = [ "qframelesswindow" ];

  meta = {
    description = "Frameless window based on PySide6";
    homepage = "https://github.com/zhiyiYo/PyQt-Frameless-Window";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ RoGreat ];
  };
})
