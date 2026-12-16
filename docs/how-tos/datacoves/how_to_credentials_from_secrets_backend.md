---
title: "Keep Credentials and Git Keys in Your Secrets Backend"
sidebar_label: "Credentials in Your Secrets Backend"
description: "Keep warehouse passwords, tokens, keyfiles, Snowflake key pairs and git SSH keys in your own secrets backend: Datacoves writes them there for you, or reads a secret you already have, and you can rotate them in place."
sidebar_position: 50
---
# How to keep credentials and git keys in your secrets backend

When a project uses your own secrets backend (AWS Secrets Manager, Azure Key Vault, GCP Secret Manager or HashiCorp Vault), the credentials of its connections and the git SSH keys don't have to be stored in Datacoves. There are two ways:

- **Datacoves writes them to your backend.** Passwords, tokens and keyfiles typed in a connection, and the keys Datacoves generates or that you paste, are written to your backend under a `datacoves/` prefix. Datacoves keeps only where it wrote them (and the public key, for key pairs). Nobody needs access to your backend: users and admins keep using the Datacoves forms.
- **You reference a secret you already have.** For service connections and the project deploy key, you can point Datacoves to an existing secret in your backend instead. Datacoves stores the reference, never the value.

Either way, Datacoves reads the secret when Airflow or VS Code use it, and you can rotate a credential by updating the secret in your backend.

What can be kept in your backend:

| Credential | Database connections (users) | Service connections (Airflow) |
| --- | --- | --- |
| Snowflake key pair | Written by Datacoves | Written by Datacoves, or referenced |
| Redshift password | Written by Datacoves | Written by Datacoves, or referenced |
| Databricks token | Written by Datacoves | Written by Datacoves, or referenced |
| BigQuery keyfile (JSON) | Written by Datacoves | Written by Datacoves, or referenced |
| Git SSH keys | Your own key: written by Datacoves | Project deploy key: written by Datacoves, or referenced |

Snowflake passwords are not kept in your backend: Snowflake is retiring password-only sign-in, so new Snowflake connections use a key pair, Sign in with Snowflake (users) or [workload identity](/docs/how-tos/snowflake/snowflake-workload-identity) (Airflow). Connections saved earlier with a password keep it, with a warning in the form.

## Requirements

- **Datacoves has enabled it for your account.** It is turned on by the Datacoves team, not from the admin screens: contact us to confirm it is available for you, or to have it enabled. Until then, credentials and keys are kept in Datacoves.
- **The environment has a secrets backend.** Set it in the project's _Secrets & Identity_ section, so every environment of the project uses it, or in an environment's _Secrets & Identity_ tab to override it there. See, for example, [AWS Secrets Manager](/docs/how-tos/datacoves/how_to_projects/how_to_configure_aws_secrets_manager) or [Azure Key Vault](/docs/how-tos/datacoves/how_to_projects/how_to_configure_azure_key_vault). Airflow does not have to be enabled.
- **That backend's identity can read and write under `datacoves/`.** Datacoves uses the same credentials or identity configured in the secrets backend. Besides reading the secrets you reference and the Airflow variables and connections, it needs to create, update and delete secrets under the `datacoves/` prefix. See [Permissions](#permissions).

### Supported backends and authentication

| Backend | Supported authentication |
| --- | --- |
| AWS Secrets Manager | IRSA (recommended), static access keys |
| Azure Key Vault | Workload identity or managed identity (recommended), service principal |
| GCP Secret Manager | Workload Identity (recommended), service account keyfile |
| HashiCorp Vault | Kubernetes (recommended), token, AppRole |

EKS Pod Identity is not supported: an environment whose secrets backend uses it can still use it for Airflow, but Datacoves can not read or write credentials with it.

We recommend the keyless options (IRSA, Azure and GCP workload identity, Vault Kubernetes auth): nothing that could be copied is stored, neither in Datacoves nor in the environment. With static credentials, Datacoves keeps them out of the pods' environment variables (Airflow reads them from a file), but code that runs in Airflow, DAGs included, can still read that file.

For HashiCorp Vault with Kubernetes authentication, bind the Vault role to the Airflow worker service account of the environment: `<environment slug>-airflow-worker`, or `datacoves-airflow` when the environment uses a workload identity.

### Permissions

Scope the identity to the prefixes it needs rather than to the whole backend: read on the prefixes of your Airflow variables and connections and of the secrets you reference, and read and write on `datacoves/`.

- **AWS Secrets Manager:** `secretsmanager:GetSecretValue` and `secretsmanager:DescribeSecret` on the secrets it reads, plus `secretsmanager:CreateSecret`, `secretsmanager:PutSecretValue`, `secretsmanager:TagResource` and `secretsmanager:DeleteSecret` on `arn:aws:secretsmanager:<region>:<account>:secret:datacoves/*`.
- **HashiCorp Vault (KV v2):** `read` on the paths it reads, plus `create`, `read`, `update` and `delete` on `<mount>/data/datacoves/*` and `<mount>/metadata/datacoves/*`.
- **Azure Key Vault:** Key Vault has no per-prefix permissions, so the identity needs `Key Vault Secrets Officer` on the vault. To limit what it can reach, give each environment its own vault.
- **GCP Secret Manager:** read access to the secrets it reads, plus permission to create secrets, add versions and delete secrets whose names start with `datacoves-` (for example `roles/secretmanager.admin` with an IAM condition on the secret name).

