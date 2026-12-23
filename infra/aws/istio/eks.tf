locals {
  cluster_version = "1.37"
  gp3_root_volume = {
    delete_on_termination = true
    encrypted             = true
    throughput            = 300
    volume_type           = "gp3"
  }

  clusters = {
    prow = {
      node_groups = {
        default = {
          ami_type       = "AL2023_x86_64_STANDARD"
          instance_types = ["t3.large"]
          capacity_type  = "ON_DEMAND"
          min_size       = 1
          max_size       = 10
          desired_size   = 3
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 100 })
            }
          }
          labels = { prod = "prow" }
        }
      }
    }

    # Core build cluster (for both amd and arm)
    prow-build = {
      node_groups = {
        # Large build pool
        build = {
          ami_type       = "AL2023_x86_64_STANDARD"
          instance_types = ["m6a.16xlarge", "m6i.16xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 0
          max_size       = 5
          desired_size   = 1
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 512 })
            }
          }
          labels = { testing = "build-pool" }
          # so Cluster autoscaler knows about ephemeral storage availability
          # https://github.com/kubernetes/autoscaler/issues/1650
          tags = {
            "k8s.io/cluster-autoscaler/node-template/resources/ephemeral-storage" = "500Gi"
          }
        }
        # Primary test pool
        test = {
          ami_type = "AL2023_x86_64_STANDARD"
          # Test is mostly waiting for reconcialiation, so we pick a cheaper CPU.
          instance_types = ["m6a.4xlarge", "m6i.4xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 1
          max_size       = 60
          desired_size   = 1
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 256 })
            }
          }
          labels = { testing = "test-pool" }
        }
        testspot = {
          ami_type = "AL2023_x86_64_STANDARD"
          # Test is mostly waiting for reconcialiation, so we pick a cheaper CPU.
          instance_types = ["m6a.4xlarge", "m6i.4xlarge"]
          capacity_type  = "SPOT"
          min_size       = 0
          max_size       = 30
          desired_size   = 1
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 256 })
            }
          }
          labels = { testing = "test-pool" }
        }
        arm = {
          ami_type       = "AL2023_ARM_64_STANDARD"
          instance_types = ["m6g.4xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 0
          max_size       = 5
          desired_size   = 1
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 256 })
            }
          }
          labels = { testing = "test-pool" }
          # so Cluster autoscaler knows about ephemeral storage availability
          # https://github.com/kubernetes/autoscaler/issues/1650
          tags = {
            "k8s.io/cluster-autoscaler/node-template/resources/ephemeral-storage" = "240Gi"
          }
        }
        # Trusted jobs with publishing, signing, or write credentials. Keep
        # these nodes isolated from privileged presubmit workloads.
        "trusted-build" = {
          ami_type       = "AL2023_x86_64_STANDARD"
          instance_types = ["m6a.16xlarge", "m6i.16xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 0
          max_size       = 5
          desired_size   = 0
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 512 })
            }
          }
          labels = { testing = "trusted" }
          # so Cluster autoscaler knows about ephemeral storage availability
          # https://github.com/kubernetes/autoscaler/issues/1650
          tags = {
            "k8s.io/cluster-autoscaler/node-template/resources/ephemeral-storage" = "500Gi"
          }
          taints = {
            trusted = {
              key    = "testing"
              value  = "trusted"
              effect = "NO_SCHEDULE"
            }
          }
        }
        "trusted-release" = {
          ami_type       = "AL2023_x86_64_STANDARD"
          instance_types = ["m6i.4xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 0
          max_size       = 5
          desired_size   = 0
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 256 })
            }
          }
          labels = { testing = "trusted" }
          # so Cluster autoscaler knows about ephemeral storage availability
          # https://github.com/kubernetes/autoscaler/issues/1650
          tags = {
            "k8s.io/cluster-autoscaler/node-template/resources/ephemeral-storage" = "240Gi"
          }
          taints = {
            trusted = {
              key    = "testing"
              value  = "trusted"
              effect = "NO_SCHEDULE"
            }
          }
        }
        "trusted-build-arm" = {
          ami_type       = "AL2023_ARM_64_STANDARD"
          instance_types = ["m6g.16xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 0
          max_size       = 2
          desired_size   = 0
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 512 })
            }
          }
          labels = { testing = "trusted" }
          # so Cluster autoscaler knows about ephemeral storage availability
          # https://github.com/kubernetes/autoscaler/issues/1650
          tags = {
            "k8s.io/cluster-autoscaler/node-template/resources/ephemeral-storage" = "500Gi"
          }
          taints = {
            trusted = {
              key    = "testing"
              value  = "trusted"
              effect = "NO_SCHEDULE"
            }
          }
        }
        "trusted-release-arm" = {
          ami_type       = "AL2023_ARM_64_STANDARD"
          instance_types = ["m6g.4xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 0
          max_size       = 2
          desired_size   = 0
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 256 })
            }
          }
          labels = { testing = "trusted" }
          # so Cluster autoscaler knows about ephemeral storage availability
          # https://github.com/kubernetes/autoscaler/issues/1650
          tags = {
            "k8s.io/cluster-autoscaler/node-template/resources/ephemeral-storage" = "240Gi"
          }
          taints = {
            trusted = {
              key    = "testing"
              value  = "trusted"
              effect = "NO_SCHEDULE"
            }
          }
        }
      }
    }
    prow-private = {
      node_groups = {
        # Test pool
        test = {
          ami_type = "AL2023_x86_64_STANDARD"
          # Test is mostly waiting for reconcialiation, so we pick a cheaper CPU.
          instance_types = ["m6a.4xlarge", "m6i.4xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 1
          max_size       = 5
          desired_size   = 1
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 256 })
            }
          }
          labels = { testing = "test-pool" }
        }
        # High-memory build pool
        build = {
          ami_type       = "AL2023_x86_64_STANDARD"
          instance_types = ["m6a.16xlarge", "m6i.16xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 0
          max_size       = 5
          desired_size   = 0
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 512 })
            }
          }
          labels = { testing = "build-pool" }
          # so Cluster autoscaler knows about ephemeral storage availability
          # https://github.com/kubernetes/autoscaler/issues/1650
          tags = {
            "k8s.io/cluster-autoscaler/node-template/resources/ephemeral-storage" = "500Gi"
          }
        }
        arm = {
          ami_type       = "AL2023_ARM_64_STANDARD"
          instance_types = ["m6g.4xlarge"]
          capacity_type  = "ON_DEMAND"
          min_size       = 0
          max_size       = 5
          desired_size   = 0
          block_device_mappings = {
            root = {
              device_name = "/dev/xvda"
              ebs         = merge(local.gp3_root_volume, { volume_size = 256 })
            }
          }
          labels = { testing = "test-pool" }
          # so Cluster autoscaler knows about ephemeral storage availability
          # https://github.com/kubernetes/autoscaler/issues/1650
          tags = {
            "k8s.io/cluster-autoscaler/node-template/resources/ephemeral-storage" = "240Gi"
          }
        }
      }
    }
  }
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  for_each = local.clusters

  name               = each.key
  kubernetes_version = local.cluster_version

  vpc_id     = module.vpc[each.key].vpc_id
  subnet_ids = module.vpc[each.key].private_subnets

  # Auth via EKS access entries (API). This is the boundary mechanism that
  # replaces GCP project isolation: each principal is granted RBAC only on the
  # clusters it may use.
  authentication_mode = "API"
  access_entries = {
    cluster_creator = {
      principal_arn = "arn:aws:iam::678412441677:user/stevenjinxuan"
      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
    keithmattix = {
      principal_arn = "arn:aws:iam::678412441677:user/keithmattix"
      policy_associations = {
        cluster_admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
    danielhawton = {
      principal_arn = "arn:aws:iam::678412441677:user/danielhawton"
      policy_associations = {
        cluster_admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }

  kms_key_administrators = [
    "arn:aws:iam::678412441677:user/keithmattix",
    "arn:aws:iam::678412441677:user/stevenjinxuan",
  ]

  # Skeleton: public endpoint so the API is reachable while building out.
  # Lock this down (private endpoint + CIDR allow-list) before production.
  endpoint_public_access = true

  addons = merge({
    coredns = {
      configuration_values = jsonencode(merge(
        {
          podAnnotations = {
            "cluster-autoscaler.kubernetes.io/safe-to-evict" = "true"
          }
        },
        each.key == "prow-build" ? {
          nodeSelector = {
            testing = "test-pool"
          }
        } : {},
      ))
    }
    # CNI and kube-proxy must be installed before the node groups so nodes can
    # get pod networking and reach Ready; otherwise node group creation deadlocks
    # waiting on nodes that can never join.
    kube-proxy = {
      before_compute = true
    }
    vpc-cni = {
      before_compute = true
    }
    # Required for the workload IAM roles in iam.tf (EKS Pod Identity).
    eks-pod-identity-agent = {}
    metrics-server = {
      configuration_values = jsonencode({
        podAnnotations = {
          "cluster-autoscaler.kubernetes.io/safe-to-evict" = "true"
        }
      })
    }
    }, contains(["prow", "prow-build"], each.key) ? {
    aws-ebs-csi-driver = {
      configuration_values = jsonencode({
        controller = {
          # cluster autoscaler is wary about evicting this because it has an emptydir
          podAnnotations = {
            "cluster-autoscaler.kubernetes.io/safe-to-evict" = "true"
          }
        }
      })
      pod_identity_association = [{
        role_arn        = module.ebs_csi_identity.iam_role_arn
        service_account = "ebs-csi-controller-sa"
      }]
    }
  } : {})

  eks_managed_node_groups = {
    for name, config in each.value.node_groups : name => merge(
      config,
      # AWS does this dumb thing where it rebalances nodes and kills our pods.
      # This pins the node group to a single AZ that AWS won't auto rebalance.
      contains(["prow-build", "prow-private"], each.key) ? {
        subnet_ids = [module.vpc[each.key].private_subnets[0]]
      } : {},
      {
        iam_role_additional_policies = merge(
          try(config.iam_role_additional_policies, {}),
          {
            ecr_pull_through_cache_read = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
          },
        )
      },
    )
  }
}
