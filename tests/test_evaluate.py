import numpy as np

from src.evaluate import (
    evaluate_classifier,
    evaluate_regressor,
    select_positive_f1_threshold,
)


def test_classifier_metrics_return_expected_keys():
    metrics = evaluate_classifier([0, 0, 1, 1], [0.1, 0.2, 0.7, 0.9])

    assert {
        "precision",
        "recall",
        "f1_pos",
        "roc_auc",
        "pr_auc",
        "top_decile_lift",
    }.issubset(metrics)
    assert metrics["f1_pos"] == 1.0


def test_threshold_selection_uses_positive_class_f1():
    threshold = select_positive_f1_threshold([0, 0, 1, 1], [0.1, 0.3, 0.7, 0.8])
    assert 0.3 < threshold <= 0.8


def test_regression_metrics_include_baseline_friendly_scales():
    metrics = evaluate_regressor([0.0, 0.2, 0.4], [0.0, 0.1, 0.3])
    assert {"mae", "rmse", "r2", "mae_log1p", "mae_positive"}.issubset(metrics)
    assert np.isfinite(metrics["mae"])

