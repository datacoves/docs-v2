---
title: "Configure SSH Keys for Git Repos in Datacoves"
sidebar_label: "SSH Keys"
description: "Generate and configure SSH keys in Datacoves to clone git repositories, including adding your public key as a deployment key in GitHub or GitLab."
sidebar_position: 71
---
# How to configure a SSH Key to clone a git repository

Datacoves can generate the key for you or take a private key you provide. When your project uses its own secrets backend, the private key is kept there instead of in Datacoves; see [Keep credentials and git keys in your secrets backend](/docs/how-tos/datacoves/how_to_credentials_from_secrets_backend#database-connections-and-keys-users).

Each user has one git key. To replace it, delete it in _Settings > Git Access_, generate a new one, add its public key to your git provider and test it. VS Code stops while you have no tested key and starts again on its own with the new one: you don't need to restart it.

## Clone a Git repository for development purposes (write access required)

[Github SSH user keys](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account)

[Gitlab SSH user keys](https://www.theserverside.com/blog/Coffee-Talk-Java-News-Stories-and-Opinions/How-to-configure-GitLab-SSH-keys-for-secure-Git-connections#:~:text=Configure%20GitLab%20SSH%20keys,-Log%20into%20GitLab%20and%20click)

[Bitbucket SSH user keys](https://dev.to/jorge_rockr/configuring-ssh-key-for-bitbucket-repositories-2925)

## Clone a Git repository for deployment purposes (read-only access)

[Github SSH deploy keys](https://docs.github.com/en/developers/overview/managing-deploy-keys)

[Gitlab SSH deploy keys](https://docs.gitlab.com/ee/user/project/deploy_keys/)

[Bitbucket SSH deploy keys](https://support.atlassian.com/bitbucket-cloud/docs/add-access-keys/)
