# Current Deployment Notes

## Scope

This workspace currently contains a first-pass Terraform deployment for a private Paperclip lab in AWS. The infrastructure files live at the repository root and are intentionally separate from the upstream application source under `paperclip/`.

## Current Design Decisions

- Deploy a fresh VPC with one public subnet only.
- Use a single EC2 instance running Ubuntu 24.04.
- Restrict inbound access on `22/tcp` and `3100/tcp` to one operator CIDR via `allowed_cidr`.
- Use an encrypted `gp3` root volume.
- Require IMDSv2 on the instance.
- Create an AWS key pair only when `public_key` is provided.
- Bootstrap Paperclip with EC2 user data, Docker, and a `systemd` unit.
- Persist Paperclip data on the host at `/opt/paperclip`, mounted into the container as `/paperclip`.

## Important Implementation Detail

The current bootstrap script does not pull a prebuilt Paperclip image. It:

1. installs Docker and Git
2. clones `https://github.com/paperclipai/paperclip.git`
3. builds the Docker image locally on the instance
4. runs the container with `systemd`

This is simple for a lab environment, but it is slower and less reproducible than pinning a specific image tag or commit SHA.

## Follow-Up Improvements

- Pin the Paperclip source to a tagged release or commit SHA.
- Consider switching from local `docker build` to a published image.
- Move runtime secrets out of user data if the deployment needs stronger secret handling.
- Add CloudWatch logging, SSM access, or private networking only if the lab needs them.
- Revisit the architecture before calling this production-ready.
