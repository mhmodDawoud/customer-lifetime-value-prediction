"""Historical predictors and their preprocessing pipeline."""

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
    """Create the original median-impute, scale, and one-hot pipeline."""
    numerical = Pipeline(
        steps=[
            ("imputer", SimpleImputer(strategy="median")),
            ("scaler", StandardScaler()),
        ]
    )
    categorical = Pipeline(
        steps=[
            ("imputer", SimpleImputer(strategy="most_frequent")),
            ("encoder", OneHotEncoder(handle_unknown="ignore")),
        ]
    )
    return ColumnTransformer(
        transformers=[
            ("num", numerical, NUMERICAL_FEATURES),
            ("cat", categorical, CATEGORICAL_FEATURES),
        ]
    )
