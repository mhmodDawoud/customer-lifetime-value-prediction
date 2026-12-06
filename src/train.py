"""Temporal data splits and reusable model-fitting helpers."""

from dataclasses import dataclass
from pathlib import Path
from typing import Literal

import joblib
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import Lasso, LogisticRegression
from sklearn.model_selection import GroupShuffleSplit
from sklearn.pipeline import Pipeline
from xgboost import XGBClassifier

from src.features import build_preprocessor


ClassifierName = Literal["logistic_regression", "random_forest", "xgboost"]


@dataclass(frozen=True)
class TemporalSplit:
    """Chronological train/validation/test frames with one-month gaps."""

    train: pd.DataFrame
    validation: pd.DataFrame
    test: pd.DataFrame


def temporal_train_validation_test_split(
    frame: pd.DataFrame,
    date_column: str = "snapshot_date",
) -> TemporalSplit:
    """Split the known monthly snapshots without training on future dates.

    Training uses snapshots through 2020-04-01, validation uses 2020-06-01,
    and test uses 2020-08-01 onward. May and July are left as one-month gaps
    because their 30-day targets approach the following snapshot windows.
    """
    dates = pd.to_datetime(frame[date_column], errors="raise")
    train = frame.loc[dates <= pd.Timestamp("2020-04-01")].copy()
    validation = frame.loc[dates == pd.Timestamp("2020-06-01")].copy()
    test = frame.loc[dates >= pd.Timestamp("2020-08-01")].copy()
    if train.empty or validation.empty or test.empty:
        raise ValueError(
            "Temporal split needs rows through 2020-04-01 and snapshots on "
            "2020-06-01 and 2020-08-01 or later."
        )
    return TemporalSplit(train=train, validation=validation, test=test)


def grouped_train_test_split(
    features: pd.DataFrame,
    target: pd.Series,
    groups: pd.Series,
    test_size: float = 0.2,
    random_state: int = 42,
) -> tuple[pd.DataFrame, pd.DataFrame, pd.Series, pd.Series]:
    """Keep each customer in only one partition for grouped diagnostics."""
    splitter = GroupShuffleSplit(
        n_splits=1,
        test_size=test_size,
        random_state=random_state,
    )
    train_index, test_index = next(splitter.split(features, target, groups=groups))
    train_groups = set(groups.iloc[train_index])
    test_groups = set(groups.iloc[test_index])
    if train_groups.intersection(test_groups):
        raise ValueError("Customer overlap found between grouped partitions.")
    return (
        features.iloc[train_index].copy(),
        features.iloc[test_index].copy(),
        target.iloc[train_index].copy(),
        target.iloc[test_index].copy(),
    )


def train_classifier(
    features: pd.DataFrame,
    target: pd.Series,
    model_name: ClassifierName,
    random_state: int = 42,
) -> Pipeline:
    """Fit a classifier pipeline on the supplied training rows only."""
    positive_count = int((target == 1).sum())
    negative_count = int((target == 0).sum())
    if positive_count == 0 or negative_count == 0:
        raise ValueError("Training target must contain both classes.")

    if model_name == "logistic_regression":
        estimator = LogisticRegression(
            max_iter=1000,
            class_weight="balanced",
            random_state=random_state,
        )
    elif model_name == "random_forest":
        estimator = RandomForestClassifier(
            n_estimators=300,
            max_depth=15,
            min_samples_split=10,
            min_samples_leaf=5,
            class_weight="balanced",
            random_state=random_state,
            n_jobs=-1,
        )
    elif model_name == "xgboost":
        estimator = XGBClassifier(
            n_estimators=300,
            max_depth=5,
            learning_rate=0.05,
            subsample=0.8,
            colsample_bytree=0.8,
            scale_pos_weight=negative_count / positive_count,
            eval_metric="logloss",
            random_state=random_state,
            n_jobs=-1,
        )
    else:
        raise ValueError(f"Unsupported classifier: {model_name}")

    pipeline = Pipeline(
        steps=[("preprocessor", build_preprocessor()), ("model", estimator)]
    )
    pipeline.fit(features, target)
    return pipeline


def train_conditional_value_model(
    features: pd.DataFrame,
    target: pd.Series,
) -> Pipeline:
    """Fit the original Lasso value model on positive training targets only."""
    positive_rows = target > 0
    if not positive_rows.any():
        raise ValueError("Conditional value model needs positive training targets.")
    pipeline = Pipeline(
        steps=[
            ("preprocessor", build_preprocessor()),
            ("model", Lasso(alpha=0.0001, max_iter=10000)),
        ]
    )
    pipeline.fit(features.loc[positive_rows], target.loc[positive_rows])
    return pipeline


def save_pipeline(pipeline: Pipeline, path: Path) -> Path:
    """Save a locally trained pipeline; load only artifacts you trust."""
    artifact_path = Path(path)
    artifact_path.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump(pipeline, artifact_path)
    return artifact_path