Datacoves only deletes secrets it wrote, under `datacoves/`, and the backend marks them as written by External Secrets.

## Where Datacoves writes

| What | Path |
| --- | --- |
| A user's git SSH key | `datacoves/users/<user>/git-ssh-key` |
| A user's database key pair | `datacoves/users/<user>/db-keys/<id>` |
| The password, token or keyfile of a user's database connection | `datacoves/users/<user>/connections/<id>` |
| The password, token or keyfile of a service connection | `datacoves/environments/<environment>/connections/<id>` |
| The key pair of a service connection | `datacoves/environments/<environment>/keys/<id>` |
| The project deploy key | `datacoves/projects/<project>/deploy-key` |

Keys are stored in the `private_key` property, and passwords, tokens and keyfiles in `value`. Azure Key Vault and GCP Secret Manager allow neither slashes nor properties in a secret, so there the path is written with dashes (`datacoves-users-<user>-git-ssh-key`) and the secret holds the value itself.

When you delete the key or the connection in Datacoves, its secret is deleted from your backend too.

## Database connections and keys (users)

Users don't choose anything: when the environment of a database connection uses your secrets backend, the password, token or keyfile they type is written to that environment's backend instead of Datacoves. Editing the connection with the field empty keeps the value; typing a new one replaces it.

The keys in your user _Settings_ work the same way, when the project has your secrets backend:

- **Database Authorization Keys:** both `Auto-generate RSA key pairs` and `Provide private key` write the private key to your backend. Use the key in a Snowflake database connection as usual; Datacoves keeps the public key, so you can register it on your Snowflake user.
- **Git Access (SSH):** the auto-generated keys and a private key you provide are written to your backend. Add the public key to your git provider as usual, and test it. Each user has one git key: to replace it, delete it and generate a new one. VS Code stops while you have no tested key and starts again on its own, with the new key, once you test it; you don't need `Reset my environment`.

An environment that overrides the project's backend with its own does not get the git SSH keys generated in the project's backend; its _Secrets & Identity_ tab warns about it, and the Git Access tab lists the environments that miss your key.

Credentials that users referenced from their backend in earlier releases keep working, and they are listed in the _Secrets_ tab of their settings. New references can no longer be created there.

## Service connections (Airflow)

In the [service connection](/docs/how-tos/datacoves/how_to_service_connections) form, when the environment uses your secrets backend:

- **Typed passwords, tokens and keyfiles** (Redshift, Databricks, BigQuery) are written to the environment's backend when they are delivered as `Environment Variables`. Delivered as an `Airflow Connection`, they are kept in Datacoves; the form says so under the field.
- **Snowflake** uses a key pair or [workload identity](/docs/how-tos/snowflake/snowflake-workload-identity). The `Key-pair type` of the form has three options:
  - `Auto-generated RSA key pairs` and `Provided private key`: Datacoves writes the private key to the environment's backend, under `datacoves/environments/<environment>/keys/`.
  - `Use an existing key from your secrets backend`: the key is already in your backend, and Datacoves writes nothing. Fill in the `Secret reference` (required) and, for key/value secrets such as Vault KV, the `Property` that holds the PEM key; leave it empty when the whole secret is the PEM.

  Either way, the connection's private key file points to the key in your backend, so [`@task.datacoves_dbt`](/docs/reference/airflow/datacoves-decorators) works as usual.
- **To use a secret you already have**, click `Use an existing secret from your backend instead` under the field and fill in:
  - **Secret reference:** the name or path of the secret, exactly as your backend calls it. The naming rules of the Airflow secrets backend (the `datacoves-` prefix, `airflow-connections-` and so on) do not apply. For HashiCorp Vault, the path is relative to the mount point, for example `snowflake/svc_loader` for `secret/snowflake/svc_loader`.
  - **Property:** the field that holds the value, when the secret stores several values (a Vault KV secret, or a JSON secret in AWS Secrets Manager). Leave it empty when the whole secret is the value.

  Switching to your own secret deletes the one Datacoves wrote for this connection.

Store a referenced secret in the same format Datacoves writes: the unencrypted PEM private key (`-----BEGIN PRIVATE KEY-----` ...) for Snowflake, the value itself for a password or token, and the whole keyfile JSON for BigQuery. For BigQuery, also enter the `BigQuery project ID`.

With environment variables, the password and the token keep the names Datacoves already uses (`DATACOVES__<NAME>__PASSWORD`, `DATACOVES__<NAME>__TOKEN`), so the profile in your repository does not change. The BigQuery keyfile is a file, and the profile points to it:

```yaml
method: service-account
keyfile: "{{ env_var('DATACOVES__MAIN__KEYFILE_PATH') }}"
project: "{{ env_var('DATACOVES__MAIN__PROJECT') }}"
```

