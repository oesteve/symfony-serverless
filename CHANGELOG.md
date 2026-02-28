# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]
### Added
- None.

## [0.2.0] - 2026-02-28
### Added
- Refactored `docker/runtime/bootstrap` to use Guzzle's asynchronous requests (`getAsync`) to fetch next Lambda invocation.
- Implemented Symfony kernel pre-booting while waiting for the next request.
- Added `MAX_REQUESTS` and `MEMORY_LIMIT` environment variables to the runtime to prevent memory leaks and improve reliability.
- Significantly improved `README.md` with detailed performance optimization explanation, deployment guide, and local testing instructions.
- Added performance measurement examples using advanced cURL formatting.
- Improved Request creation logic and logging.
- Image tags are now defined by the build date.
- Created `CHANGELOG.md` to track project changes.
- Added mechanism to trigger Docker builds and API Gateway deployments based on `CHANGELOG.md` tags (`[release:build_docker]`, `[release:deploy_api_gateway]`).

## [0.1.0] - 2026-02-27
### Added
- Initial release with PHP Lambda runtime and API Gateway deployment.
