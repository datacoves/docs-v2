---
title: Datacoves Airflow Operators and Generators
sidebar_label: Operators
description: "Reference for Datacoves Airflow operators: DatacovesBashOperator and DatacovesDbtOperator, their parameters, behavior, and usage examples in DAG files."
sidebar_position: 128
---
# Datacoves Operators & Generators

:::note
All operators use Datacoves Service connections with `Delivery Mode` set to `Environment Variables`. When utilizing dbt-coves to generate DAGs, it's crucial to grasp the functionality of the two frequently used operators and their behind-the-scenes operations, enhancing your Airflow experience.
:::

## Datacoves Bash Operator

```
from operators.datacoves.bash import DatacovesBashOperator 
```
This custom operator is an extension of Airflow's default Bash Operator. It:

- Copies the entire Datacoves repo to a temporary directory, to avoid read-only errors when running `bash_command`
- Activates the Datacoves Airflow virtualenv
- Runs the command in the repository root (or a passed `cwd`, relative path from repo root where to run command from)

Params:

- `bash_command`: command to run
- `cwd` (optional): relative path from repo root where to run command from
- `activate_venv` (optional): whether to activate the Datacoves Airflow virtualenv or not

```python
"""## Simple Datacoves DAG
This DAG executes a Python script using DatacovesBashOperator.
"""

from airflow.decorators import dag
from operators.datacoves.bash import DatacovesBashOperator
from pendulum import datetime

@dag(
    doc_md=__doc__,
    default_args={
        "start_date": datetime(2022, 10, 10),
        "owner": "Noel Gomez",
        "email": "gomezn@example.com",
        "email_on_failure": True,
        "retries": 3,
    },
    catchup=False,
    tags=["python_script"],
    description="Simple Datacoves DAG",
    schedule="0 0 1 */12 *",
)
def simple_datacoves_dag():
    run_python_script = DatacovesBashOperator(
        task_id="run_python_script",
        bash_command="python orchestrate/python_scripts/sample_script.py",
    )

simple_datacoves_dag()
```

## Datacoves dbt Operator

:::warning
If you have either `dbt_modules` or `dbt_packages` folders in your project repo Datacoves won't run `dbt deps`.
:::
``` 
from operators.datacoves.dbt import DatacovesDbtOperator
```

This custom operator is an extension of Datacoves Bash Operator and simplifies running dbt commands within Airflow.
The operator does the following:

- Copies the entire Datacoves repo to a temporary directory, to avoid read-only errors when running `bash_command`.
- It always activates the Datacoves Airflow virtualenv.
- If 'dbt_packages' isn't found, it'll run `dbt deps` before the desired command
- It runs dbt commands inside the dbt Project Root, not the Repository root.

Params:

- `bash_command`: command to run
- `project_dir` (optional): relative path from repo root to a specific dbt project.
- `run_dbt_deps` (optional): boolean to force dbt deps run.

```python
import datetime

from airflow.decorators import dag
from operators.datacoves.dbt import DatacovesDbtOperator


@dag(
    default_args={
        "start_date": datetime.datetime(2023, 1, 1, 0, 0),
        "owner": "Noel Gomez",
        "email": "gomezn@example.com",
        "email_on_failure": True,
    },
    description="Sample DAG for dbt build",
    schedule_interval="0 0 1 */12 *",
    tags=["version_2"],
    catchup=False,
)
def yaml_dbt_dag():
    run_dbt = DatacovesDbtOperator(
        task_id="run_dbt", bash_command="dbt run -s personal_loans"
    )

yaml_dbt_dag()
```

## Data Sync Operators
To synchronize the Airflow database, we can use an Airflow DAG with one of the Airflow operators below.

Datacoves has the following Airflow Data Sync Operators: `DatacovesDataSyncOperatorSnowflake` and `DatacovesDataSyncOperatorRedshift`.

Both of them receive the same arguments, so we won't differentiate examples. Select the appropriate provider for your Data Warehouse.

:::note
These operators require Datacoves 6.1 on both Airflow 2 and Airflow 3. Which tables are loaded, and how, depends on the Airflow version; see [Sync Airflow database](/docs/how-tos/airflow/sync-database#tables).
:::

These operators can receive:

- `additional_tables`: a list of tables to load on top of the default ones. The default tables are always loaded.
- `tables`: same as `additional_tables`; it doesn't replace the default tables.
- `destination_schema`: the destination schema where the Airflow tables will end up. By default it is named after the environment, `airflow_{datacoves environment slug}`, for example `airflow_qwe123`
- `connection_id`: the name of your Airflow [service connection](/docs/how-tos/datacoves/how_to_service_connections), if you selected `Airflow Connection` as the `Delivery Mode`.
- `service_connection_name`: the name of your [service connection](/docs/how-tos/datacoves/how_to_service_connections) whose environment variables are injected into Airflow, if you selected `Environment Variables` as the `Delivery Mode`. Defaults to `load_airflow`. Use either this or `connection_id`, not both.

```python
"""## Datacoves Airflow db Sync Sample DAG
This DAG is a sample using the DatacovesDataSyncOperatorSnowflake Airflow Operator
to sync the Airflow Database to a target db
"""

from pendulum import datetime

from airflow.decorators import dag
from operators.datacoves.data_sync import DatacovesDataSyncOperatorSnowflake

@dag(
    default_args={"start_date": datetime(2026, 1, 1)},
    description="sync_data_script",
    schedule="0 0 1 */12 *",
    tags=["version_3"],
    catchup=False,
)
def sync_airflow_db():
    # Use DatacovesDataSyncOperatorRedshift for Redshift.
    sync_data_script = DatacovesDataSyncOperatorSnowflake(
        service_connection_name="load_airflow",  # the default; can be omitted or changed to another service connection name.
    )

sync_airflow_db()
```
