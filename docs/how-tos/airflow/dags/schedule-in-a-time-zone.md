---
title: Schedule Airflow DAGs in a Local Time Zone
sidebar_label: Schedule in a Time Zone
description: "Run Airflow DAGs in Datacoves on a local time zone schedule, such as 6 AM New York time, that follows daylight saving time instead of UTC."
sidebar_position: 35
---

import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

# Schedule DAGs in a Local Time Zone

Airflow in Datacoves uses UTC as its default time zone (`default_timezone = utc`). A DAG whose `start_date` has no time zone runs its cron schedule in UTC, so `0 6 * * *` runs at 06:00 UTC every day. In a place that observes daylight saving time, that run moves by an hour in local time twice a year.

To run a DAG at a fixed local time, such as 6 AM in New York all year, give its `start_date` a time zone. Airflow then reads the cron schedule in that time zone and adjusts for daylight saving time.

## Example DAG

This DAG runs every day at 06:00 New York time. Use any [IANA time zone name](https://en.wikipedia.org/wiki/List_of_tz_database_time_zones), such as `America/Los_Angeles`, `Europe/Madrid` or `Asia/Tokyo`.

<Tabs groupId="airflow-version">
<TabItem value="airflow2" label="Airflow 2" default>

```python
"""
## Daily run at 6 AM New York time
The time zone in start_date sets the time zone for the cron schedule.
"""

import pendulum
from airflow.decorators import dag, task

LOCAL_TZ = "America/New_York"


@dag(
    doc_md=__doc__,
    start_date=pendulum.datetime(2025, 1, 1, tz=LOCAL_TZ),
    schedule="0 6 * * *",  # 06:00 in LOCAL_TZ, including during daylight saving time
    catchup=False,
    description="Run dbt every day at 6 AM New York time",
    tags=["transform"],
)
def daily_local_time_zone():

    @task.datacoves_dbt(connection_id="main")
    def run_dbt():
        return "dbt debug"

    run_dbt()


daily_local_time_zone()
```

</TabItem>
<TabItem value="airflow3" label="Airflow 3">

```python
"""
## Daily run at 6 AM New York time
The time zone in start_date sets the time zone for the cron schedule.
"""

import pendulum
from airflow.sdk import dag, task

LOCAL_TZ = "America/New_York"


@dag(
    doc_md=__doc__,
    start_date=pendulum.datetime(2025, 1, 1, tz=LOCAL_TZ),
    schedule="0 6 * * *",  # 06:00 in LOCAL_TZ, including during daylight saving time
    catchup=False,
    description="Run dbt every day at 6 AM New York time",
    tags=["transform"],
)
def daily_local_time_zone():

    @task.datacoves_dbt(connection_id="main")
    def run_dbt():
        return "dbt debug"

    run_dbt()


daily_local_time_zone()
```

</TabItem>
</Tabs>

Around the start of daylight saving time in March, the runs happen at:

| Local time (New York) | UTC |
|---|---|
| March 7, 06:00 EST | 11:00 |
| March 8, 06:00 EDT | 10:00 |
| March 9, 06:00 EDT | 10:00 |

## Things to know

- **Set the time zone on `start_date`.** If you set `start_date` in `default_args` instead of on the DAG, give it the time zone there. A `start_date` without a time zone, such as `pendulum.datetime(2025, 1, 1)` or `datetime(2025, 1, 1)`, uses UTC.
- **Airflow stores dates in UTC.** The Airflow UI shows times in UTC by default. Template values and context such as `{{ ds }}`, `logical_date` and `data_interval_start` are in UTC too. To get local time in a task, convert it, for example `logical_date.in_timezone("America/New_York")`.
- **Avoid schedules in the hour that daylight saving time skips or repeats** (2 AM to 3 AM in the US). On the day daylight saving time starts, that hour doesn't exist, so a DAG scheduled for `30 2 * * *` in New York runs at 03:30 instead. On the day it ends, that hour happens twice.
- **UTC is the safest choice when the local time doesn't matter.** Use a local time zone only when a run has to line up with local business hours, such as a report that must be ready by 8 AM.
