---
title: "Configure SSH Keys for Git Repos in Datacoves"
sidebar_label: "SSH Keys"
description: "Generate and configure SSH keys in Datacoves to clone git repositories, including adding your public key as a deployment key in GitHub or GitLab."
sidebar_position: 71
---
# How to configure a SSH Key to clone a git repository

Datacoves can generate the key for you, take a private key you provide, or read it from your own secrets backend; see [git SSH keys from your secrets backend](/docs/how-tos/datacoves/how_to_credentials_from_secrets_backend#git-ssh-keys).

## Clone a Git repository for development purposes (write access required)

[Github SSH user keys](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account)

[Gitlab SSH user keys](https://www.theserverside.com/blog/Coffee-Talk-Java-News-Stories-and-Opinions/How-to-configure-GitLab-SSH-keys-for-secure-Git-connections#:~:text=Configure%20GitLab%20SSH%20keys,-Log%20into%20GitLab%20and%20click)

[Bitbucket SSH user keys](https://dev.to/jorge_rockr/configuring-ssh-key-for-bitbucket-repositories-2925)

## Clone a Git repository for deployment purposes (read-only access)

[Github SSH deploy keys](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys)

[Gitlab SSH deploy keys](https://docs.gitlab.com/user/project/deploy_keys/)

[Bitbucket SSH deploy keys](https://support.atlassian.com/bitbucket-cloud/docs/add-access-keys/)
