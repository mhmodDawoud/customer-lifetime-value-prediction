"""Metric reporting helpers kept consistent with the original notebook."""

import numpy as np
from numpy.typing import ArrayLike, NDArray
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix,
    f1_score,
    mean_absolute_error,
    mean_squared_error,
    precision_score,
    r2_score,
    recall_score,
    roc_auc_score,
)


def evaluate_classifier(
    y_true: ArrayLike,
    probabilities: ArrayLike,
    threshold: float = 0.5,
    title: str = "Classifier",
) -> NDArray[np.int_]:
    """Print the original classification metrics and return threshold labels."""
    probability_array = np.asarray(probabilities)
    predictions = (probability_array >= threshold).astype(int)

    print(f"\n{title}")
    print("Threshold:", threshold)
    print("Accuracy:", accuracy_score(y_true, predictions))
    print("Precision:", precision_score(y_true, predictions, zero_division=0))
    print("Recall:", recall_score(y_true, predictions, zero_division=0))
    print("Positive-class F1:", f1_score(y_true, predictions, zero_division=0))
    print("Macro F1:", f1_score(y_true, predictions, average="macro", zero_division=0))
    print("Weighted F1:", f1_score(y_true, predictions, average="weighted", zero_division=0))
    print("ROC AUC:", roc_auc_score(y_true, probability_array))
    print("\nClassification report:")
    print(classification_report(y_true, predictions, zero_division=0))
    print("Confusion matrix:")
    print(confusion_matrix(y_true, predictions))

    return predictions


def evaluate_regressor(
    y_true: ArrayLike,
    predictions: ArrayLike,
    title: str = "Regressor",
) -> dict[str, float]:
    """Print and return MAE, RMSE, and R-squared as in the original notebook."""
    mae = mean_absolute_error(y_true, predictions)
    rmse = np.sqrt(mean_squared_error(y_true, predictions))
    r2 = r2_score(y_true, predictions)

    print(f"\n{title}")
    print("MAE:", mae)
    print("RMSE:", rmse)
    print("R2:", r2)

    return {"MAE": mae, "RMSE": rmse, "R2": r2}
