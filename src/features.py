"""Feature definitions and preprocessing used by the modeling notebook."""

from sklearn.compose import ColumnTransformer
from sklearn.impute import SimpleImputer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler


NUMERICAL_FEATURES: list[str] = [
    "age",
    "transaction_rows_365d",
    "purchase_days_365d",
    "total_spend_365d",
    "avg_row_price_365d",
    "unique_articles_365d",
    "recency_days",
    "channel_1_rows_365d",
    "channel_2_rows_365d",
    "channel_1_ratio_365d",
]

CATEGORICAL_FEATURES: list[str] = [
    "club_member_status",
    "fashion_news_frequency",
]

FEATURES: list[str] = NUMERICAL_FEATURES + CATEGORICAL_FEATURES


def build_preprocessor() -> ColumnTransformer:
    """Build the original median/standard-scale/one-hot preprocessing steps."""
    numerical_transformer = Pipeline(
        steps=[
            ("imputer", SimpleImputer(strategy="median")),
            ("scaler", StandardScaler()),
        ]
    )
    categorical_transformer = Pipeline(
        steps=[
            ("imputer", SimpleImputer(strategy="most_frequent")),
            ("encoder", OneHotEncoder(handle_unknown="ignore")),
        ]
    )
    return ColumnTransformer(
        transformers=[
            ("num", numerical_transformer, NUMERICAL_FEATURES),
            ("cat", categorical_transformer, CATEGORICAL_FEATURES),
        ]
    )
