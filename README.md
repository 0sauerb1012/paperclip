# Paperclip AWS Private Lab

This Terraform creates a small, first-pass AWS lab deployment for Paperclip AI. It is intentionally minimal and security-conscious: a dedicated VPC, one public subnet, one Ubuntu EC2 instance, tightly scoped security group rules, and Docker-based Paperclip startup managed by `systemd`.

This is meant for private operator access, not a public or production-hardened deployment.

## What it creates

- A new VPC with DNS support enabled
- One public subnet, internet gateway, route table, and route table association
- One security group that only allows inbound `22/tcp` and `3100/tcp` from `allowed_cidr`
- One Ubuntu 24.04 EC2 instance with an encrypted root EBS volume
- An optional AWS key pair if you provide `public_key`
- An EC2 IAM role with read access to only the configured Secrets Manager secrets
- Cloud-init bootstrap that installs Docker and AWS CLI, builds the Paperclip image on the instance, reads API keys from Secrets Manager, and starts the container with `systemd`

## Configure `terraform.tfvars`

Copy the example file and adjust the values:

```sh
cp terraform.tfvars.example terraform.tfvars
```

Set at least:

- `allowed_cidr` to your current public IP in CIDR notation, for example `198.51.100.25/32`
- `public_key` if you want Terraform to create an EC2 key pair for SSH access
- `openai_api_key_secret_arn` and `anthropic_api_key_secret_arn` only if you want those providers available inside Paperclip

Create Secrets Manager secrets before `terraform apply` if you want model provider access. Store each API key either as:

- a plaintext secret value containing just the API key, or
- a JSON secret with keys like `OPENAI_API_KEY` / `openai_api_key` or `ANTHROPIC_API_KEY` / `anthropic_api_key`

Example:

```sh
aws secretsmanager create-secret \
  --name paperclip/openai \
  --secret-string '{"OPENAI_API_KEY":"sk-..."}'
```

## Run Terraform

```sh
terraform init
terraform plan
terraform apply
```

## Access Paperclip

After `terraform apply`, Terraform outputs the instance public IP and a URL in the form:

```text
http://<public-ip>:3100
```

Use that URL from a client inside `allowed_cidr`.

## SSH Access

If you supplied `public_key`, you can SSH as the default Ubuntu user:

```sh
ssh ubuntu@<public-ip>
```

If you later change the key material, update `public_key` and re-apply.

## Security notes

- Use a single trusted public IP in CIDR notation such as `/32`; do not open `0.0.0.0/0`
- If your ISP-assigned public IP changes, update `allowed_cidr` and re-apply so you do not lock yourself out
- Keep secret ARNs in Terraform inputs and store the actual API keys in AWS Secrets Manager
- The bootstrap script still writes fetched API keys to an instance env file for the running container, so this is improved secret handling, not full secret elimination
- This is a first-pass private lab deployment and is not production-hardened
