---
title: Create and Configure Datacoves Projects
sidebar_label: Configure Projects
description: "How to set up a Datacoves project: configure git repository access via SSH or HTTPS, link CI/CD pipelines, and configure the secrets backend."
sidebar_position: 48
---

import Tabs from '@theme/Tabs';
import TabItem from '@theme/TabItem';

# How to Create/Edit a Project

Navigate to the Projects page:

![Projects Page](../assets/menu_projects.gif)

![Projects Create or Edit Page](../assets/projects_editnew_page.png)

A Project configuration consists of the following fields:

- **Name:** This is what will be displayed in the Datacoves landing page.
- **Git Repo:** This is the git repository associated with this project.
  - **Clone strategy:** Determines how Datacoves will communicate with your git repository (SSH, HTTPS, or Azure DevOps Secret/Certificate). Select your desired cloning strategy to see configuration instructions:

<Tabs>
<TabItem value="ssh" label="SSH" default>

When SSH is selected, an SSH public key will be automatically generated for you to configure in your git provider as a deployment key.

When the project uses your own secrets backend, the deploy key Datacoves generates can be kept there, or you can use a key you already have there: choose `Use an existing key from your secrets backend` under _Deploy key_. See [the project deploy key](/docs/how-tos/datacoves/how_to_credentials_from_secrets_backend#project-deploy-key).

![Repo SSH Key](../assets/projects_ssh_key.png)

</TabItem>

<TabItem value="https" label="HTTPS">

When HTTPS is selected, the following fields must be filled in: `Git HTTPS url`, `Username`, and `Password or personal access token`.

![Repo User Password Prompt](../assets/projects_https_data.png)

</TabItem>

<TabItem value="azure-secret" label="Azure DevOps Secret">

When Azure DevOps Secret is selected, a secret key is required for authentication. This assumes you have already created your EntraID application and added it as a user.

See this [how-to guide on configuring Azure DevOps](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops) for detailed configuration information.

- **Git SSH url:** [Cloning URL](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops) found in Azure DevOps Portal
- **Azure HTTPS Clone url:** [Cloning URL](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops) found in Azure DevOps Portal
- **Tenant ID:** [ID found in Azure Portal](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops)
- **Application ID:** [ID found in Azure Portal](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops)
- **Client Secret:** [Secret value](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops) found in Azure DevOps Portal
- **Release Branch:** This will be the branch you would like to clone. Typically `main`.

</TabItem>

<TabItem value="azure-cert" label="Azure DevOps Certificate">

When Azure DevOps Certificate is selected, a certificate is needed for secure communication.

See this [how-to guide on configuring Azure DevOps](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops) for detailed instructions.

- **Certificate PEM file:** Copy the PEM file to your desktop and [upload in Azure](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops)
- **Git SSH url:** [Cloning URL](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops) found in Azure DevOps Portal
- **Azure HTTPS Clone url:** [Cloning URL](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops) found in Azure DevOps Portal
- **Tenant ID:** [ID found in Azure Portal](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops)
- **Application ID:** [ID found in Azure Portal](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_devops)
- **Release Branch:** Defines the default branch in your repository. Typically `main` or `master`.

</TabItem>
</Tabs>

- **CI/CD Provider:** When provided, this will display a link to your CI/CD jobs on the Observe tab of a Datacoves environment. Once you choose your provider, you will be able to specify your `CI jobs home URL`.
- **Secrets & Identity:**
  - **Secrets Backend:** `Datacoves Secrets Manager` keeps secrets in Datacoves. You can choose your own backend instead (AWS Secrets Manager, Azure Key Vault, GCP Secret Manager or HashiCorp Vault): every environment of the project uses it, unless an environment overrides it. Airflow reads its variables and connections from it, and Datacoves keeps the credentials of your connections and the git SSH keys there. See [AWS Secrets Manager](/docs/how-tos/datacoves/how_to_projects/how_to_configure_aws_secrets_manager), [Azure Key Vault](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_key_vault) and [Keep credentials and git keys in your secrets backend](/docs/how-tos/datacoves/how_to_credentials_from_secrets_backend).
  - **Snowflake workload identity:** shown when the project has a Snowflake connection template. Names the Snowflake service user of each environment and its role, for Airflow to sign in without a password or key. See [Connect Airflow to Snowflake with workload identity](/docs/how-tos/snowflake/snowflake-workload-identity).

![Project Secrets Backend](../assets/edit_project_secrets_backend.jpg)
