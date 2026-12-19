# ACM certificate for the public HTTPS webhook endpoint (aws.prow.istio.io),
# served by the `prow` control-plane ALB (prow/aws/cluster/tls-ing.yaml).
# Cloudflare manages the DNS validation record using the output below.
resource "aws_acm_certificate" "aws_prow_istio_io" {
  domain_name       = "aws.prow.istio.io"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate_validation" "aws_prow_istio_io" {
  certificate_arn = aws_acm_certificate.aws_prow_istio_io.arn
}

output "aws_prow_istio_io_certificate_validation" {
  description = "DNS validation record to create in Cloudflare for the aws.prow.istio.io ACM certificate."
  value = {
    for dvo in aws_acm_certificate.aws_prow_istio_io.domain_validation_options :
    dvo.domain_name => {
      name  = dvo.resource_record_name
      type  = dvo.resource_record_type
      value = dvo.resource_record_value
    }
  }
}

resource "aws_acm_certificate" "prow_private_istio_io" {
  domain_name       = "prow-private.istio.io"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate_validation" "prow_private_istio_io" {
  certificate_arn = aws_acm_certificate.prow_private_istio_io.arn
}

output "prow_private_istio_io_certificate_validation" {
  description = "DNS validation record for the private Prow ACM certificate."
  value = {
    for dvo in aws_acm_certificate.prow_private_istio_io.domain_validation_options :
    dvo.domain_name => {
      name  = dvo.resource_record_name
      type  = dvo.resource_record_type
      value = dvo.resource_record_value
    }
  }
}

output "prow_private_istio_io_validated_certificate_arn" {
  description = "ARN of the validated private Prow ACM certificate."
  value       = aws_acm_certificate_validation.prow_private_istio_io.certificate_arn
}

resource "aws_acm_certificate" "gcsweb_istio_io" {
  domain_name       = "gcsweb.istio.io"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate_validation" "gcsweb_istio_io" {
  certificate_arn = aws_acm_certificate.gcsweb_istio_io.arn
}

output "gcsweb_istio_io_certificate_validation" {
  description = "DNS validation record for the gcsweb ACM certificate."
  value = {
    for dvo in aws_acm_certificate.gcsweb_istio_io.domain_validation_options :
    dvo.domain_name => {
      name  = dvo.resource_record_name
      type  = dvo.resource_record_type
      value = dvo.resource_record_value
    }
  }
}

output "gcsweb_istio_io_validated_certificate_arn" {
  description = "ARN of the validated gcsweb ACM certificate."
  value       = aws_acm_certificate_validation.gcsweb_istio_io.certificate_arn
}
