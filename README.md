# E-Commerce Customer Value and Purchase Prediction

SQL and Python workflows for customer purchase and 30-day purchase-value prediction using H&M transaction data.

## What this project predicts

The SQL snapshot is one row per customer and monthly snapshot date. Features summarize the prior 365 days; targets summarize the following 30 days.

- **Any purchase:** whether at least one transaction row appears in the next 30 days (`any_purchase_30d`).
- **Repeat purchase:** whether the customer purchases on more than one distinct day in the next 30 days (`purchase_days_30d > 1`).
- **Purchase value:** the sum of the dataset's normalized item prices in the next 30 days (`purchase_value_30d`). This is not currency-valued customer lifetime value.

The source has no order ID, so a transaction row represents an item-level record and a distinct purchase day is only a repeat-occasion proxy. Only customers with at least one transaction in the previous 365 days enter a snapshot. Customer profile fields come from one static customer table, so their historical values as of each snapshot are unavailable.

## Saved historical results

These numbers are copied from outputs saved in the original notebook. That notebook used `GroupShuffleSplit`, so customers were kept apart, but snapshots from the same dates were present on both sides. They are historical results, not a future-time backtest or results from the chronological workflow now in `notebooks/03_modeling.ipynb`. The original notebook did not record package versions.

| Original experiment | Saved metric values |
| --- | --- |
| Model 1, Random Forest | Weighted F1: 0.748681; ROC-AUC: 0.778730 |
| Model 2, value regression | R²: 0.196710; MAE: 0.039604 |
| Model 3, tuned Random Forest | Weighted F1: 0.915602; ROC-AUC: 0.823919 |
| Model 3, threshold 0.5 | Positive-class F1: 0.336336; precision: 0.231830; recall: 0.612396; ROC-AUC: 0.823919 |

For the saved Model 3 threshold-0.5 result, 5,792 of 83,624 rows were positive. These metrics should be interpreted with the split and target definitions from the original notebook in mind; they do not establish performance on future dates.

### Evaluation caveats

- Model 3 is imbalanced: positive rows were about 6.9% of the saved threshold-0.5 test output. Its weighted F1 is therefore not enough on its own; positive-class F1, precision, recall, and a business-selected threshold matter. The original tuning step maximized weighted F1, while the new temporal notebook selects a threshold by validation positive-class F1.
- The new SQL workflow only creates snapshots through August 2020. Its current test partition is therefore one monthly snapshot; a broader time-based test needs later data or additional out-of-time windows.
- A customer may occur in more than one temporal partition. This evaluates future snapshots for a population that may include known customers; it does not estimate performance on entirely new customers.
- Current `customers.csv` profile fields are static. If age or status changed after an earlier snapshot, those fields may contain future information relative to that snapshot.
- The old SQL workflow materialized a wide `dbo.transactions_full` table. The organized workflow uses `dbo.transactions_slim` with the same inner-join row filter; external queries that require the old wide object need a compatibility view or the old materialization step.

## Data

