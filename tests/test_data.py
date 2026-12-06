import pandas as pd
import pytest

from src.data import DATASET_COLUMNS, load_repeat_purchase_dataset


def test_loader_rejects_missing_required_columns(tmp_path):
    csv_path = tmp_path / "incomplete.csv"
    pd.DataFrame({"customer_id": ["customer-1"], "not_a_required_column": [1]}).to_csv(
        csv_path, index=False
    )

    with pytest.raises(ValueError, match="missing required columns"):
        load_repeat_purchase_dataset(csv_path)


def test_loader_parses_dates_and_keeps_customer_id_as_string(tmp_path):
    csv_path = tmp_path / "snapshot.csv"
    row = {column: 0 for column in DATASET_COLUMNS}
    row.update(
        customer_id="0000123",
        snapshot_date="2020-06-01",
        club_member_status="ACTIVE",
        fashion_news_frequency="Regularly",
    )
    pd.DataFrame([row]).to_csv(csv_path, index=False)

    loaded = load_repeat_purchase_dataset(csv_path, nrows=1)

    assert loaded.loc[0, "customer_id"] == "0000123"
    assert pd.api.types.is_datetime64_any_dtype(loaded["snapshot_date"])

