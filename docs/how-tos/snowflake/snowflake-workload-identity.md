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
- Your cluster has a public OIDC issuer, which Snowflake uses to verify the environment's identity. Datacoves shows when it is missing; contact us to enable it.
- A Snowflake admin who can create users and grant roles (`CREATE USER` with `WORKLOAD_IDENTITY`).
- The service connection is delivered to Airflow as an `Airflow Connection`.

## 1. Turn it on in each environment

Workload identity is optional and off by default: environments whose connections use a key pair don't need it. In _Admin > Environments_, edit the environment, open the _Secrets & Identity_ tab and, under **Snowflake Workload Identity**, turn on **Use Snowflake Workload Identity in this environment**. Then check:

- **Service user:** the Snowflake user this environment's Airflow signs in as. It defaults to `AIRFLOW_<ENVIRONMENT SLUG>`, so an environment `abc123` gets the user `AIRFLOW_ABC123`.
- **Role:** the role the user gets. It defaults to the role of the project's Snowflake connection template.

Both fields show the defaults already typed in, and they work for most environments, so usually there is nothing to change. Saved unchanged, the environment keeps following the defaults: if the template's role changes later, so does this one. The tab also shows the SQL that creates the user, with these values.

This setting has nothing to do with the environment's secrets backend: workload identity stores nothing, so it works with any backend. It can't be turned off while a service connection uses it: move those connections to a key pair first.

## 2. Create the users in Snowflake

For each environment that uses workload identity, have a Snowflake admin run the SQL shown in its _Secrets & Identity_ tab. It looks like this:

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
