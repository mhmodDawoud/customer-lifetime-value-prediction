import numpy as np
import pandas as pd

from src.features import CATEGORICAL_FEATURES, FEATURES, NUMERICAL_FEATURES, build_preprocessor
from src.train import grouped_train_test_split, temporal_train_validation_test_split


def _feature_frame(rows=8):
    frame = pd.DataFrame({name: [1.0] * rows for name in NUMERICAL_FEATURES})
    frame["age"] = [None, 30.0] * (rows // 2)
    frame[CATEGORICAL_FEATURES[0]] = ["ACTIVE"] * rows
    frame[CATEGORICAL_FEATURES[1]] = ["Regularly"] * rows
    return frame[FEATURES]


def test_preprocessor_handles_missing_values_and_unseen_categories():
    train = _feature_frame()
    test = _feature_frame(2)
    test.loc[:, CATEGORICAL_FEATURES[0]] = "UNSEEN"
    preprocessor = build_preprocessor()

    train_result = preprocessor.fit_transform(train)
    test_result = preprocessor.transform(test)

    assert train_result.shape[1] == test_result.shape[1]
    dense_result = (
        train_result.toarray() if hasattr(train_result, "toarray") else train_result
    )
    assert np.isfinite(dense_result).all()


def test_grouped_split_keeps_customers_in_one_partition():
    features = _feature_frame(20)
    target = pd.Series([0, 1] * 10)
    groups = pd.Series([f"customer-{index // 2}" for index in range(20)])

    x_train, x_test, _, _ = grouped_train_test_split(features, target, groups)

    assert set(groups.loc[x_train.index]).isdisjoint(set(groups.loc[x_test.index]))


def test_temporal_split_has_validation_and_test_after_training():
    dates = pd.to_datetime(
        ["2020-04-01", "2020-05-01", "2020-06-01", "2020-07-01", "2020-08-01"]
    )
    frame = pd.DataFrame({"snapshot_date": dates, "value": range(5)})

    split = temporal_train_validation_test_split(frame)

    assert split.train["snapshot_date"].max() < split.validation["snapshot_date"].min()
    assert split.validation["snapshot_date"].max() < split.test["snapshot_date"].min()
    assert split.train.shape[0] == 1
