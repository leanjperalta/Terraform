module "network" {
  source = "../../modules/network"

  compartment_id = var.shr_network_compartment_id

  vcns = {
    "vcn-shr-net-dev-01" = {
      cidr_block  = "172.25.16.0/20"
      environment = "dev"
    }
    "vcn-shr-net-prd-01" = {
      cidr_block  = "172.25.0.0/20"
      environment = "prd"
    }
  }

  internet_gateways = {
    "igw-shr-net-dev-01" = {
      vcn_key     = "vcn-shr-net-dev-01"
      environment = "dev"
    }
    "igw-shr-net-prd-01" = {
      vcn_key     = "vcn-shr-net-prd-01"
      environment = "prd"
    }
  }

  nat_gateways = {
    "nat-shr-net-dev-01" = {
      vcn_key     = "vcn-shr-net-dev-01"
      environment = "dev"
    }
    "nat-shr-net-prd-01" = {
      vcn_key     = "vcn-shr-net-prd-01"
      environment = "prd"
    }
  }

  # Private access to Oracle services (OS Management Hub, Object Storage, ...)
  # without traversing the internet.
  service_gateways = {
    "sgw-shr-net-dev-01" = {
      vcn_key     = "vcn-shr-net-dev-01"
      environment = "dev"
    }
    "sgw-shr-net-prd-01" = {
      vcn_key     = "vcn-shr-net-prd-01"
      environment = "prd"
    }
  }

  route_tables = {
    "rt-shr-net-dev-01-public" = {
      vcn_key     = "vcn-shr-net-dev-01"
      environment = "dev"
      route_rules = [
        {
          destination         = "0.0.0.0/0"
          network_entity_type = "internet_gateway"
          network_entity_key  = "igw-shr-net-dev-01"
        },
      ]
    }
    "rt-shr-net-dev-01-private" = {
      vcn_key     = "vcn-shr-net-dev-01"
      environment = "dev"
      route_rules = [
        {
          destination         = "0.0.0.0/0"
          network_entity_type = "nat_gateway"
          network_entity_key  = "nat-shr-net-dev-01"
        },
        {
          destination         = "osn"
          network_entity_type = "service_gateway"
          network_entity_key  = "sgw-shr-net-dev-01"
        },
      ]
    }
    "rt-shr-net-prd-01-public" = {
      vcn_key     = "vcn-shr-net-prd-01"
      environment = "prd"
      route_rules = [
        {
          destination         = "0.0.0.0/0"
          network_entity_type = "internet_gateway"
          network_entity_key  = "igw-shr-net-prd-01"
        },
      ]
    }
    "rt-shr-net-prd-01-private" = {
      vcn_key     = "vcn-shr-net-prd-01"
      environment = "prd"
      route_rules = [
        {
          destination         = "0.0.0.0/0"
          network_entity_type = "nat_gateway"
          network_entity_key  = "nat-shr-net-prd-01"
        },
        {
          destination         = "osn"
          network_entity_type = "service_gateway"
          network_entity_key  = "sgw-shr-net-prd-01"
        },
      ]
    }
  }

  # Stateful security lists, one per tier. prd and dev are identical except
  # for the in-VCN CIDRs (lb/app subnets of each VCN); 172.23.0.0/24 is
  # external to both VCNs and shared by both.
  security_lists = {
    "sl-prd-ppac-lb-01" = {
      vcn_key     = "vcn-shr-net-prd-01"
      environment = "prd"
      ingress_rules = [
        { protocol = "tcp", cidr = "0.0.0.0/0", port = 80, description = "HTTP from internet" },
        { protocol = "tcp", cidr = "0.0.0.0/0", port = 443, description = "HTTPS from internet" },
      ]
      egress_rules = [
        { protocol = "tcp", cidr = "172.25.2.0/24", port = 80, description = "LB to app backends" },
      ]
    }
    "sl-prd-ppac-db-01" = {
      vcn_key     = "vcn-shr-net-prd-01"
      environment = "prd"
      ingress_rules = [
        { protocol = "tcp", cidr = "172.25.2.0/24", port = 5432, description = "PostgreSQL from app subnet" },
        { protocol = "tcp", cidr = "172.25.2.0/24", port = 6379, description = "Redis from app subnet" },
        { protocol = "tcp", cidr = "172.23.0.0/24", port = 5432, description = "PostgreSQL from 172.23.0.0/24" },
        { protocol = "tcp", cidr = "172.23.0.0/24", port = 6379, description = "Redis from 172.23.0.0/24" },
      ]
      egress_rules = [
        { protocol = "all", cidr = "172.25.2.0/24", description = "All traffic to app subnet" },
      ]
    }
    "sl-prd-ppac-app-01" = {
      vcn_key     = "vcn-shr-net-prd-01"
      environment = "prd"
      ingress_rules = [
        { protocol = "tcp", cidr = "172.23.0.0/24", port = 22, description = "SSH from 172.23.0.0/24" },
        { protocol = "icmp", cidr = "172.23.0.0/24", description = "All ICMP from 172.23.0.0/24" },
        { protocol = "tcp", cidr = "172.25.0.0/24", port = 80, description = "HTTP from LB subnet" },
        { protocol = "tcp", cidr = "172.25.2.0/24", port = 22, description = "SSH within app subnet" },
      ]
      egress_rules = [
        { protocol = "all", cidr = "0.0.0.0/0", description = "All outbound traffic" },
      ]
    }
    "sl-dev-ppac-lb-01" = {
      vcn_key     = "vcn-shr-net-dev-01"
      environment = "dev"
      ingress_rules = [
        { protocol = "tcp", cidr = "0.0.0.0/0", port = 80, description = "HTTP from internet" },
        { protocol = "tcp", cidr = "0.0.0.0/0", port = 443, description = "HTTPS from internet" },
      ]
      egress_rules = [
        { protocol = "tcp", cidr = "172.25.20.0/24", port = 80, description = "LB to app backends" },
      ]
    }
    "sl-dev-ppac-db-01" = {
      vcn_key     = "vcn-shr-net-dev-01"
      environment = "dev"
      ingress_rules = [
        { protocol = "tcp", cidr = "172.25.20.0/24", port = 5432, description = "PostgreSQL from app subnet" },
        { protocol = "tcp", cidr = "172.25.20.0/24", port = 6379, description = "Redis from app subnet" },
        { protocol = "tcp", cidr = "172.23.0.0/24", port = 5432, description = "PostgreSQL from 172.23.0.0/24" },
        { protocol = "tcp", cidr = "172.23.0.0/24", port = 6379, description = "Redis from 172.23.0.0/24" },
      ]
      egress_rules = [
        { protocol = "all", cidr = "172.25.20.0/24", description = "All traffic to app subnet" },
      ]
    }
    "sl-dev-ppac-app-01" = {
      vcn_key     = "vcn-shr-net-dev-01"
      environment = "dev"
      ingress_rules = [
        { protocol = "tcp", cidr = "172.23.0.0/24", port = 22, description = "SSH from 172.23.0.0/24" },
        { protocol = "icmp", cidr = "172.23.0.0/24", description = "All ICMP from 172.23.0.0/24" },
        { protocol = "tcp", cidr = "172.25.16.0/24", port = 80, description = "HTTP from LB subnet" },
        { protocol = "tcp", cidr = "172.25.20.0/24", port = 22, description = "SSH within app subnet" },
      ]
      egress_rules = [
        { protocol = "all", cidr = "0.0.0.0/0", description = "All outbound traffic" },
      ]
    }
  }

  # lb is public (behind the IGW route table); app egresses via NAT;
  # db gets no route_table_key, so it falls back to the VCN's default
  # (ruleless) route table -- fully isolated, no path outside the VCN.
  subnets = {
    "snet-dev-ppac-gru-lb-01" = {
      vcn_key            = "vcn-shr-net-dev-01"
      cidr_block         = "172.25.16.0/24"
      environment        = "dev"
      prohibit_public_ip = false
      route_table_key    = "rt-shr-net-dev-01-public"
      security_list_keys = ["sl-dev-ppac-lb-01"]
    }
    "snet-dev-ppac-gru-app-01" = {
      vcn_key            = "vcn-shr-net-dev-01"
      cidr_block         = "172.25.20.0/24"
      environment        = "dev"
      prohibit_public_ip = true
      route_table_key    = "rt-shr-net-dev-01-private"
      security_list_keys = ["sl-dev-ppac-app-01"]
    }
    "snet-dev-ppac-gru-db-01" = {
      vcn_key            = "vcn-shr-net-dev-01"
      cidr_block         = "172.25.18.0/24"
      environment        = "dev"
      prohibit_public_ip = true
      security_list_keys = ["sl-dev-ppac-db-01"]
    }
    "snet-prd-ppac-gru-lb-01" = {
      vcn_key            = "vcn-shr-net-prd-01"
      cidr_block         = "172.25.0.0/24"
      environment        = "prd"
      prohibit_public_ip = false
      route_table_key    = "rt-shr-net-prd-01-public"
      security_list_keys = ["sl-prd-ppac-lb-01"]
    }
    "snet-prd-ppac-gru-app-01" = {
      vcn_key            = "vcn-shr-net-prd-01"
      cidr_block         = "172.25.2.0/24"
      environment        = "prd"
      prohibit_public_ip = true
      route_table_key    = "rt-shr-net-prd-01-private"
      security_list_keys = ["sl-prd-ppac-app-01"]
    }
    "snet-prd-ppac-gru-db-01" = {
      vcn_key            = "vcn-shr-net-prd-01"
      cidr_block         = "172.25.4.0/24"
      environment        = "prd"
      prohibit_public_ip = true
      security_list_keys = ["sl-prd-ppac-db-01"]
    }
  }

  drg_attachments = {
    "attach-vcn-dev-to-drg" = {
      vcn_key     = "vcn-shr-net-dev-01"
      drg_id      = var.drg_drp_id
      environment = "dev"
    }
    "attach-vcn-prd-to-drg" = {
      vcn_key     = "vcn-shr-net-prd-01"
      drg_id      = var.drg_drp_id
      environment = "prd"
    }
  }

  common_tags = {
    project = "portalpaciente"
    owner   = var.owner_tag
  }
}
