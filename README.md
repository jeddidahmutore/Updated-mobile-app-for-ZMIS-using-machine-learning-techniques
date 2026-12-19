# ZMIS: Zambia Mining Intelligence System

[![CI](https://github.com/jephtahmutore/Updated-mobile-app-for-ZMIS-using-machine-learning-techniques/actions/workflows/ci.yml/badge.svg)](https://github.com/jephtahmutore/Updated-mobile-app-for-ZMIS-using-machine-learning-techniques/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.35%2B-02569B?logo=flutter&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-REST%20API-000000?logo=flask&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-PostGIS-4169E1?logo=postgresql&logoColor=white)
![scikit-learn](https://img.shields.io/badge/scikit--learn-XGBoost-F7931E?logo=scikitlearn&logoColor=white)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Mining is Zambia's largest export earner, yet the data regulators need is scattered across ministries, the revenue authority and the mining companies themselves. Production returns arrive in different formats, royalty and VAT refund claims are checked by hand, and revenue planning relies on spreadsheets that cannot react to copper and cobalt price swings. ZMIS is a cross platform mobile and web app, backed by a Flask API and a PostGIS database, that puts production reports, company records, revenue forecasts and machine learning fraud checks in one place for the people who regulate the sector.

ZMIS was built as my final year project at ZCAS University (2025). The full project report is in [`docs/ZMIS_Final_Year_Project_Report.docx`](docs/ZMIS_Final_Year_Project_Report.docx).

## Gallery

### App screens

Captured automatically by CI from the Flutter web build running against the Flask API and a PostGIS database filled with sample data (`backend/seed_demo.py`). Company names, reports and users in the screenshots are sample data.

<table>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/01_login.png" width="200"><br><sub><b>Login</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/02_register.png" width="200"><br><sub><b>Create account</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/03_admin_dashboard.png" width="200"><br><sub><b>Admin dashboard</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/04_navigation_drawer.png" width="200"><br><sub><b>Navigation</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/05_companies.png" width="200"><br><sub><b>Mining companies</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/06_company_detail.png" width="200"><br><sub><b>Company details</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/07_register_company.png" width="200"><br><sub><b>Register a company</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/08_production_reports.png" width="200"><br><sub><b>Production reports</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/09_report_detail.png" width="200"><br><sub><b>Report details</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/10_submit_report.png" width="200"><br><sub><b>Submit a report or CSV</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/11_revenue_prediction_form.png" width="200"><br><sub><b>Revenue prediction</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/12_revenue_prediction_result.png" width="200"><br><sub><b>Revenue prediction result</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/13_fraud_detection_form.png" width="200"><br><sub><b>Fraud detection</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/14_fraud_detection_result.png" width="200"><br><sub><b>Fraud detection result</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/15_forecast_form.png" width="200"><br><sub><b>Economic forecast</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/16_forecast_result.png" width="200"><br><sub><b>Forecast result</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/17_analytics_royalties.png" width="200"><br><sub><b>Analytics: royalties</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/18_analytics_revenue.png" width="200"><br><sub><b>Analytics: revenue</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/19_analytics_fraud.png" width="200"><br><sub><b>Analytics: fraud</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/20_user_management.png" width="200"><br><sub><b>User management</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/21_profile.png" width="200"><br><sub><b>Profile</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/22_settings.png" width="200"><br><sub><b>Settings</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/23_regulator_dashboard.png" width="200"><br><sub><b>Regulator dashboard</b></sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/24_analyst_dashboard.png" width="200"><br><sub><b>Analyst dashboard</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/25_inspector_dashboard.png" width="200"><br><sub><b>Inspector dashboard</b></sub></td>
  </tr>
</table>

The app has a dark theme (above, the default) and a light theme, switched with Dark Mode in Settings:

<table>
  <tr>
    <td align="center" width="20%"><img src="docs/screenshots/26_light_login.png" width="160"><br><sub><b>Login</b></sub></td>
    <td align="center" width="20%"><img src="docs/screenshots/27_light_admin_dashboard.png" width="160"><br><sub><b>Admin dashboard</b></sub></td>
    <td align="center" width="20%"><img src="docs/screenshots/28_light_companies.png" width="160"><br><sub><b>Companies</b></sub></td>
    <td align="center" width="20%"><img src="docs/screenshots/29_light_analytics.png" width="160"><br><sub><b>Analytics</b></sub></td>
    <td align="center" width="20%"><img src="docs/screenshots/30_light_settings.png" width="160"><br><sub><b>Settings</b></sub></td>
  </tr>
</table>

### Fraud model evaluation

The charts below are produced by the VAT refund fraud detection module (`backend/predictive_analytics/ZRA Tax Refund NEW`).

<table>
  <tr>
    <td align="center"><img src="backend/predictive_analytics/ZRA%20Tax%20Refund%20NEW/static/images/model_comparison.png" width="280"><br><sub><b>Model comparison</b> across the candidate classifiers</sub></td>
    <td align="center"><img src="backend/predictive_analytics/ZRA%20Tax%20Refund%20NEW/static/images/roc_curve.png" width="280"><br><sub><b>ROC curve</b> for the selected fraud model</sub></td>
    <td align="center"><img src="backend/predictive_analytics/ZRA%20Tax%20Refund%20NEW/static/images/confusion_matrix.png" width="280"><br><sub><b>Confusion matrix</b> on the held out test set</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="backend/predictive_analytics/ZRA%20Tax%20Refund%20NEW/static/images/feature_importance.png" width="280"><br><sub><b>Feature importance</b>: which claim attributes drive the risk score</sub></td>
    <td align="center"><img src="backend/predictive_analytics/ZRA%20Tax%20Refund%20NEW/static/images/class_balance.png" width="280"><br><sub><b>Class balance</b> of fraudulent and legitimate claims</sub></td>
    <td align="center"><img src="backend/predictive_analytics/ZRA%20Tax%20Refund%20NEW/static/images/fraud_distribution.png" width="280"><br><sub><b>Fraud distribution</b> across the claim data</sub></td>
  </tr>
</table>

## Features

| Area | What it does |
| --- | --- |
| Role based dashboards | Separate home screens for Administrator, Regulator, Analyst and Inspector, driven by the role in the JWT returned at login |
| Company registry | List, search, view and register mining companies and their licences |
| Production reports | Create, edit and review monthly production returns, plus bulk CSV upload (`sample_production_reports.csv` shows the format) |
| Revenue prediction | Predicts revenue for a company, mineral, quantity and market price using the trained regression model |
| Fraud detection | Scores a production report for risk, returns the risk level, the factors behind it and a recommended action |
| Revenue forecasting | Forecasts mining revenue, copper price sensitivity, price impact and multi scenario outlooks against Zambian economic indicators |
| Analytics | Dashboard statistics, mineral breakdown, monthly trends, company rankings, compliance overview, royalties and fraud statistics, drawn with fl_chart |
| User management | Admin screens for listing users and resetting passwords; profile editing and password change for every user |
| Light and dark themes | Theme preference stored on the device |
| REST API | Over 30 JWT protected endpoints with Swagger documentation |

## Architecture

```mermaid
flowchart LR
    subgraph Client["Flutter app (Android, iOS, web, desktop)"]
        UI["Screens<br/>dashboards, reports, predictions"] --> P["Providers<br/>state management"]
        P --> S["API services<br/>Dio + secure token storage"]
    end

    S -- "HTTPS + JWT" --> API

    subgraph Backend["Flask backend"]
        API["Blueprints<br/>auth, mining, ml, forecast, analytics"] --> ML["ML service<br/>revenue + fraud models"]
        API --> FC["Mining forecaster<br/>price and economic scenarios"]
        API --> DB[("PostgreSQL + PostGIS")]
        ML --> M[("ml_models/*.pkl")]
    end

    subgraph Training["Offline training (Jays_datasets/scripts)"]
        D["Mining production, commodity<br/>price and economic data"] --> T["train_advanced_models.py<br/>XGBoost, Random Forest, Gradient Boosting"]
        T --> M
    end
```

## Machine learning

**Two tasks, three model families.** The training pipeline in `Jays_datasets/scripts/train_advanced_models.py` fits XGBoost, Random Forest and Gradient Boosting models for

1. **Revenue prediction** (regression): estimated revenue from company, mineral, quantity produced, market price and engineered time and price features.
2. **Fraud detection** (classification): whether a production report looks anomalous, using quantity, price, revenue and reporting consistency features. Class imbalance is handled with class weighting (`class_weight='balanced'`, `scale_pos_weight`); the earlier `train_fraud_detection_model.py` and the ZRA module use SMOTE instead.

**Data.** About 64,000 records: Zambian mine production records for 10 major mines and companies, daily prices for copper, cobalt, gold, nickel, zinc and lead from 2015 to 2025, World Mining Data and USGS mineral summaries, and Zambian economic indicators. Much of the production and price history is synthetically generated around real production levels and market trends (see `Jays_datasets/DATA_COLLECTION_SUMMARY.md` and `DATASETS_DOCUMENTATION.md`), because firm level returns are not publicly available.

**Results** on the held out test split (`Jays_datasets/models/mega_model_results.csv`):

| Task | Model | Test metric |
| --- | --- | --- |
| Revenue prediction | Gradient Boosting (deployed) | R² 0.99999, MAE 523 |
| Revenue prediction | Random Forest | R² 0.99999, MAE 186 |
| Revenue prediction | XGBoost | R² 0.9996, MAE 6,340 |
| Fraud detection | Random Forest (deployed) | Accuracy 99.99%, F1 0.999, ROC AUC 0.99995 |
| Fraud detection | Gradient Boosting | Accuracy 99.99%, F1 0.999 |
| Fraud detection | XGBoost | Accuracy 99.97%, F1 0.996 |

These scores are close to perfect because the data is largely synthetic, and the generator's rules are easy for tree ensembles to learn. They show that the pipeline works end to end, not how the models would perform on real ZRA or Ministry returns. Validating on real, time ordered data is the main next step.

**How predictions are used.** `backend/app/services/ml_service.py` loads the Gradient Boosting revenue model, the Random Forest fraud model, their scalers and the label encoders from `backend/ml_models/`. The `/api/ml/predict-revenue` and `/api/ml/fraud-detection` endpoints return the prediction with a confidence score, the risk level, the risk factors that triggered it and a recommendation, which the app shows on the Revenue Prediction and Fraud Detection screens. If the model files are missing the service switches to a transparent rule based fallback, so the app still works before training.

The separate **ZRA VAT refund module** (`backend/predictive_analytics/ZRA Tax Refund NEW`) has its own notebooks, synthetic claim generator, Flask interface and the charts shown in the gallery. Its Gradient Boosting model reached ROC AUC 0.9999 and F1 0.995 on synthetic claims.

## Tech stack

| Layer | Technology |
| --- | --- |
| Mobile and web app | Flutter, Dart, Provider, go_router, Dio, fl_chart, flutter_secure_storage, file_picker |
| API | Python, Flask, Flask-JWT-Extended, Flask-CORS, Swagger (Flasgger), psycopg2 |
| Database | PostgreSQL with PostGIS |
| Machine learning | scikit-learn, XGBoost, pandas, NumPy, imbalanced learn (SMOTE), Jupyter |
| DevOps | Docker, Docker Compose, GitHub Actions, ngrok for device testing |

## Running it

### Backend and database with Docker

```bash
docker-compose up --build
```

This starts PostGIS on port 5432 (seeded from `database/setup.sql`) and the API on http://localhost:5000. Check http://localhost:5000/health.

### Backend without Docker

```bash
./setup.sh                  # creates the virtual environment and installs requirements
cd backend
cp .env.example .env        # set database credentials and JWT_SECRET_KEY
source venv/bin/activate
python setup_database.py
python app.py
```

Or run `python3 start.py` from the repository root. Endpoint documentation is in [`docs/API.md`](docs/API.md) and a Postman collection is in `backend/ZMIS_API.postman_collection.json`.

### Training the models

```bash
cd Jays_datasets/scripts
python train_advanced_models.py
```

Set `data_dir` and `output_dir` at the bottom of the script to your local paths, then copy the `*_mega.pkl` files into `backend/ml_models/`. Model binaries are not committed.

### Flutter app

```bash
cd "Zambia Mining Intelligence System"
flutter pub get
flutter run                 # pick an emulator, a device, or Chrome
```

Point the app at your backend by editing `baseUrl` in `lib/config/api_config.dart` (`http://10.0.2.2:5000` for the Android emulator, `http://localhost:5000` for web and iOS simulator, or an ngrok URL for a physical phone; see `NGROK_SETUP.md`).

## Project structure

```
.
├── Zambia Mining Intelligence System/   Flutter app (package zmis)
│   ├── lib/
│   │   ├── config/        routes, theme, API configuration
│   │   ├── models/        company, report, prediction, forecast, user
│   │   ├── providers/     state for auth, companies, reports, predictions, analytics
│   │   ├── screens/       dashboards per role, companies, reports, predictions, forecast
│   │   ├── services/api/  REST clients for each backend blueprint
│   │   └── widgets/       cards, fl_chart charts, navigation shell
│   └── test/
├── backend/
│   ├── app/               Flask blueprints, services (ML, forecaster, auth), models
│   ├── ml_models/         trained model files go here
│   ├── predictive_analytics/ZRA Tax Refund NEW/   VAT refund fraud module
│   └── Dockerfile
├── Jays_datasets/         raw data, training scripts, model results
├── database/setup.sql     PostGIS schema
├── docs/                  API, deployment, project report
└── docker-compose.yml
```

## Author

**Jeddidah Jephtah Mutore**, software engineer, Zimbabwe. [github.com/jephtahmutore](https://github.com/jephtahmutore)

Supervised by Mrs. Prudence Chukwugozi, ZCAS University.

## License

Released under the [MIT License](LICENSE).
