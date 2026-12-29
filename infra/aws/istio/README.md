# Istio AWS and Cloudflare Terraform

Run Terraform from this directory with AWS credentials for the S3 backend and
AWS resources, and a Cloudflare API token (`CLOUDFLARE_API_TOKEN`).

Terraform needs the bundled `registry.istio.io` Worker at
`registry-redirector/dist/index.js` even when only planning AWS changes.
Clone and build the Worker locally before running `terraform validate` or
`terraform plan`:

```sh
git clone https://github.com/howardjohn/registry-redirector.git
(
  cd registry-redirector
  npm ci
  npx wrangler deploy --env="" --dry-run --outdir dist
)
terraform init
terraform validate
terraform plan
```

Wrangler's dry run only builds the bundle; Terraform manages the deployment.

To change the `slack.istio.io` redirect, edit `slack_invite_url` in
[`cloudflare.tf`](cloudflare.tf).
