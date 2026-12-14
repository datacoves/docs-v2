---
title: "Configure Data Warehouse Service Connections"
sidebar_label: "Configure Service Connections"
description: "Set up Datacoves service connections to securely deliver warehouse credentials to Airflow and VS Code as environment variables or Airflow connections."
sidebar_position: 49
---
# How to Create/Edit a Service Connection

Navigate to the Service Connection page

![Service Connection](./assets/menu_service_connection.gif)

To create a new Service Connection click the `New Connection` button.

Select the environment you wish to configure.

![Service Connection Create or Edit Page](./assets/serviceconnection_editnew_page.png)

A Service Connection consists of the following fields:

- **Name** Defines how the connection will be referred to by the automated service. It is typically called `main` and will be included in the name of the environment variables seen below. It will be set as the Airflow connection_id if that option is selected.
- **Environment** The Datacoves environment associated with this service connection.
- **Service** The Datacoves stack service where this connection should be made available e.g. Airflow
- **Delivery Mode** Datacoves currently supports 2 Delivery modes
  - **Airflow Connection** (preferred method) This method will create a connection entry in Airlfow using the credentials you configure which will allow you to make use of the custom [Airflow Decorators](/docs/reference/airflow/datacoves-decorators) by passing the `Name` of the connection you created as the `connection_id`.
  - **Environment Variables** The legacy method Datacoves used which would inject the connection credentials as environment variables into Airflow. The name of the service connection will be used to dynamically create [environment variables](/docs/reference/airflow/environment-service-connection-vars) which we inject into Airflow. 
    ![Delivery Mode](assets/service_connection_delivery.jpg). 
- **Connection Template** The connection template to base this service connection on(i.e. the defaults)
  Depending on the template selected, additional fields will be displayed with the default values entered in the connection template. These default values can be overridden by toggling the indicator next to the given value. Enter the appropriate user, schema, and password. This is commonly a service account created specifically for Airflow and may differ between the development and production environment.

![Service Connection Connection Details](./assets/serviceconnection_editnew_details.png)

When the environment uses your own secrets backend, the password, token, keyfile or Snowflake private key you enter is written there instead of Datacoves, or you can use a secret you already have there. See [Keep credentials and git keys in your secrets backend](/docs/how-tos/datacoves/how_to_credentials_from_secrets_backend#service-connections-airflow). For Snowflake, Airflow can also sign in with [workload identity](/docs/how-tos/snowflake/snowflake-workload-identity), with nothing stored.

## Getting Started Next Steps 
In the following step, you will update your repository by incorporating the necessary folders and files for Airflow. Specifically, you will add the `orchestrate/dags` directories along with `automate/dbt/profiles.yml`. 

[Update repository](/docs/getting-started/admin/configure-repository)
