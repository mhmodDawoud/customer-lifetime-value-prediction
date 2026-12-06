"""Download the H&M competition CSVs needed by the SQL workflow."""

import logging
import sys
import zipfile
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"
COMPETITION = "h-and-m-personalized-fashion-recommendations"
FILES = ("articles.csv", "customers.csv", "transactions_train.csv")

logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
LOGGER = logging.getLogger(__name__)


def _extract_zip_safely(zip_path: Path, destination: Path) -> None:
    """Extract a downloaded archive after checking member paths."""
    destination_root = destination.resolve()
    with zipfile.ZipFile(zip_path) as archive:
        for member in archive.infolist():
            member_path = (destination / member.filename).resolve()
            if member_path != destination_root and destination_root not in member_path.parents:
                raise ValueError(f"Unsafe path in downloaded archive: {member.filename}")
        archive.extractall(destination)


def download_data(force: bool = False) -> None:
    """Download the three source CSVs, skipping files already on disk.

    Kaggle credentials must be configured outside this repository. The user
    must also accept the H&M competition rules on Kaggle before downloading.
    """
    try:
        from kaggle.api.kaggle_api_extended import KaggleApi
    except ImportError as error:
        raise RuntimeError(
            "Kaggle API is not installed. Run: python -m pip install -r requirements.txt"
        ) from error

    RAW_DATA_DIR.mkdir(parents=True, exist_ok=True)
    api = KaggleApi()
    try:
        api.authenticate()
    except Exception as error:  # Kaggle API raises different auth errors by version.
        raise RuntimeError(
            "Kaggle authentication failed. Configure KAGGLE_USERNAME/KAGGLE_KEY or "
            "the standard Kaggle credentials file, and accept the competition rules."
        ) from error

    for file_name in FILES:
        csv_path = RAW_DATA_DIR / file_name
        zip_paths = (
            RAW_DATA_DIR / f"{file_name}.zip",
            RAW_DATA_DIR / f"{Path(file_name).stem}.zip",
        )
        if csv_path.exists() and not force:
            LOGGER.info("Skipping existing file: %s", csv_path.name)
            continue

        try:
            api.competition_download_file(
                COMPETITION,
                file_name,
                path=str(RAW_DATA_DIR),
                force=force,
                quiet=False,
            )
        except Exception as error:
            error_text = str(error).lower()
            if "403" in error_text or "forbidden" in error_text:
                raise RuntimeError(
                    f"Kaggle denied access to {file_name}. Accept the competition rules first."
                ) from error
            raise RuntimeError(f"Could not download {file_name}: {error}") from error

        zip_path = next((candidate for candidate in zip_paths if candidate.exists()), None)
        if zip_path is not None:
            LOGGER.info("Extracting %s", zip_path.name)
            _extract_zip_safely(zip_path, RAW_DATA_DIR)
        if not csv_path.exists():
            raise RuntimeError(
                f"Kaggle download finished but {file_name} was not found in {RAW_DATA_DIR}."
            )
        LOGGER.info("Downloaded %s", csv_path.name)


if __name__ == "__main__":
    try:
        download_data(force="--force" in sys.argv[1:])
    except RuntimeError as error:
        LOGGER.error("%s", error)
        raise SystemExit(1) from error
