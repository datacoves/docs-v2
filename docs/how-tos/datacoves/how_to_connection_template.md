---
title: Create and Edit Datacoves Connection Templates
sidebar_label: Configure Connection Templates
description: "How to create and manage connection templates in Datacoves to standardize data warehouse credentials across projects and environments."
sidebar_position: 42
---
# How to Create/Edit Connection Template

Navigate to the Connection Template page

![Connection Template](./assets/menu_connection_template.gif)

To create a new connection template click the `Create Connection Template` in the navigation menu.

![Connections Create or Edit Page](./assets/connections_editnew_page.png)

## Each Connection Template consist of the following fields:

- **Name** This is the name users will see when selecting the base connection template when entering credentials for themselves or service accounts.
- **Project** This defines the Datacoves project that should be associated with this connection template.
- **Type** Defines the data warehouse provider so that users are presented the appropriate fields when entering their credentials.
- **Used by** Who the template is for: `Users and service connections`, `Users only` or `Service connections only (e.g. Airflow)`. To simplify the end-user experience, it is best to show users only the templates they should use when entering their database credentials, and to offer service connections only the templates meant for them. A template can't stop being available to service connections while any use it: the form lists them. For Snowflake, `Sign in with Snowflake` is shown only when the template is for users; service connections sign in with workload identity or a key pair. When the template is for users, a new field will appear:

- **User field configuration** Defines how the DB connection `Username` field will be treated. It can be `provided` by the end-user or inferred using two strategies: from their email, or based on custom templates. The difference in these approaches will be noticed when the final user creates their respective connections in `Settings -> Database connections`

  - **Email**: Use the users email as used to authenticate with Datacoves. In this case the format of the email must match in both Snowflake and Datacoves. For example, if the login in Snowflake is `Noel@example.com` but in Datacoves you authenticate with `noel@example.com` the emails will not match and authentication to Snowflake will fail. 
  ![Email](assets/connectiontemplates_email.jpg)
  - **Email (Uppercase)**: Use the email used to log into Datacoves, but transforms it to uppercase. 
  ![Email Uppercase](assets/connectiontemplates_email_uppercase.jpg)
  - **Provided by user** With this strategy, the user will have free to enter the desired username when creating a connection. You cannot select `provided by user` if snowflake public key is automatically added to Snowflake by datacoves using: `_alter user \<some_user\> set rsa_public_kay = '\<some_key\>';`
  ![Provided by user](./assets/connectiontemplates_provided_by_user.png)
  - **Username from email** Defines the username field as read-only, pre-populating it with the user's email username (what comes before @domain.com)
  ![Inferred from email](./assets/connectiontemplates_inferred_from_email.png)
  - **Custom template** With this last approach, you can choose a template from which the username will be generated. If selected a new field will appear to select one of those.   By default we support `Connection username for admins` template. With this template, the username will see `admin_{{username}}` when creating a DB connection. Contact us to create a custom template for your account if you have different requirements.
  ![Inferred from template](./assets/connectiontemplates_inferred_from_template.png)
  ![Username from template](./assets/connectiontemplates_username_from_template.png)

>[!NOTE] The templates above are to simplify the user experience and minimize errors, however the user field is simply the the username for your data warehouse.

- **Default values** Based on the Provider Type selected, available default parameters will be displayed. ie) Snowflake, Redshift etc.

## For Snowflake, the available fields are: 

- `Account`: To locate this, visit your Snowflake account > Click on the menu in the bottom left corner > Select the account > select the `Copy account identifier`. 
  
>[!ATTENTION]You must replace the `.`  with a `-` eg) `my.account` > `my-account` or you will get an error.

![Snowflake Account Locator](./assets/snowflake_account_locator.png)

- `Warehouse` - The default connection template warehouse
- `Database` - The default connection template database 
- `Role`- The default connection template role
  ![Snowflake Connection Type](./assets/connections_editnew_snowflake.png)


## Sign in with Snowflake

Shown for Snowflake templates used by users. Users who choose `Snowflake sign-in` in a database connection sign in with their own Snowflake user, and Datacoves keeps a refresh token to connect on their behalf, with no password. Airflow doesn't use it: service connections sign in with [workload identity](/docs/how-tos/snowflake/snowflake-workload-identity) or a key pair.

There are two ways to sign in:

- **Your own security integration (recommended).** Your Snowflake admin creates a security integration with the SQL shown in the form and enters its client id and client secret in the template. Users sign in on Snowflake's page in their own browser, so your single sign-on and MFA work as usual, and your Snowflake admin decides how long a sign-in lasts and can revoke it.
- **Snowflake's built-in sign-in.** Nothing to set up in Snowflake: it uses the `SNOWFLAKE$LOCAL_APPLICATION` integration every account has. Users sign in to Snowflake in a window Datacoves opens for them, so sign-in methods tied to their own browser or device may not work there. Use it to get started quickly.

## For Redshift, the available fields are: 

- `Host`
- `Database`
  ![Redshift Connection Type](./assets/connections_editnew_redshift.png)
