---
title: Use Key-Pair Authentication in Airflow
sidebar_label: Key-Pair Authentication
description: "Configure Snowflake key-pair authentication for Airflow connections in Datacoves instead of password-based credentials for improved security."
sidebar_position: 10
---
# Using Key-Pair Authentication in Airflow

:::note
This documentation will presume you have knowledge of Datacoves' [Service Connections](/docs/how-tos/datacoves/how_to_service_connections) and how to configure them.
:::

Using RSA Keys is only supported through Airflow Connections, not Environment Variables. Make sure your Datacoves Service Connection is using this `delivery mode`.

![Datacoves Service Connection form with Delivery Mode dropdown open and Airflow Connection option selected](./assets/delivery_mode_airflow_connection.png)

Also, make sure to select `Authentication mechanism: RSA Key-pair` and [assign the generated key to your Snowflake user](https://docs.snowflake.com/en/user-guide/key-pair-auth#assign-the-public-key-to-a-snowflake-user).

![authentication_mechanism_copy](./assets/authentication_mechanism_copy.png)

When the environment uses your own secrets backend, the private key is kept there instead of in Datacoves, and you can rotate it there; see [Keep credentials and git keys in your secrets backend](/docs/how-tos/datacoves/how_to_credentials_from_secrets_backend). To sign in with no key at all, see [workload identity](/docs/how-tos/snowflake/snowflake-workload-identity).

Once you have properly configured your Service Connection, your Airflow instance will restart. This process may take up to 10 minutes.

To confirm the above worked correctly, you can access your Airflow `Admin -> Connections` menu, and make sure your Service Connection  is now an Airflow Connection.

![airflow_admin_connections](./assets/airflow_admin_connections.png)

## Usage

Thanks to our new [`dbt` Airflow Decorator](/docs/reference/airflow/datacoves-decorators), you can run dbt against your warehouse using the Airflow Connection you just created, by simply passing the Service Connection name to our decorator's `connection_id` parameter.



```python
@dag(
    [...]
)
def dbt_dag():

    @task.datacoves_dbt(
        connection_id="main_key_pair" # your service connection name
    )
    def run_dbt():
        return "dbt debug" # return any dbt command

    run_dbt()

dbt_dag()
```