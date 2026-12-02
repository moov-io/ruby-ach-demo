# Contributing

Thank you for your interest in this project.

The easiest way to contribute is to give feedback on the documentation. You can send a message on our [Slack channel](https://slack.moov.io) or open a pull request with a documentation change.

If you find a problem, open a GitHub issue with enough detail to reproduce it. We also welcome pull requests.

Please read our [Code of Conduct](https://github.com/moov-io/ach/blob/master/CODE_OF_CONDUCT.md) before you start.

We use GitHub to review pull requests.

* If you have a small fix or improvement, open a pull request and describe the change.
* If you plan a larger change, open a GitHub issue first so we can discuss the design.

## Development

This repository is a Ruby sample. It is not a Go project.

1. Install Ruby. The required version is in `.ruby-version`.
2. Install Bundler 2.6.9 and the gems:

   ```
   bundle config set path vendor/bundle
   bundle install
   ```

3. Start the ACH API and run the sample. See the "Run with Ruby" section in the [README](README.md).
