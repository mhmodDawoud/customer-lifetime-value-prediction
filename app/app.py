"""Small Streamlit preview for available project data."""

import sys
from pathlib import Path

import pandas as pd
import streamlit as st


PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from src.data import DEFAULT_DATA_PATH, load_repeat_purchase_dataset


SAMPLE_PATH = PROJECT_ROOT / "data" / "sample" / "articles_sample.csv"

st.set_page_config(page_title="Customer Intelligence", layout="wide")
st.title("E-Commerce Customer Intelligence")
st.caption("Customer snapshot data preview")

if DEFAULT_DATA_PATH.exists():
    snapshot = load_repeat_purchase_dataset()
    st.metric("Customer snapshot rows", f"{len(snapshot):,}")
    st.subheader("Processed snapshot preview")
    st.dataframe(snapshot.head(20), use_container_width=True)
else:
    st.info(
        "The processed customer snapshot is not available yet. Build "
        "dbo.repeat_purchase_dataset with the SQL scripts and export it to "
        "data/processed/repeat_purchase_dataset.csv without a header row."
    )

if SAMPLE_PATH.exists():
    st.subheader("Included catalog sample")
    st.dataframe(pd.read_csv(SAMPLE_PATH), use_container_width=True)

st.caption("No trained model artifact was supplied, so this page does not generate predictions.")
