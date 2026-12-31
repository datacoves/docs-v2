"""A DAG that can't be imported, for datacoves-cli-doctor-airflow.tape."""
from airflow.sdk import dag, task
from pendulum import datetime

from sales_helpers import load_sales


@dag(schedule="@daily", start_date=datetime(2026, 1, 1), catchup=False)
def daily_sales():
    @task
    def load():
        load_sales()

    load()


daily_sales()