The source is the [H&M Personalized Fashion Recommendations Kaggle competition](https://www.kaggle.com/competitions/h-and-m-personalized-fashion-recommendations/data). The competition's original task is to rank articles for each customer over a seven-day period using MAP@12. This repository instead explores customer-level purchase behavior and value, so its targets do not reproduce the competition objective. Kaggle access requires accepting the competition rules.

Large source and processed files are excluded from Git. The repository includes a small `articles.csv` sample for inspection; it is not enough to run the snapshot workflow. Download all three source files (`articles.csv`, `customers.csv`, and `transactions_train.csv`) before running SQL.

## Setup

Use Python 3.12, create a virtual environment, and install the pinned development dependencies (including JupyterLab):

```powershell
py -3.12 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements-dev.txt
```

Configure Kaggle API credentials outside the repository using Kaggle's supported environment variables or its standard credentials file. `.env.example` lists the expected variable names, but the scripts do not load a `.env` file automatically. Do not commit credentials. Then download the source data:

```powershell
python scripts/download_data.py
```

The downloader skips files already present. Use `python scripts/download_data.py --force` to request replacements. The generated CSVs remain local under `data/raw/` and are ignored by Git.

## Run the project

### SQL Server workflow

The SQL scripts target SQL Server 2017 or newer. Create an `EcommerceDB` database first. In SQL Server Management Studio, enable SQLCMD Mode and set `RAW_DATA_DIR` in `sql/00_create_tables.sql` to a path visible to the SQL Server service account. Alternatively, pass the SQLCMD variable when running the script. The SQL account needs permission to create tables and bulk load files.

Run scripts in order:

1. `sql/00_create_tables.sql` — create and bulk-load the three source tables.
2. `sql/01_validate_sources.sql` — inspect row counts, nulls, keys, and unmatched IDs.
3. `sql/02_duplicate_analysis.sql` — inspect duplicate rows and their spend impact.
4. `sql/03_transactions_slim.sql` — create the narrow indexed transaction table.
5. `sql/04_customer_rfm.sql` — build customer-level RFM summaries and scores.
6. `sql/05_build_snapshot_dataset.sql` — build monthly features and 30-day targets.
7. `sql/06_validate_snapshot_dataset.sql` — validate the snapshot output.
8. `sql/07_customer_behavior_and_sales_analysis.sql` — run the retained customer, sales, and product analyses.

Export `dbo.repeat_purchase_dataset` as a **headered CSV** to `data/processed/repeat_purchase_dataset.csv`. `sql/scratch/08_session_57_diagnostics.sql` contains a retained exploratory diagnostic query and is not part of the required run order.

### Notebooks and Streamlit

From the repository root, after exporting the processed CSV:

```powershell
jupyter lab
```

Run `notebooks/01_eda.ipynb`, then `notebooks/02_features.ipynb`, then `notebooks/03_modeling.ipynb`. The modeling notebook uses chronological train, validation, and test snapshots; preprocessing is fit inside training pipelines. It compares simple value baselines and selects models/thresholds using validation data. It writes local model artifacts under `models/` only when run.

Start the dashboard with:

```powershell
streamlit run app/app.py
```

The app previews the processed snapshot and included catalog sample. Prediction controls appear only after the modeling notebook writes both expected local artifacts. Load only model artifacts you created and trust because `joblib` files can execute code when loaded.

### Optional deployment API bundle

The separate `deployment/` folder contains a FastAPI prediction API and a Streamlit inference interface that load the supplied deployment models. Use a separate Python 3.13 environment for this bundle; its pinned model dependencies differ from the main project's Python 3.12 environment. From the repository root, run:

```powershell
Set-Location deployment
py -3.13 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m uvicorn app:app --host 127.0.0.1 --port 8000
```

Open a second terminal, change to `deployment/`, activate `.venv`, then run `streamlit run streamlit_app.py`. The API exposes `/health`, `/metadata`, `/predict`, and `/predict/batch`. Model files are excluded from Git, so a fresh clone needs trusted copies of the deployment artifacts before either interface can load predictions. Do not load model files from an untrusted source.

Run automated checks with:

```powershell
ruff check .
pytest -q
```

## Repository layout

```text
data/raw/          Downloaded source CSVs (ignored)
data/processed/   SQL-exported snapshots (ignored)
data/sample/      Small catalog sample committed for inspection
sql/              Ordered SQL Server workflow
notebooks/        EDA, feature review, and modeling
notebooks/archive/ Historical full notebook, retained for reference only
src/              Reusable Python data, feature, training, and evaluation functions
app/              Streamlit preview and optional inference form
deployment/       Separate FastAPI and Streamlit inference bundle
docs/             Project documentation and discussion notes
scripts/          Data download helper
models/           Local model artifacts (ignored)
tests/            Unit tests for data, preprocessing, splits, and metrics
screenshots/      Reserved for project screenshots
```

## Team

Project team members and roles were not present in the repository files reviewed. Add the real names and roles here before publishing; no names are assumed.

## Missing / TODO

- Download `customers.csv` and `transactions_train.csv`, then build and export the processed snapshot to run notebooks, app predictions, or end-to-end checks.
- Re-run the chronological modeling workflow and record its actual test metrics; the saved results above are from the earlier random-split notebook.
- Confirm the project authors, team member names, and license choice before adding a `LICENSE` file.
- Check whether the static customer profile fields can be replaced with as-of-snapshot values to avoid using profile information that may have changed after each snapshot.
- Confirm the intended deployment setup and screenshots if a hosted dashboard is part of the discussion.
- Confirm the deployment artifact storage/transfer plan; model binaries are intentionally excluded from Git.
