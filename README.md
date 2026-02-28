# PHP Symfony Lambda Custom Runtime

This project demonstrates how to run a Symfony 8.0 application on AWS Lambda using a custom PHP runtime within a Docker
container. It is optimized for performance by using Guzzle's asynchronous requests and pre-booting the Symfony kernel.

## Features

- **Symfony 8.0**: Latest Symfony framework version.
- **Custom PHP Runtime**: A hand-crafted `bootstrap` script to handle Lambda invocations.
- **Async Performance**: Uses Guzzle `getAsync` to fetch the next invocation while simultaneously booting the Symfony
  kernel.
- **Dockerized**: Easy to test locally and deploy.
- **Infrastructure as Code**: Fully automated deployment using Terraform.

## Project Structure

- `src/`: Symfony application source code.
- `docker/`: Contains the `Dockerfile` and the custom `runtime/bootstrap` script.
- `aws/`: Terraform files for provisioning ECR, Lambda, and API Gateway.
- `config/`: Symfony configuration.
- `public/`: Public entry point (though the custom runtime bypasses `index.php`).

## How it Works: Performance Optimization

The core of the performance optimization lies in `docker/runtime/bootstrap`.

Traditionally, a Lambda runtime would:

1. Fetch the next request.
2. Process the request (which might involve booting the framework).
3. Send the response.
4. Repeat.

In this project, we improve this loop:

1. **Async Request**: We use Guzzle's `getAsync()` to start fetching the next invocation from the Lambda Runtime API
   without blocking the script.
2. **Kernel Pre-boot**: While the network request for the next invocation is in flight, we call `$kernel->boot()`. Since
   the kernel boot is CPU-intensive but the request is I/O-bound, they happen effectively in parallel.
3. **Wait & Process**: Once the kernel is ready, we `wait()` for the Guzzle promise to resolve. Usually, the request is
   already waiting for us.
4. **Immediate Handling**: The Symfony kernel is already booted and ready to `handle($request)` immediately,
   significantly reducing latency for the next request.

```php
// Simplified loop from docker/runtime/bootstrap
do {
    // Start fetching next request asynchronously
    $promise = $client->getAsync($nextRequestUrl);

    // Boot kernel while waiting for the network
    $kernel->boot();

    // Wait for the request to arrive (often it's already there)
    $response = $promise->wait();

    // Handle the request with a pre-booted kernel
    $res = $kernel->handle($request);
    
    // ... send response
} while (...);
```

## Runtime Lifecycle & Reliability

Unlike a traditional PHP environment (like PHP-FPM), this custom runtime is a long-running process that stays active
across multiple Lambda invocations. This is why we pre-boot the Symfony kernel outside the main loop.

### Preventing Memory Leaks

To prevent potential memory leaks and ensure the environment stays fresh, the `bootstrap` script implements a request
limit and a memory limit. After reaching either limit, the process gracefully exits, and AWS Lambda automatically starts
a new one for the next request.

You can configure these via environment variables in your Lambda or Docker setup:

- `MAX_REQUESTS`: (Default: 5) Number of requests a single process will handle before restarting.
- `MEMORY_LIMIT`: (Default: 128) Memory limit in MB. If the process exceeds this, it will restart.

For debugging purposes, you can set `MAX_REQUESTS=1` to ensure every request starts with a fresh process.


## Deployment

### Prerequisites

- Docker
- Terraform
- AWS CLI configured with appropriate permissions.

### Terraform Infrastructure

The `aws/` directory contains the Terraform configuration:

- **ECR**: An Elastic Container Registry to store the Docker image.
- **Lambda**: The function itself, configured to use the Docker image.
- **IAM**: Necessary roles and policies for Lambda execution.
- **API Gateway**: (Optional) To expose the Lambda via an HTTP endpoint.

### Automatic Builds & Pushes

The Terraform setup is "smart". It uses a `null_resource` with a `local-exec` provisioner to:

1. Build the Docker image locally.
2. Authenticate with ECR.
3. Push the image to ECR.

This is triggered automatically by Terraform when it detects changes in the source files (monitored via `src_hash` in
`locals`).

### Triggering a Deployment

The deployment logic in `aws/variables.tf` looks for specific tags in the `CHANGELOG.md` file's `[Unreleased]` section:

- `[release:build_docker]`: Triggers a new Docker build and push.
- `[release:deploy_api_gateway]`: Enables API Gateway deployment.

To deploy:

1. Update `CHANGELOG.md` with `[release:build_docker]`.
2. Run Terraform:
   ```bash
   cd aws
   terraform init
   terraform apply
   ```

### Local Testing & Performance Measurement

1. Build the image:
   ```bash
   docker build -t php-lambda -f docker/Dockerfile .
   ```

2. Run the container:
   ```bash
   docker run -p 9000:8080 -e MAX_REQUESTS=10 php-lambda
   ```

3. Test with cURL and measure execution time:
   You can use a custom cURL format to see the request's internal timing:
   ```bash
   curl -o /dev/null -s -w 'Total: %{time_total}s | Start Transfer: %{time_starttransfer}s\n' \
     -X POST "http://localhost:9000/2015-03-31/functions/function/invocations" \
     -d '{"queryStringParameters": {"name":"Junie"}}'
   ```

## Reference docs

Building PHP Lambda functions with Docker container images:
https://aws.amazon.com/blogs/compute/building-php-lambda-functions-with-docker-container-images/
