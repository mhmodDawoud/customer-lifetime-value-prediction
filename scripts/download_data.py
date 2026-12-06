"""Download the three H&M CSV files used by this project from Kaggle."""

from pathlib import Path

from kaggle.api.kaggle_api_extended import KaggleApi


PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"
COMPETITION = "h-and-m-personalized-fashion-recommendations"
FILES = ("articles.csv", "customers.csv", "transactions_train.csv")


def download_data() -> None:
    """Download only the source CSVs used by the SQL workflow.

    Kaggle credentials must be configured outside the repository, and the
    competition rules must be accepted on Kaggle before the API download.
    """
    RAW_DATA_DIR.mkdir(parents=True, exist_ok=True)
    api = KaggleApi()
    api.authenticate()

    for file_name in FILES:
        api.competition_download_file(
            COMPETITION,
            file_name,
            path=str(RAW_DATA_DIR),
        )
        print(f"Downloaded {file_name} to {RAW_DATA_DIR}")


if __name__ == "__main__":
    download_data()
