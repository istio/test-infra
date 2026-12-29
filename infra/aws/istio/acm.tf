# ACM certificate for the public HTTPS webhook endpoint (aws.prow.istio.io),
# served by the `prow` control-plane ALB (prow/aws/cluster/tls-ing.yaml).
resource "aws_acm_certificate" "aws_prow_istio_io" {
  domain_name       = "aws.prow.istio.io"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# Order the waiters without changing their replacement-triggering inputs.
resource "aws_acm_certificate_validation" "aws_prow_istio_io" {
  certificate_arn = aws_acm_certificate.aws_prow_istio_io.arn
  depends_on      = [cloudflare_dns_record.aws_prow_acm_validation]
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
  depends_on      = [cloudflare_dns_record.prow_private_acm_validation]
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
  depends_on      = [cloudflare_dns_record.gcsweb_acm_validation]
}
