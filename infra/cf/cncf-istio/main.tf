variable "account_id" {
  description = "Cloudflare account ID"
  type        = string
  default     = "1eb8152ceed73d3ee6f66c3557819d4c"
}

variable "zone_id" {
  description = "Cloudflare zone ID"
  type        = string
  default     = "e38050a1f3f682c6dbeba6087625fbe4"
}

# Use ACM outputs to keep DNS validation records current without copying tokens.
data "terraform_remote_state" "aws_istio" {
  backend = "s3"

  config = {
    bucket = "istio-terraform"
    key    = "istio/terraform.tfstate"
    region = "us-west-2"
  }
}

locals {
  # Where slack.istio.io redirects to. By default, invite links expires after 400 uses or 30 days,
  # but a Slack admin can set "no expiry" in "Edit link settings" when creating a link.
  slack_invite_url = "https://join.slack.com/t/istio/shared_invite/zt-3ydliqy1e-GbOz5FuwQNEUvwU3EzEh7w"

  istio_registry_mappings = {
    release            = "gcr.io/istio-release"
    testing            = "ghcr.io/istio/testing"
    prerelease-testing = "ghcr.io/istio/prerelease-testing"
  }
}
