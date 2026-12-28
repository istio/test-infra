mock_provider "cloudflare" {}

run "validation_record_can_be_staged_first" {
  command = plan

  plan_options {
    target = [
      cloudflare_dns_record.prow_private_acm_validation,
      cloudflare_dns_record.gcsweb_acm_validation,
    ]
  }

  override_data {
    target = data.terraform_remote_state.aws_istio
    values = {
      outputs = {
        gcsweb_istio_io_certificate_validation = {
          "gcsweb.istio.io" = {
            name  = "_example.gcsweb.istio.io."
            type  = "CNAME"
            value = "_gcsweb.acm-validations.aws."
          }
        }
        prow_private_istio_io_certificate_validation = {
          "prow-private.istio.io" = {
            name  = "_example.prow-private.istio.io."
            type  = "CNAME"
            value = "_example.acm-validations.aws."
          }
        }
      }
    }
  }

  assert {
    condition = (
      cloudflare_dns_record.prow_private_acm_validation.content == "_example.acm-validations.aws" &&
      cloudflare_dns_record.gcsweb_acm_validation.content == "_gcsweb.acm-validations.aws"
    )
    error_message = "The ACM validation record must be available before certificate validation."
  }
}

run "unvalidated_certificate_blocks_dns_cutover" {
  command = plan

  override_data {
    target = data.terraform_remote_state.aws_istio
    values = {
      outputs = {
        aws_prow_istio_io_certificate_validation = {
          "aws.prow.istio.io" = {
            name  = "_public.aws.prow.istio.io."
            type  = "CNAME"
            value = "_public.acm-validations.aws."
          }
        }
        gcsweb_istio_io_certificate_validation = {
          "gcsweb.istio.io" = {
            name  = "_example.gcsweb.istio.io."
            type  = "CNAME"
            value = "_gcsweb.acm-validations.aws."
          }
        }
        prow_private_istio_io_certificate_validation = {
          "prow-private.istio.io" = {
            name  = "_example.prow-private.istio.io."
            type  = "CNAME"
            value = "_example.acm-validations.aws."
          }
        }
      }
    }
  }

  expect_failures = [cloudflare_dns_record.prow_private, cloudflare_dns_record.gcsweb]
}

run "validated_certificate_permits_dns_cutover" {
  command = plan

  override_data {
    target = data.terraform_remote_state.aws_istio
    values = {
      outputs = {
        aws_prow_istio_io_certificate_validation = {
          "aws.prow.istio.io" = {
            name  = "_public.aws.prow.istio.io."
            type  = "CNAME"
            value = "_public.acm-validations.aws."
          }
        }
        gcsweb_istio_io_certificate_validation = {
          "gcsweb.istio.io" = {
            name  = "_example.gcsweb.istio.io."
            type  = "CNAME"
            value = "_gcsweb.acm-validations.aws."
          }
        }
        prow_private_istio_io_certificate_validation = {
          "prow-private.istio.io" = {
            name  = "_example.prow-private.istio.io."
            type  = "CNAME"
            value = "_example.acm-validations.aws."
          }
        }
        prow_private_istio_io_validated_certificate_arn = "arn:aws:acm:us-west-2:123456789012:certificate/example"
        gcsweb_istio_io_validated_certificate_arn       = "arn:aws:acm:us-west-2:123456789012:certificate/gcsweb"
      }
    }
  }

  assert {
    condition = (
      cloudflare_dns_record.aws_prow_acm_validation.name == "_public.aws.prow.istio.io" &&
      cloudflare_dns_record.aws_prow_acm_validation.content == "_public.acm-validations.aws"
    )
    error_message = "The public Prow validation record must use the ACM output without trailing dots."
  }
}
