{
  lib,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonPackage rec {
  pname = "garmin-grafana";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "arpanghosh8453";
    repo = "garmin-grafana";
    tag = "v${version}";
    hash = "sha256-AKm40ruVSlRibxzGkIEvz2FQAQ8ealw4A85TJZgXJz0=";
  };

  patches = [ ./fix-garmin-fetch-entry-point.patch ];

  build-system = with python3Packages; [ setuptools ];

  nativeBuildInputs = with python3Packages; [ pyprojectVersionPatchHook ];

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'requires-python = "==3.13.*"' 'requires-python = ">=3.13"' \
      --replace-fail 'dotenv==0.9.9' 'python-dotenv' \
      --replace-fail 'psycopg[binary]' 'psycopg'
  '';

  pythonRelaxDeps = true;

  dependencies = with python3Packages; [
    fitparse
    garminconnect
    influxdb
    influxdb3-python
    pandas
    psycopg
    python-dotenv
  ];

  doCheck = false; # there are no tests

  pythonImportsCheck = [
    "garmin_grafana"
    "garmin_grafana.postgres_backend"
  ];

  postInstall = ''
    install -Dt $out/share/grafana-dashboards -m644 Grafana_Dashboard/Garmin-Grafana-Dashboard.json
  '';

  passthru.grafana-dashboard = "${placeholder "out"}/share/grafana-dashboards/Garmin-Grafana-Dashboard.json";

  meta = {
    description = "Export Garmin data to InfluxDB";
    longDescription = ''
      A Python script to fetch Garmin health data and populate that in an InfluxDB database,
      for visualizing long-term health trends with Grafana
    '';
    homepage = "https://github.com/arpanghosh8453/garmin-grafana";
    changelog = "https://github.com/arpanghosh8453/garmin-grafana/releases/tag/v${version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ aciceri ];
    mainProgram = "garmin-fetch";
    platforms = lib.platforms.linux;
  };
}
