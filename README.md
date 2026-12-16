# Medical Diagnosis Assistant

A desktop application for Windows and macOS that turns a classification model trained in [Orange](https://orangedatamining.com/) into a ready-to-use diagnostic tool. You load a saved Orange model (`.pkcls`), the application reads the model's input variables and builds a data entry form from them, and you can then enter case data, see the prediction with its class probabilities, and record your own evaluation. No programming knowledge is required, and everything runs locally on your computer.

The application was developed as part of the bachelor's thesis *Development of a Desktop Application for Supporting Medical Diagnoses Based on Orange Models* at the University of Bremen. The version described in the thesis is **1.3.0**.

> **Note:** This application is intended for research and educational use, for example in workshops. It is not a certified medical device and must not be used for clinical decision-making.

## Academic background

- **Author:** Mustafa Erdogan
- **First supervisor:** Prof. Dr. Peter Haddawy
- **Second supervisor:** Dr. Thomas Barkowsky
- **Submission:** December 2026

## Features

- **Automatic form generation** – the input fields are derived from the domain of the loaded Orange model: number fields for numeric variables and drop-down lists for categorical variables.
- **Works with different algorithms** – models whose algorithms transform the data internally (for example one-hot encoding in Logistic Regression and Random Forest, or discretization in Naive Bayes) still produce a form with the original input variables.
- **Configuration wizard** – group the variables into pages of the form, set value ranges for numeric variables (by hand or filled from a data file), and edit the model description, without writing any code.
- **Prediction with probabilities** – the predicted class is shown together with the probabilities of all classes.
- **New case / Edit this case** – after a prediction, start over with an empty form or return to the form with the current values.
- **Expert evaluation** – optionally record your own diagnosis (from the classes of the model, plus an optional "Uncertain" option) and notes for each case.
- **Session log** – every prediction and evaluation is written to a local CSV file and can be reviewed in the Sessions screen.
- **Batch prediction** – predict many cases at once from a CSV or Excel file.
- **Built-in help** – a help page (the **?** icon on the home screen) covers getting started, training models in Orange, the batch file format, value ranges, logs, and troubleshooting.
- **Fully local** – no internet connection and no external server are needed. Python and the Orange library are bundled with the application.

## Screenshots

Screenshots of all screens can be found in [`docs/screenshots/`](docs/screenshots/).

## Installation

Download the installer for Windows or the zip archive for macOS from the [Releases](../../releases) page.

The application is not signed with a code signing certificate, so both operating systems show a warning the first time you open it.

### Windows

1. Run `MedicalDiagnosisAssistant-1.3.0-setup.exe`.
2. If Windows shows "Windows protected your PC", click **More info** and then **Run anyway**.
3. If your antivirus program scans the file first, wait until the scan is finished. Some antivirus programs show a misleading message such as "You must be logged in as an administrator" during the scan. Close it and wait; the installer starts afterwards.
4. Confirm the administrator prompt and follow the installation steps.
5. Start the application from the Start menu. The first launch may take a few minutes while the bundled backend is unpacked and checked by Windows. Later launches take a few seconds.

### macOS 15 (Sequoia) and later

1. Unpack the zip archive and (optionally) move `diagnostic_app` to the Applications folder.
2. Open `diagnostic_app`. macOS shows that the app was not opened. Click **Done** (do not move it to the Trash).
3. Open **System Settings → Privacy & Security**, scroll down to the Security section, click **Open Anyway** next to the message about `diagnostic_app`, and enter your password.
4. Open the application again and click **Open** when asked.

### macOS 14 (Sonoma) and earlier

Right-click (or Control-click) `diagnostic_app`, choose **Open**, and confirm with **Open**.

The macOS version is built for Intel processors. On Macs with Apple Silicon it runs via Rosetta. If it does not start, run `softwareupdate --install-rosetta` in Terminal and try again.

## Getting started

1. Click **Open model (.pkcls)** and select a model, for example one of the models in [`samples/`](samples/).
2. Follow the configuration wizard: create groups, assign the variables to them, and optionally set value ranges, by hand or with **Fill from data file** (the minimum and maximum of each numeric column, rounded outwards to two decimals).
3. Enter the case values and click **Predict** to see the result. You can add an expert evaluation (your own diagnosis and notes) afterwards.
4. Click **New case** for an empty form, or **Edit this case** to return to the form with the current values.
5. For many cases at once, use **Batch predict from CSV** with a CSV or Excel file whose columns match the model's variables. The **?** icon next to it explains the file format.
6. Previous predictions and batch runs are listed under **Sessions**.
7. Preferences such as the theme, the display of probabilities, and the expert evaluation can be changed under **Settings → Preferences**. You can rename a model with the pencil icon on the home screen.
8. The **?** icon on the home screen opens the help page.

## Training your own models in Orange

- Build a workflow such as **File → Learner (e.g. Tree) → Save Model** and save the model as a `.pkcls` file.
- Data from the **Datasets** widget can be saved as CSV or Excel with the **Save Data** widget, for batch prediction and for filling value ranges from a file.
- **Only classification models are supported.** If the target variable is numeric (for example *quality* in the Wine Quality dataset), Orange trains a regression model, and the prediction fails with "cannot predict continuous distributions". Place an **Edit Domain** widget between the dataset and the learner, change the type of the target variable to *Categorical*, and train the model again.
- If the classes have technical names (for example `0` and `1`), rename them with **Edit Domain** before training (for example to `Negative` and `Positive`). The names are then shown in the results and in the expert evaluation.

## Files and settings

| File | Location | Purpose |
|---|---|---|
| `app_config.yaml` | Documents folder | Application-wide settings. Most of them can be changed in the Settings screen; technical settings (backend address, port, startup timeout, log path, timestamp format) are edited in the file and reloaded in Settings. |
| `model_configs.json` | Documents folder | Configuration of each model (groups, value ranges, display name, description). |
| Session logs (`*.csv`) | Documents folder | One log per model, plus one result file per batch run. |
| Application logs | Windows: `%APPDATA%\com.diagnostic\diagnostic_app\logs`<br>macOS: `~/Library/Application Support/com.diagnostic.diagnosticApp/logs` | `app.log` and `backend.log`, for troubleshooting. Can be opened under **Settings → App logs → Open log folder**. |

These files are not deleted when the application is uninstalled. If `app_config.yaml` is invalid, the application starts with default settings, shows a warning in Settings, and never overwrites the file.

## Troubleshooting

- If the application does not start, an error screen explains the likely cause. Click **Repair** first; it stops the backend and unpacks the application files again.
- If this does not help, click **Copy diagnostic report** and include it when reporting the problem.

## Building from source

Requirements: the [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.3 or later, with desktop support enabled) and Python 3.

**Windows**

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build_all.ps1
# optionally with a specific interpreter:
powershell -ExecutionPolicy Bypass -File scripts\build_all.ps1 -Python C:\Python312\python.exe
# create the installer (requires Inno Setup 6.3 or later):
powershell -ExecutionPolicy Bypass -File scripts\build_installer.ps1
```

**macOS**

```bash
scripts/build_all.sh
# optionally with a specific interpreter:
PYTHON=/opt/homebrew/bin/python3.12 scripts/build_all.sh
```

The build scripts create a separate Python environment, install the packages from `backend/requirements.txt`, bundle the backend with PyInstaller, and build the Flutter application around it.

For development, the backend can also be started directly with Python, and the frontend with `flutter run -d windows` or `flutter run -d macos` from the `frontend/` folder.

## Project structure

```
backend/     Python backend (FastAPI): loads Orange models and computes predictions
frontend/    Flutter desktop application: forms, configuration wizard, sessions, settings
config/      Default application configuration (app_config.yaml)
installer/   Inno Setup script for the Windows installer
scripts/     Build scripts for Windows and macOS
samples/     Example models trained on public datasets and on a simulated dengue dataset
test_data/   Small models used for automated tests
docs/        Implementation plan, installation guide, and screenshots
```

## Sample models

The [`samples/`](samples/) folder contains classification models trained in Orange on public datasets and on a simulated dengue dataset:

| Model | Dataset | Algorithm | Input variables | Classes |
|---|---|---|---|---|
| `titanic_model.pkcls` | Titanic | Decision Tree | 3 categorical | 2 |
| `voting_model.pkcls` | Congressional Voting Records | Decision Tree | 16 categorical | 2 |
| `zoo_model.pkcls` | Zoo | Decision Tree | 16 categorical | 7 |
| `wine_quality_model_withedit.pkcls` | Wine Quality (red) | Decision Tree | 11 numeric | 6 |
| `dengue_decision_tree.pkcls` | Dengue (simulated) | Decision Tree | 8 categorical, 9 numeric | 2 |
| `dengue_logistic_regression.pkcls` | Dengue (simulated) | Logistic Regression | 8 categorical, 9 numeric | 2 |
| `dengue_random_forest_withedit.pkcls` | Dengue (simulated) | Random Forest | 8 categorical, 9 numeric | 2 |
| `dengue_naive_bayes.pkcls` | Dengue (simulated) | Naive Bayes | 8 categorical, 9 numeric | 2 |

The dengue dataset (`Dengue_data.xlsx`) is a simulated dataset generated on the basis of the data of Sa-ngamuang et al. (2018) and was provided by Prof. Dr. Peter Haddawy. The dengue models are shared with his permission. The dataset itself is not included.

## Limitations

- Supports classification models created with Orange only (no regression models).
- Does not explain predictions or the effect of missing values; all fields of the form are optional.
- Not integrated into clinical workflows or electronic health records, and not certified as a medical device.
- The application is not code-signed, which leads to warnings during installation.
- Only open model files from trusted sources. .pkcls files are Python pickle files, and loading a file from an unknown source can run code on your computer.

## License

Copyright (C) 2026 Mustafa Erdogan

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version. See the [LICENSE](LICENSE) file for the full text.

### Third-party software

The Windows installer and the macOS application bundle the following software:

- Orange3 (GPL-3.0-or-later), Bioinformatics Laboratory, University of Ljubljana
- Python and its libraries, including FastAPI (MIT) and scikit-learn (BSD-3-Clause)
- Flutter (BSD-3-Clause)

Their source code is available from the respective projects.
