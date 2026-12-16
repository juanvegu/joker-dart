# Contributing to Joker 🃏

First off, thank you for considering contributing to Joker! It's people like you that make the open-source community such an amazing place. We welcome any form of contribution, from reporting bugs and suggesting features to submitting pull requests.

## Code of Conduct

This project and everyone participating in it is governed by our [Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code. Please report unacceptable behavior.

## How Can I Contribute?

### Reporting Bugs

If you find a bug, please make sure to:

1. **Check the existing issues** to see if someone else has already reported it.
2. If not, **create a new issue**.
3. Provide a **clear and descriptive title**.
4. Include as much information as possible:
    * Steps to reproduce the bug.
    * What you expected to happen.
    * What actually happened.
    * Code snippets, screenshots, and error messages.
    * Your Flutter/Dart version.

### Suggesting Enhancements

If you have an idea for a new feature or an improvement:

1. **Create a new issue**.
2. Provide a **clear title** and a detailed description of your suggestion.
3. Explain **why** this enhancement would be useful and what problem it solves.

### Your First Code Contribution (Pull Requests)

Here’s a quick guide on how to get started.

### 1. Fork & Clone

* Fork the repository to your own GitHub account.
* Clone your fork to your local machine:

  ```bash
  git clone https://github.com/juanvegu/joker-dart.git
  cd joker-dart
  ```

### 2. Set Up Your Environment

* We use [Melos](https://melos.invertase.dev) to manage this monorepo. First, make sure you have it installed:

  ```bash
  dart pub global activate melos
  ```

* Bootstrap the project. This will install all dependencies and link the local packages together.

  ```bash
  melos bootstrap
  ```

### 3. Create a New Branch

* Create a branch from `develop` for your changes. Please use a descriptive branch name.

  ```bash
  git checkout develop
  git checkout -b feat/add-new-matcher # For features
  # or
  git checkout -b fix/resolve-dio-bug # For bug fixes
  ```

### 4. Make Your Changes

* Write your code! Make sure to also add or update tests for your changes.

### 5. Run Local Checks

* Before pushing, make sure all tests and analysis pass. You can run these checks across all packages using our Melos scripts:

  ```bash
  melos run analyze
  melos run test
  melos run test:web
  melos run test:examples
  ```

### 6. Commit Your Changes

* We follow the [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) specification. This is important because our release process relies on it. Your commit messages should be structured like this:

  ```bash
  # Example for a new feature
  git commit -m "feat(joker_dio): add support for streaming responses"

  # Example for a bug fix
  git commit -m "fix(joker): correct handling of request headers"
  ```

### 7. Push to Your Fork

* Push your new branch to your forked repository.

  ```bash
  git push origin feat/add-new-matcher
  ```

### 8. Open a Pull Request

* Go to the original `joker-dart` repository on GitHub and open a new Pull Request.
* Set the target branch to **`develop`**.
* Fill out the PR template with a clear description of your changes.

Once you've submitted your PR, a project maintainer will review it. Thank you for your contribution!

## Releases (maintainers)

The repository follows gitflow. `main` only receives `release/*` and `hotfix/*` branches.

1. Create `release/x.y.z` from `develop`, or `hotfix/x.y.z` from `main`.
2. Set the same `version` in the three packages, even if some have no changes, and update their `CHANGELOG.md`. Each version needs a `## x.y.z` section, and build suffixes such as `+1` are not supported.
3. Run `melos run release:check` and open a pull request to `main`.
4. Once merged, the `Release` workflow tags every new version (`joker-vX.Y.Z`, `joker_http-vX.Y.Z`, `joker_dio-vX.Y.Z`), creates its GitHub release from the changelog and, if enabled, publishes it to pub.dev.
5. Merge the same branch into `develop`.

### Enabling automatic publishing

Tags and releases work without any setup. Publishing to pub.dev needs all of this:

1. On pub.dev, in the *Admin* tab of each package, enable publishing from GitHub Actions with the repository `juanvegu/joker-dart`, the tag pattern `<package>-v{{version}}` and the environment `pub.dev`.
2. On GitHub, create the environment `pub.dev` with a required reviewer, so every publication needs an approval.
3. On GitHub, create a fine-grained token limited to this repository with write access to *Contents*, and save it as the secret `RELEASE_TOKEN`.
4. On GitHub, create the repository variable `PUB_PUBLISHING` with the value `true`.

## Styleguides

### Git Commit Messages

As mentioned, we use **Conventional Commits**. Please ensure your commit messages adhere to this format.

### Dart Style

We follow the official [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style). The `melos run analyze` command will help enforce these rules.
