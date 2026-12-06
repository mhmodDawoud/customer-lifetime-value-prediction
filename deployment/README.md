# Deployment bundle

This folder contains the supplied FastAPI prediction API, a Streamlit inference page, and model metadata. It is separate from the repository's existing `app/app.py` dashboard.

## Local setup

The deployment model metadata records Python 3.13. Use a separate environment because these pinned model packages differ from the main project requirements. From the repository root in PowerShell:

```powershell
Set-Location deployment
py -3.13 -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m uvicorn app:app --host 127.0.0.1 --port 8000
```

For the Streamlit page, open another terminal, change to this folder, activate `.venv`, and run:

```powershell
streamlit run streamlit_app.py
```

The API provides `/health`, `/metadata`, `/predict`, and `/predict/batch` endpoints.

## Model artifacts

The supplied `.joblib` models and `model2_xgb.json` are ignored by Git and remain local. A fresh clone must receive these files from a trusted artifact store before inference will work. Do not load model files from an untrusted source. `metadata.json` and the pinned requirements are tracked so the expected model versions and environment are visible.

## Discussion items

- The model 3 threshold in `artifacts/metadata.json` is `0.431313...`; the archived notebook and Arabic project document show a historical tuned threshold near `0.7869`. Confirm which threshold matches the supplied model artifact before presenting it as the deployed result.
- The Arabic document calls the any-purchase target `repeat_purchase_30d`, while the current SQL workflow calls it `any_purchase_30d`. Align the labels in future documentation; the project also has a separate repeat-occasion target based on `purchase_days_30d > 1`.
- The model dependencies are separate from the root environment. Keep using this folder's `requirements.txt` for this API bundle.
