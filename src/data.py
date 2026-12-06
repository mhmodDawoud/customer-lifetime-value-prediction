"""Load the customer snapshot dataset used by the notebooks and dashboard."""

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
    "repeat_purchase_30d",
    "purchase_value_30d",
    "avg_purchase_value_30d",
    "purchase_rows_30d",
    "purchase_days_30d",
    "unique_articles_30d",
]


def load_repeat_purchase_dataset(path: Path | None = None) -> pd.DataFrame:
    """Load the headerless SQL export used in the original modeling notebook.

    Args:
        path: Optional CSV path. Defaults to the project processed-data folder.

    Returns:
        The customer snapshot rows with the original notebook's column names.
    """
    csv_path = path or DEFAULT_DATA_PATH
    return pd.read_csv(csv_path, names=DATASET_COLUMNS)
