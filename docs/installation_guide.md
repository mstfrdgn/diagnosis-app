# Medical Diagnosis Assistant 1.3.0 – Installation Guide
 
## Files in this repo/folder
 
- `MedicalDiagnosisAssistant-1.3.0-setup.exe` – installer for Windows
- `MedicalDiagnosisAssistant-1.3.0-macOS.zip` – application for macOS
- Sample models (`.pkcls`): Dengue (Decision Tree, Random Forest, Naive Bayes, Logistic Regression), Zoo, Wine Quality, Congressional Voting, Titanic
- `Dengue_data.xlsx` – dengue dataset for batch prediction with the Dengue models (provided for this project; not publicly available)
 
## Windows
 
1. Download the setup file. Google Drive shows *"Google Drive can't scan this file for viruses"* because of the file size. Click **Download anyway**.
2. Double-click the setup file. If Windows shows *"Windows protected your PC"*, click **More info**, then **Run anyway**.
3. If your antivirus program scans the file first, wait until the scan is finished. Some antivirus programs show a message such as *"You must be logged in as an administrator"* during the scan. Close it and wait; the installer starts afterwards.
4. Confirm the administrator prompt (*"Do you want to allow this app to make changes to your device?"*) with **Yes** and follow the installation steps.
5. Start the application from the Start menu. The first launch may take a few minutes while Windows checks the files. Later launches take a few seconds.
 
## macOS
 
### macOS 15 (Sequoia) and later
 
1. Download the zip file and double-click it to unpack it. Move `diagnostic_app` to the Applications folder (optional).
2. Double-click `diagnostic_app`. macOS shows *"diagnostic_app" Not Opened*. Click **Done**. Do not move it to the Trash.
3. Open **System Settings → Privacy & Security** and scroll down to the **Security** section. Next to the message about `diagnostic_app` being blocked, click **Open Anyway** and enter your password. This button is shown for about one hour after the first attempt to open the app.
4. Open the application again and click **Open** when asked.
 
### macOS 14 (Sonoma) and earlier
 
1. Download the zip file and double-click it to unpack it.
2. Right-click (or Control-click) `diagnostic_app` and choose **Open**.
3. Click **Open** in the dialog that appears.
 
You only need to do this the first time.
 
> **Note:** On Macs with Apple Silicon (M1 or later), the application uses Rosetta. If it does not start, open Terminal and run the following command, then try again:
>
> ```bash
> softwareupdate --install-rosetta
> ```
 
## Getting started
 
1. Click **Open model (.pkcls)** and select one of the sample models.
2. Follow the configuration wizard: create groups, assign the variables to them, optionally set value ranges (by hand or with **Fill from data file**), and add a description of the model. The wizard cannot be skipped. To change the model's name, use the pencil icon next to the model on the home screen.
3. Enter the case values and click **Predict** to see the result. You can add an expert evaluation (your own diagnosis and notes) afterwards.
4. For many cases at once, use batch prediction with a CSV or Excel file whose columns match the model's variables, for example `Dengue_data.xlsx` for the Dengue models.
5. Previous predictions and batch runs are listed under **Sessions**.
6. User preferences, such as the theme, the display of probabilities, and the expert evaluation, can be changed under **Settings → Preferences**.
 
## Training your own models in Orange
 
The application supports classification models only. If the target variable is numeric (e.g. `quality` in Wine Quality), Orange treats it as continuous and trains a regression model. The model can be loaded, but the prediction fails with `cannot predict continuous distributions`.
 
To avoid this, place an **Edit Domain** widget between the dataset and the learner (e.g. **Datasets → Edit Domain → Tree**). In Edit Domain, select the target variable, change its type to **Categorical**, and click **Apply**. Then train the model and save it again.
 
If a model's classes have technical names (e.g. `0` and `1`), rename them with the **Edit Domain** widget before training, e.g. to `Negative` and `Positive`. The names are then shown in the results and in the expert evaluation.
 
## If something goes wrong
 
- If the application does not start, an error screen explains the likely cause. Click **Repair** first; it unpacks the application files again.
- If this does not help, click **Copy diagnostic report** and include it when reporting the problem.
- Log files can also be opened at any time under **Settings → App logs → Open log folder**.
 
