"""Training-data helpers for customer-grouped model evaluation."""

from typing import TypeAlias

import pandas as pd
from sklearn.model_selection import GroupShuffleSplit


SplitResult: TypeAlias = tuple[pd.DataFrame, pd.DataFrame, pd.Series, pd.Series]


def grouped_train_test_split(
    features: pd.DataFrame,
    target: pd.Series,
    groups: pd.Series,
    test_size: float = 0.2,
    random_state: int = 42,
) -> SplitResult:
    """Split rows so one customer's snapshots cannot span train and test.

    Args:
        features: Predictor columns.
        target: Target values aligned by row with ``features``.
        groups: Customer identifier for each row, aligned with ``features``.
        test_size: Fraction of groups assigned to the test set.
        random_state: Seed used by scikit-learn's group shuffle splitter.

    Returns:
        Training features, test features, training target, and test target.
    """
    splitter = GroupShuffleSplit(
        n_splits=1,
        test_size=test_size,
        random_state=random_state,
    )
    train_idx, test_idx = next(splitter.split(features, target, groups=groups))

    x_train = features.iloc[train_idx].copy()
    x_test = features.iloc[test_idx].copy()
    y_train = target.iloc[train_idx].copy()
    y_test = target.iloc[test_idx].copy()

    train_customers = set(groups.iloc[train_idx])
    test_customers = set(groups.iloc[test_idx])
    overlap = train_customers.intersection(test_customers)

    print("Training shape:", x_train.shape)
    print("Testing shape:", x_test.shape)
    print("Customer overlap:", len(overlap))

    if overlap:
        raise ValueError("Customer leakage detected between train and test.")

    return x_train, x_test, y_train, y_test
