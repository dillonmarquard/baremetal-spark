# Example DAG
import json
from pathlib import Path
import pendulum
from airflow.sdk import dag, task


@dag(
    dag_id="simple_etl_pipeline",
    description="Daily Extract -> Transform -> Load example",
    schedule="@daily",
    start_date=pendulum.datetime(2026, 1, 1, tz="UTC"),
    catchup=False,
    default_args={"retries": 2},
    tags=["etl", "example"],
)
def simple_etl_pipeline():
    @task
    def extract() -> list[dict]:
        """Fetch raw records (swap this for an API call, S3 read, or SQL query)."""
        return [
            {"id": 1, "name": "  alice ", "amount": 42.5},
            {"id": 2, "name": "bob", "amount": -5.0},
            {"id": 3, "name": "CHARLIE", "amount": 19.75},
        ]

    @task
    def transform(raw_rows: list[dict]) -> list[dict]:
        """Clean names and drop invalid negative amounts."""
        cleaned = []
        for row in raw_rows:
            if row["amount"] <= 0:
                continue
            cleaned.append(
                {
                    "id": row["id"],
                    "name": row["name"].strip().title(),
                    "amount_usd": round(float(row["amount"]), 2),
                }
            )
        return cleaned

    @task
    def load(clean_rows: list[dict]) -> str:
        """Write transformed records to a target path (or upsert into Postgres)."""
        output_path = Path("/tmp/clean_orders.json")
        output_path.write_text(json.dumps(clean_rows, indent=2), encoding="utf-8")
        return f"Loaded {len(clean_rows)} rows to {output_path}"

    raw = extract()
    cleaned = transform(raw)
    load(cleaned)


simple_etl_pipeline()
