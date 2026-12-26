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

locals {
  # Where https://slack.istio.io/ redirects to. The link expires after 2000 uses,
  # so a Slack admin must set "no expiry" in "Edit link settings".
  slack_invite_url = "https://join.slack.com/t/istio/shared_invite/zt-3ydliqy1e-GbOz5FuwQNEUvwU3EzEh7w"

  istio_registry_mappings = {
    release = "gcr.io/istio-release"
    testing = "ghcr.io/istio/testing"
    prerelease-testing = "ghcr.io/istio/prerelease-testing"
  }
}
