"""Load and validate the SQL-exported customer snapshot data."""

from pathlib import Path

import pandas as pd


PROJECT_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_DATA_PATH = PROJECT_ROOT / "data" / "processed" / "repeat_purchase_dataset.csv"

DATASET_COLUMNS: list[str] = [
    "customer_id",
    "snapshot_date",
    "age",
    "club_member_status",
    "fashion_news_frequency",
    "active_flag",
    "fn_flag",
    "transaction_rows_365d",
    "purchase_days_365d",
    "total_spend_365d",
    "avg_row_price_365d",
    "unique_articles_365d",
    "recency_days",
    "channel_1_rows_365d",
    "channel_2_rows_365d",
    "channel_1_ratio_365d",
    "any_purchase_30d",
    "purchase_value_30d",
    "avg_purchase_value_30d",
    "purchase_rows_30d",
    "purchase_days_30d",
    "unique_articles_30d",
]


def load_repeat_purchase_dataset(
    path: Path | None = None,
    nrows: int | None = None,
) -> pd.DataFrame:
    """Read a headered snapshot CSV and validate its required columns.

    Args:
        path: CSV path. Defaults to data/processed/repeat_purchase_dataset.csv.
        nrows: Optional row limit for previews and lightweight checks.

    Returns:
        A DataFrame with customer IDs kept as strings and snapshot dates parsed.

    Raises:
        FileNotFoundError: If the snapshot CSV does not exist.
        ValueError: If required columns are missing or snapshot dates are invalid.
    """
    csv_path = Path(path) if path is not None else DEFAULT_DATA_PATH
    if not csv_path.exists():
        raise FileNotFoundError(f"Snapshot CSV was not found: {csv_path}")

    header = pd.read_csv(csv_path, nrows=0)
    missing_columns = [column for column in DATASET_COLUMNS if column not in header.columns]
    if missing_columns:
        raise ValueError(f"Snapshot CSV is missing required columns: {missing_columns}")

    frame = pd.read_csv(
        csv_path,
        dtype={"customer_id": "string"},
        parse_dates=["snapshot_date"],
        nrows=nrows,
    )
    frame["snapshot_date"] = pd.to_datetime(frame["snapshot_date"], errors="raise")
    return frame
