"""Metric functions that return values instead of printing in library code."""

import math

import numpy as np
from numpy.typing import ArrayLike
from sklearn.metrics import (
    accuracy_score,
    average_precision_score,
    f1_score,
    mean_absolute_error,
    mean_squared_error,
    precision_recall_curve,
    precision_score,
    r2_score,
    recall_score,
    roc_auc_score,
)


def evaluate_classifier(
    y_true: ArrayLike,
    probabilities: ArrayLike,
    threshold: float = 0.5,
) -> dict[str, float]:
    """Return threshold and ranking metrics, including positive-class F1."""
    labels = np.asarray(y_true, dtype=int)
    scores = np.asarray(probabilities, dtype=float)
    predictions = (scores >= threshold).astype(int)
    base_rate = float(labels.mean()) if labels.size else float("nan")
    top_count = max(1, math.ceil(labels.size * 0.10)) if labels.size else 0
    top_indices = np.argsort(scores)[::-1][:top_count]
    top_rate = float(labels[top_indices].mean()) if top_count else float("nan")
    top_decile_lift = top_rate / base_rate if base_rate > 0 else float("nan")

    return {
        "threshold": float(threshold),
        "accuracy": float(accuracy_score(labels, predictions)),
        "precision": float(precision_score(labels, predictions, zero_division=0)),
        "recall": float(recall_score(labels, predictions, zero_division=0)),
        "f1_pos": float(f1_score(labels, predictions, zero_division=0)),
        "f1_macro": float(f1_score(labels, predictions, average="macro", zero_division=0)),
        "f1_weighted": float(
            f1_score(labels, predictions, average="weighted", zero_division=0)
        ),
        "roc_auc": (
            float(roc_auc_score(labels, scores))
            if np.unique(labels).size == 2
            else float("nan")
        ),
        "pr_auc": float(average_precision_score(labels, scores)),
        "top_decile_lift": float(top_decile_lift),
    }


def select_positive_f1_threshold(y_true: ArrayLike, probabilities: ArrayLike) -> float:
    """Choose the validation threshold that maximizes positive-class F1."""
    labels = np.asarray(y_true, dtype=int)
    scores = np.asarray(probabilities, dtype=float)
    if np.unique(labels).size != 2:
        raise ValueError("Threshold selection needs both positive and negative labels.")
    precision, recall, thresholds = precision_recall_curve(labels, scores)
    positive_f1 = 2 * precision[:-1] * recall[:-1] / np.maximum(
        precision[:-1] + recall[:-1], np.finfo(float).eps
    )
    best_index = int(np.nanargmax(positive_f1))
    return float(thresholds[best_index])


def evaluate_regressor(y_true: ArrayLike, predictions: ArrayLike) -> dict[str, float]:
    """Return overall, positive-row, and log1p regression metrics."""
    actual = np.asarray(y_true, dtype=float)
    predicted = np.asarray(predictions, dtype=float)
    actual_log = np.log1p(np.clip(actual, a_min=0, a_max=None))
    predicted_log = np.log1p(np.clip(predicted, a_min=0, a_max=None))
    positive_rows = actual > 0

    metrics = {
        "mae": float(mean_absolute_error(actual, predicted)),
        "rmse": float(np.sqrt(mean_squared_error(actual, predicted))),
        "r2": float(r2_score(actual, predicted)),
        "mae_log1p": float(mean_absolute_error(actual_log, predicted_log)),
        "rmse_log1p": float(np.sqrt(mean_squared_error(actual_log, predicted_log))),
    }
    if positive_rows.any():
        metrics["mae_positive"] = float(
            mean_absolute_error(actual[positive_rows], predicted[positive_rows])
        )
    else:
        metrics["mae_positive"] = float("nan")
    return metrics
