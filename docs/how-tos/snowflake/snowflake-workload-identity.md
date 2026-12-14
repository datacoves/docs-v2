---
title: "Connect Airflow to Snowflake With Workload Identity"
sidebar_label: "Workload Identity for Airflow"
description: "Let Airflow sign in to Snowflake with its environment's Kubernetes identity, with no password or key stored anywhere: one Snowflake service user per environment, created with SQL Datacoves generates."
sidebar_position: 81
---
# How to connect Airflow to Snowflake with workload identity

With workload identity, Airflow signs in to Snowflake with the identity Kubernetes gives its environment, so nothing is stored: neither a password nor a key, in Datacoves or in your secrets backend. It is the method we recommend for Airflow. A [key pair](/docs/how-tos/airflow/use-key-pair-authentication) also works.

Snowflake recognizes each environment by its identity (an OIDC issuer and subject), so every environment has its own Snowflake service user. A Snowflake admin creates each user once with SQL that Datacoves generates for you.

## Requirements

- The project has a Snowflake connection template.
- A Snowflake admin who can create users and grant roles (`CREATE USER` with `WORKLOAD_IDENTITY`).
- The service connection is delivered to Airflow as an `Airflow Connection`.

## 1. Name the users and the role in the project

In _Admin > Projects_, edit the project and open _Secrets & Identity_. Under **Snowflake workload identity**:

- **Service user per environment:** the name of each environment's user, where `{environment}` stands for the environment's slug. It defaults to `AIRFLOW_{environment}`, so an environment `abc123` gets the user `AIRFLOW_ABC123`.
- **Role:** the role the users get. Leave it empty to use the role of the project's Snowflake connection template.

Below, Datacoves shows the SQL for every environment of the project.

An environment can name its own user or role: in _Admin > Environments_, edit it and open the _Secrets & Identity_ tab. Empty fields there use the project's settings. The tab also shows that environment's SQL.

## 2. Create the users in Snowflake

Have a Snowflake admin run the SQL Datacoves shows for each environment. It looks like this:

```sql
CREATE USER AIRFLOW_ABC123
  WORKLOAD_IDENTITY = (
    TYPE = OIDC
    ISSUER = '<your cluster issuer>'
    SUBJECT = 'system:serviceaccount:dcw-abc123:abc123-airflow-worker'
  )
  TYPE = SERVICE
  DEFAULT_ROLE = TRANSFORMER;

GRANT ROLE TRANSFORMER TO USER AIRFLOW_ABC123;
```

Copy it from Datacoves rather than writing it by hand: the issuer and the subject depend on your cluster and environment. The users can be created before Airflow is turned on in the environment; service connections sign in with them once Airflow runs.

## 3. Use it in a service connection

In _Admin > Service Connections_, create or edit a Snowflake connection for Airflow:

1. Set the delivery mode to `Airflow Connection`.
2. Choose `Workload identity` as the authentication mechanism.

The service user is the environment's, as named in _Secrets & Identity_, and it can't be changed in the connection. The form shows the same SQL, in case the user doesn't exist yet. Save the connection, and Airflow tasks that use it sign in as that user.

## Notes

- Only Team Airflow uses the identity. VS Code and My Airflow run with each developer's own identity, so they sign in to Snowflake with the developer's credentials.
- Renaming the user or changing the role in _Secrets & Identity_ needs the matching change in Snowflake: create the new user with the SQL shown, or `ALTER USER` the existing one.
- Changing a user's role in Snowflake doesn't need any change in Datacoves.
