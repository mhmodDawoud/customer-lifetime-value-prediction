"""Streamlit preview and optional local model inference."""

from pathlib import Path

import joblib
import pandas as pd
from sklearn.pipeline import Pipeline
import streamlit as st

from src.data import DEFAULT_DATA_PATH, PROJECT_ROOT, load_repeat_purchase_dataset
from src.features import CATEGORICAL_FEATURES, FEATURES, NUMERICAL_FEATURES


SAMPLE_PATH = PROJECT_ROOT / "data" / "sample" / "articles_sample.csv"
MODEL_DIR = PROJECT_ROOT / "models"
PURCHASE_MODEL_PATH = MODEL_DIR / "purchase_pipeline.joblib"
VALUE_MODEL_PATH = MODEL_DIR / "conditional_value_pipeline.joblib"

st.set_page_config(page_title="Customer Intelligence", layout="wide")
st.title("E-Commerce Customer Intelligence")
st.caption("30-day customer purchase and value project")


@st.cache_data(show_spinner=False)
def load_snapshot_preview(path: Path, nrows: int = 1000) -> pd.DataFrame:
    """Load a small snapshot preview and cache it between Streamlit reruns."""
    return load_repeat_purchase_dataset(path=path, nrows=nrows)


@st.cache_resource(show_spinner=False)
def load_trained_pipelines(
    purchase_path: Path,
    value_path: Path,
) -> tuple[Pipeline, Pipeline]:
    """Load only the project's local, trusted joblib artifacts."""
    return joblib.load(purchase_path), joblib.load(value_path)


snapshot_preview = None
if DEFAULT_DATA_PATH.exists():
    try:
        snapshot_preview = load_snapshot_preview(DEFAULT_DATA_PATH)
        st.metric("Snapshot rows loaded for preview", f"{len(snapshot_preview):,}")
        st.subheader("Processed customer snapshot")
        st.dataframe(snapshot_preview.head(20), height=420)
    except (OSError, ValueError) as error:
        st.error(f"Could not read the processed snapshot: {error}")
else:
    st.info(
        "The processed customer snapshot is not available. Run the SQL workflow and export "
        "dbo.repeat_purchase_dataset to data/processed/repeat_purchase_dataset.csv with headers."
    )

if SAMPLE_PATH.exists():
    st.subheader("Included catalog sample")
    st.dataframe(pd.read_csv(SAMPLE_PATH, nrows=20), height=360)

if PURCHASE_MODEL_PATH.exists() and VALUE_MODEL_PATH.exists():
    st.subheader("Estimate one customer snapshot")
    st.caption(
        "Predictions require both pipelines trained from this repository. Only load model "
        "artifacts you created and trust; joblib files can execute code when loaded."
    )

    categorical_options = {}
    for column in CATEGORICAL_FEATURES:
        if snapshot_preview is not None and column in snapshot_preview:
            observed = sorted(snapshot_preview[column].dropna().astype(str).unique().tolist())
            categorical_options[column] = [""] + observed
        else:
            categorical_options[column] = None

    with st.form("snapshot-input"):
        numeric_values = {}
        columns = st.columns(2)
        for index, feature in enumerate(NUMERICAL_FEATURES):
            with columns[index % 2]:
                upper = 1.0 if feature == "channel_1_ratio_365d" else None
                numeric_values[feature] = st.number_input(
                    feature,
                    min_value=0.0,
                    max_value=upper,
                    value=0.0,
                )

        categorical_values = {}
        for column in CATEGORICAL_FEATURES:
            choices = categorical_options[column]
            if choices:
                categorical_values[column] = st.selectbox(column, choices)
            else:
                categorical_values[column] = st.text_input(column)
        submitted = st.form_submit_button("Estimate")

    if submitted:
        row = {**numeric_values, **categorical_values}
        input_frame = pd.DataFrame([{feature: row[feature] for feature in FEATURES}])
        try:
            purchase_pipeline, value_pipeline = load_trained_pipelines(
                PURCHASE_MODEL_PATH, VALUE_MODEL_PATH
            )
            purchase_probability = float(purchase_pipeline.predict_proba(input_frame)[0, 1])
            conditional_value = max(float(value_pipeline.predict(input_frame)[0]), 0.0)
            st.metric("Purchase probability", f"{purchase_probability:.1%}")
            st.metric("Conditional 30-day purchase value", f"{conditional_value:.5f}")
            st.metric(
                "Expected 30-day purchase value",
                f"{purchase_probability * conditional_value:.5f}",
            )
        except (OSError, ValueError, AttributeError) as error:
            st.error(f"Could not load or use the local model pipelines: {error}")
else:
    st.caption("No trained model artifacts were supplied; prediction controls are unavailable.")
