# moov-io/ruby-ach-demo

[![Build Status](https://github.com/moov-io/ruby-ach-demo/actions/workflows/test.yml/badge.svg?branch=master)](https://github.com/moov-io/ruby-ach-demo/actions/workflows/test.yml)
[![Apache 2 licensed](https://img.shields.io/badge/license-Apache2-blue.svg)](https://raw.githubusercontent.com/moov-io/ruby-ach-demo/master/LICENSE)

This repository is a sample Ruby app. It is not an official Ruby SDK.

The sample uses the [moov-io/ach](https://github.com/moov-io/ach) HTTP API to build a NACHA-compliant PPD payroll ACH file. There is no official Ruby client library. This sample calls the API with `Net::HTTP`. You can also generate a client from the [OpenAPI specification](https://github.com/moov-io/ach/blob/master/openapi.yaml).

ACH is used to transfer trillions of dollars annually in the United States. The underlying format sends plaintext files between Financial Institutions and the [United States FED](https://www.frbservices.org/financial-services/fedach-services/).

Example use cases of ACH:

- Direct Deposit from your employer, and government benefits (Social Security)
- Paying a friend via apps (P2P payments)
- Stock / Retirement investments or withdrawals

We offer documentation on [how ACH works](https://moov-io.github.io/ach/intro) and Gusto has an excellent four part series on "[How ACH works: A developer perspective](https://engineering.gusto.com/how-ach-works-a-developer-perspective-part-1/)".

If you need a full stack service that sends ACH files to your bank, see [achgateway](https://github.com/moov-io/achgateway).

## Prerequisites

Port 8080 must be free.
The ACH API listens on port 8080.

### Docker Compose

The Compose path needs [Docker](https://docs.docker.com/get-docker/) with [Compose](https://docs.docker.com/compose/) v2.

### Ruby

Install these tools for the Ruby path:

- [Ruby](https://www.ruby-lang.org/) at the version in `.ruby-version` (4.1.0)
- [Bundler](https://bundler.io/) 2.6.9
- The Moov ACH HTTP API. Use one of these sources:
  - [Docker](https://docs.docker.com/get-docker/) and the `moov/ach:v1.72.4` image
  - the `ach` server binary from the [moov-io/ach v1.72.4 release](https://github.com/moov-io/ach/releases/tag/v1.72.4)

## Run with Ruby

1. Clone this repository and go to the project directory:

   ```
   git clone https://github.com/moov-io/ruby-ach-demo.git
   cd ruby-ach-demo
   ```

2. Install the gems into `vendor/bundle`:

   ```
   bundle config set path vendor/bundle
   bundle install
   ```

3. Start the ACH API in one terminal:

   ```
   docker run --rm -p 8080:8080 moov/ach:v1.72.4
   ```

   Or run the `ach` server binary and listen on port 8080:

   ```
   ach -http.addr :8080
   ```

4. In a second terminal, run the sample:

   ```
   bundle exec ruby main.rb
   ```

   The sample calls `http://localhost:8080` by default. To use a different ACH API, set the `ACH_URL` environment variable.

## Run with Docker Compose

Use these steps when the ACH API must stay up after the sample exits.
Get the file from the API after the sample exits.

1. Go to the project directory.

2. Build the images before the first run:

   ```
   docker compose build
   ```

   Compose tags the sample image `moov/ruby-ach-demo:latest`.
   Compose does not pull the sample image from Docker Hub.
   If the sample image is missing, Compose builds it.
   Build the images again after you change a Dockerfile or `main.rb`.

3. Start the ACH API and keep it running:

   ```
   docker compose up -d ach
   ```

   The ACH API stays running in the background. The next step waits until `GET /ping` succeeds.

4. Run the sample:

   ```
   docker compose run --rm demo
   ```

   The sample uses `ACH_URL=http://ach:8080`.
   The sample writes the NACHA file to `/output/payroll.ach`.
   Compose mounts the project directory at `/output`.
   On the host, the file is `payroll.ach` in the project directory.

5. Get the file from the API.
   Copy the file ID from the sample output.
   Replace `FILE_ID` in this command:

   ```
   curl http://localhost:8080/files/FILE_ID/contents
   ```

   List files at `http://localhost:8080/files`.

6. Stop the containers when you finish:

   ```
   docker compose down
   ```

   This command removes the containers.
   The file `payroll.ach` stays in the project directory.

`make` builds the sample image and tags it `moov/ruby-ach-demo:latest`.
`make run` starts Compose and uses that image.
`make run` does not build the sample image again.
Compose builds the ACH image when that image is missing.
`make run` stops the ACH API when the sample exits.
Use steps 3 to 6 when you need the API after the sample exits.
The flag `--abort-on-container-exit` stops the ACH API.
After that stop, `curl` cannot call the API.

## Output

A successful run prints the file ID and the absolute path of the NACHA file.
Example:

```
Moov ACH Ruby Demo (version v0.1.0-dev)
File ea990a921f240eb71f29d80167a07755 created
Wrote NACHA file to /home/user/ruby-ach-demo/payroll.ach
File validated successfully
```

The sample writes the file to `OUTPUT_PATH`.
The default value is the absolute path of `payroll.ach` in the project directory.
Set `OUTPUT_PATH` to use a different path.
With Docker Compose, `OUTPUT_PATH` is `/output/payroll.ach`.
Compose mounts the project directory at `/output`.
On the host, the file is `payroll.ach` in the project directory.

Each line is a 94-character record.
The file has one File Header and one PPD credit batch.
The batch has three employee entries.
The file also has the matching control records and padding records.
The padding records make the file length a multiple of 10.

At startup, the sample deletes the old output file. If validation fails, the sample deletes the output file. In Compose, the sample runs as the owner of the project directory, so that user owns `payroll.ach`.

Get the same file from `/files/{id}/contents`.
List files at `http://localhost:8080/files`.

## What the sample does

1. Wait until `GET /ping` returns `PONG`.
2. Build one PPD credit batch for three employees. The company entry description is `PAYROLL`. `effectiveEntryDate` is the next weekday after today. This date can fall on a Federal Reserve holiday. The sample does not move that date for a holiday. Banks do not settle ACH files on Federal Reserve holidays.
3. `POST` the file to `/files/create`.
4. `GET` the file contents and write them to `OUTPUT_PATH`.
5. `GET /files/{id}/validate`. The ACH API returns `{"error":null}` for a valid file. For all other responses, delete the output file and exit with an error.

The sample sends batch and file control records with the entry count, entry hash, and debit and credit totals. `POST /files/create` recalculates those control records. To check client-supplied totals before Create, see [Control totals](https://moov-io.github.io/ach/custom-validation/#control-totals) in the custom validation documentation (`ValidateTotals`).

The [ACH API reference](https://moov-io.github.io/ach/api/) describes every endpoint used in `main.rb`.

This tutorial is for people who already understand ACH files and want to build one with the Moov ACH API. It does not cover how you send a completed file to your bank.

## Getting Help

 channel | info
 ------- | -------
Twitter [@moov](https://twitter.com/moov) | You can follow Moov.io's Twitter feed to get updates on our project(s). You can also tweet us questions or just share blogs or stories.
[GitHub Issue](https://github.com/moov-io/ruby-ach-demo/issues) | If you are able to reproduce a problem please open a GitHub Issue under the specific project that caused the error.
[moov-io slack](https://slack.moov.io/) | Join our slack channel to have an interactive discussion about the development of the project.

## Supported and Tested Platforms

GitHub Actions tests this sample on 64-bit Ubuntu Linux.

## Contributing

Yes please! Please review our [Contributing guide](CONTRIBUTING.md) and [Code of Conduct](https://github.com/moov-io/ach/blob/master/CODE_OF_CONDUCT.md) to get started.

This project is a Ruby sample. Install the Ruby version in `.ruby-version`, then follow the "Run with Ruby" section in this README.

## License

Apache License 2.0. See [LICENSE](LICENSE) for details.
