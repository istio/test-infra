# alterNAT (https://github.com/chime/terraform-aws-alternat) replaces the managed
# NAT gateway on the hot path with a NAT instance, avoiding the $0.045/GB NAT
# gateway data processing charge. The existing NAT gateway is kept as a standby;
# alterNAT's Lambda fails the route over to it if the instance is unhealthy or
# being replaced.
#
# Only prow-build is fronted by alterNAT: it carries ~24 TB/month of NAT
# traffic (~$1.1k/month in processing). prow and prow-private carry too little
# for the instance, standby, and EC2 endpoint to pay for themselves.
#
locals {
  alternat_vpcs = ["prow-build"]
}

module "alternat_prow_build" {
  source  = "chime/alternat/aws"
  version = "0.10.4"

  vpc_id = module.vpc["prow-build"].vpc_id
  # single_nat_gateway: one private route table shared by all AZs, and the NAT
  # gateway lives in the first public subnet.
  vpc_az_maps = [{
    az                 = local.azs[0]
    route_table_ids    = module.vpc["prow-build"].private_route_table_ids
    public_subnet_id   = module.vpc["prow-build"].public_subnets[0]
    private_subnet_ids = [module.vpc["prow-build"].private_subnets[0]]
  }]

  create_nat_gateways = false
  nat_gateway_id      = module.vpc["prow-build"].natgw_ids[0]

  ingress_security_group_cidr_blocks = [local.vpcs["prow-build"].cidr]

  # Peak NAT throughput is ~2 Gbps (1-minute average); c6gn.large has a ~3 Gbps
  # baseline and bursts to 25 Gbps.
  nat_instance_type = "c6gn.large"
  architecture      = "arm64"

  # The VPC is IPv4-only.
  lambda_has_ipv6     = false
  lambda_package_type = "Zip"
  lambda_zip_path     = "${path.root}/.terraform/alternat-lambda.zip"

  # Without restore, a transient connectivity-check failure leaves traffic on the
  # (expensive) standby NAT gateway until the instance is next replaced.
  enable_nat_restore = true

  nat_instance_name_prefix       = "alternat-prow-build-"
  autoscaling_hook_function_name = "alternat-prow-build-autoscaling-hook"

  nat_instance_block_devices = {
    xvda = {
      device_name = "/dev/xvda"
      ebs = {
        encrypted   = true
        volume_type = "gp3"
        volume_size = 20
      }
    }
  }
}