Replace `MAIN` with the name of your service connection.

## Project deploy key

The project deploy key is what Airflow and dbt Docs use to clone your repository. In _Admin > Projects_, with the clone strategy set to `SSH`:

- **`Generated by Datacoves`:** when every environment of the project uses an external secrets backend, the private key is written to `datacoves/projects/<project>/deploy-key` in each of those backends when you save the project, and the form says it is stored in your secrets backend. Otherwise it stays in Datacoves.
- **`Use an existing key from your secrets backend`:** store the OpenSSH private key (`-----BEGIN OPENSSH PRIVATE KEY-----` ...) in your backend, fill in the secret reference, the property and the public key, click `Use this reference` and save the project.

Each environment reads the deploy key from its own secrets backend, so a referenced key must exist in the backend of every environment. The connection test reads it through one of the project's environments, so a referenced deploy key can only be tested once the project has an environment.

## Rotation

Update the secret in your backend. Datacoves reads every secret it uses again every minute, and the new value reaches your workloads without any change in Datacoves:

| Credential | Airflow | VS Code |
| --- | --- | --- |
| Snowflake key, BigQuery keyfile (files) | Within about two minutes, no restart | Within about two minutes, no restart |
| Redshift password, Databricks token (environment variables) | Tasks that start after the change | After your VS Code workspace restarts |
| Git SSH keys | Within about two minutes, no restart | After your VS Code workspace restarts |

You can also rotate from Datacoves: type a new password in the connection, or create a new key and use it, and Datacoves writes the new value to your backend.

To rotate a Snowflake key pair without failures, keep the old key valid until Datacoves uses the new one. Snowflake accepts two public keys per user for this purpose:

1. Generate the new key pair and register the new public key in the free slot, for example `ALTER USER svc_loader SET RSA_PUBLIC_KEY_2 = '...';`.
2. Update the private key in your secrets backend.
3. Wait for the rotation notice (see below), or check that the fingerprint shown in Datacoves matches `RSA_PUBLIC_KEY_2_FP` in `DESC USER svc_loader`.
4. Once your jobs run with the new key, remove the old one: `ALTER USER svc_loader UNSET RSA_PUBLIC_KEY;`.

To rotate a git key, add the new public key to your git provider next to the old one, update the secret, and remove the old public key once Airflow and VS Code use the new one.

For passwords and tokens, keep the old value valid until running Airflow tasks finish and VS Code workspaces have restarted, where your warehouse allows it.

## Status and notifications

Credentials read from your secrets backend show a status badge in the service connections list, in the connection forms and next to your keys:

| Badge | Meaning |
| --- | --- |
| `Key pending` / `Secret pending` | Not read yet, for example right after the connection was saved. |
| `Key in sync` / `Secret in sync` | Read from your secrets backend. |
| `Key out of sync` / `Secret out of sync` | The last read failed. Datacoves keeps using the value it read before, so nothing fails yet. |
| `Key unreadable` / `Secret unreadable` | The value has never been read. Connections that use it fail until it can be read. |

Hover the badge for the error and for when the value in use last changed. For keys, the badge also shows the fingerprint of the public key in use, in the same `SHA256:...` format as Snowflake's `RSA_PUBLIC_KEY_FP`. Click it to copy it. The fingerprint appears after Datacoves next checks your secrets, within about two minutes of saving the connection.

Datacoves also tells you, by email and as a notification in the workbench, when:

- the value in use changed (a rotation reached the environment), including the new and the previous fingerprint for keys;
- reading the secret started failing, with the error. The previous value is still in use, so do not remove it from the warehouse until this is fixed;
- reading works again.

The notices for a database connection go to its owner. The notices for a service connection go to the users who can edit service connections in the account. A rotation is noticed within about three minutes, and a secret used in several environments sends one notice per environment.

Git keys show no status badge and send no notices; if a git key can not be read, the connection test of the project or of your repository shows the error.

## Troubleshooting

Testing a connection (saving its form, or the `Test connection` button next to it) reads the secret again right away and shows the error your backend returned, for example `Secret does not exist`. After fixing the problem in your backend, test the connection again to retry.

Common errors:

- **`Secrets referenced from your secrets backend need the External Secrets Operator, which is not installed in this cluster`:** the feature has not been enabled for your account yet; contact Datacoves.
- **`The environment's secrets backend can't be used for keys` (or `secrets`) followed by a reason:** the environment has no secrets backend, or its authentication is not supported (see the tables above).
- **An access denied error when saving a key or a connection:** the backend identity can not write under `datacoves/`; see [Permissions](#permissions). The form shows the error and the key or connection is not saved.
- **`Secret does not exist`, or an access denied error when reading:** check the reference and that the backend identity can read it.
- **`The secret was read but it holds no ...`:** the secret exists but the property is wrong or empty. Check the property name, or leave it empty if the whole secret is the value.

If the feature is later turned off for your account, credentials already in your secrets backend keep working; new ones are kept in Datacoves.
