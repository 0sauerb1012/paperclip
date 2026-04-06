# Repository Guidelines

## Project Structure & Module Organization

This repository has two layers:

- Root: AWS deployment assets for a private Paperclip lab, including [`main.tf`](/home/ben/Desktop/agentwork/paperclip/main.tf), [`variables.tf`](/home/ben/Desktop/agentwork/paperclip/variables.tf), [`outputs.tf`](/home/ben/Desktop/agentwork/paperclip/outputs.tf), and [`user_data.sh.tftpl`](/home/ben/Desktop/agentwork/paperclip/user_data.sh.tftpl).
- [`paperclip/`](/home/ben/Desktop/agentwork/paperclip/paperclip): the upstream application monorepo. Main areas are `server/` for the API, `ui/` for the React frontend, `cli/` for the CLI, `packages/` for shared libraries and adapters, `tests/` for Playwright coverage, `doc/` and `docs/` for documentation, and `scripts/` for build and release helpers.

Keep Terraform changes at the repo root. Make application changes from the `paperclip/` directory.

## Build, Test, and Development Commands

Run app commands from `paperclip/`:

- `pnpm install`: install workspace dependencies.
- `pnpm dev`: start the full local dev stack on `http://localhost:3100`.
- `pnpm build`: build all packages.
- `pnpm typecheck`: run TypeScript checks across the workspace.
- `pnpm test:run`: run Vitest suites once.
- `pnpm test:e2e`: run Playwright end-to-end tests.

Run infra commands from the repo root:

- `terraform fmt`: format Terraform files.
- `terraform validate`: validate the AWS deployment config.
- `terraform plan`: review infrastructure changes before apply.

## Coding Style & Naming Conventions

Use 2-space indentation in Terraform, JSON, YAML, and Markdown. Follow the existing TypeScript style in `paperclip/`: ES modules, clear type names, and small focused files. Use `PascalCase` for React components, `camelCase` for functions and variables, and kebab-case for scripts and docs files such as `docker-build-test.sh`.

Prefer existing tooling over ad hoc formatting. This repo uses `vitest`, `playwright`, `typescript`, and Terraform’s built-in formatter.

## Testing Guidelines

Unit and integration tests use Vitest; end-to-end and release smoke coverage use Playwright. Name tests `*.test.ts`, `*.test.tsx`, or place them in `tests/` where project conventions already do so. Add or update tests with behavior changes, especially in `server/`, `ui/`, and shared packages.

## Commit & Pull Request Guidelines

Recent history favors short, imperative subjects, often with prefixes like `fix:` or direct summaries such as `updated release notes`. Keep commit titles concise and specific.

PRs should include:

- a clear summary of the change
- linked issue or context when applicable
- test evidence (`pnpm test:run`, `pnpm test:e2e`, `terraform validate`, etc.)
- screenshots or recordings for UI changes

## Security & Configuration Tips

Do not commit real API keys, SSH keys, or populated `terraform.tfvars`. Keep `allowed_cidr` narrow, prefer `/32` operator IPs, and review any `user_data` or Docker changes for secret exposure before merging.
