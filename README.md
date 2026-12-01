
# 🌐 Terraform NetBox Module

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.5.0-7B42BC?logo=terraform&logoColor=white)
![NetBox](https://img.shields.io/badge/NetBox-Infrastructure%20Management-0097A7)
![Provider](https://img.shields.io/badge/Provider-NetBox%205.8.x-blue)
![IaC](https://img.shields.io/badge/Infrastructure-as%20Code-orange)
![Status](https://img.shields.io/badge/Status-Development-yellow)

## 📖 Overview

A reusable Terraform module for managing NetBox as a centralised
infrastructure source of truth.

The module provides declarative management of physical infrastructure,
virtual infrastructure, network topology, IP address management (IPAM),
data centre infrastructure management (DCIM) and resource classification.

Resources are organised into individual Terraform files by domain,
allowing the module to remain maintainable, extensible and scalable.

## ✨ Features

### 🏢 Data Centre Infrastructure Management (DCIM)

- Geographical regions
- Sites
- Physical locations
- Equipment racks
- Manufacturers
- Device types
- Device roles
- Operating system platforms
- Physical devices
- Physical network interfaces

### 🖥️ Virtualisation

- Cluster types
- Cluster groups
- Virtualisation clusters
- Virtual machines
- Virtual network interfaces
- Virtual disks
- Primary IPv4 and IPv6 assignments
- CPU, memory and storage inventory
- Virtual machine configuration context
- Virtual machine custom fields

### 🌐 IP Address Management (IPAM)

- Virtual Routing and Forwarding (VRF)
- Network prefixes
- IPv4 and IPv6 addresses
- VLAN groups
- VLANs
- Physical interface IP assignments
- Virtual interface IP assignments
- DNS names
- Network segmentation

### 🏷️ Organisation and Classification

- Tenants
- Resource tags
- Device roles
- Resource descriptions
- Resource lifecycle statuses

### ⚙️ Terraform Capabilities

- Strongly typed input variables
- Optional resource collections
- Stable resource addresses using `for_each`
- Automatic dependency resolution
- Logical resource references
- Resource ID outputs
- Input validation
- Reusable module architecture
- External provider configuration

## 📁 Repository Structure

```text
terraform-netbox/
├── versions.tf
├── main.tf
├── regions.tf
├── sites.tf
├── locations.tf
├── tenants.tf
├── manufacturers.tf
├── device_types.tf
├── device_roles.tf
├── platforms.tf
├── racks.tf
├── devices.tf
├── interfaces.tf
├── cluster_types.tf
├── cluster_groups.tf
├── clusters.tf
├── virtual_machines.tf
├── virtual_interfaces.tf
├── virtual_disks.tf
├── virtual_machine_primary_ips.tf
├── vrfs.tf
├── prefixes.tf
├── ip_addresses.tf
├── vlan_groups.tf
├── vlans.tf
├── tags.tf
├── variables.tf
├── outputs.tf
├── README.md
└── examples/
    └── complete/
        └── main.tf
```

## 📋 Requirements

| Component | Version |
|-----------|---------|
| Terraform | >= 1.5.0 |
| NetBox Terraform Provider | ~> 5.8.0 |
| NetBox | Provider-compatible version |

A running NetBox instance and an API token with the appropriate
permissions are required.

Verify compatibility between the Terraform provider and your
NetBox server version before deployment.

## 🔌 Provider Configuration

Configure the NetBox provider in the consuming root module.

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    netbox = {
      source  = "e-breuninger/netbox"
      version = "~> 5.8.0"
    }
  }
}

variable "netbox_api_token" {
  description = "NetBox API authentication token."
  type        = string
  sensitive   = true
  nullable    = false
}

provider "netbox" {
  server_url = "https://netbox.example.com"
  api_token  = var.netbox_api_token
}
```

Set the API token using an environment variable.

```bash
export TF_VAR_netbox_api_token="your-api-token"
```

Do not commit API tokens to source control.

## 🚀 Basic Usage

```hcl
module "netbox" {
  source = "../../modules/netbox"

  regions = {
    uk = {
      name = "United Kingdom"
      slug = "uk"
    }
  }

  sites = {
    lab = {
      name       = "Infrastructure Lab"
      slug       = "infrastructure-lab"
      region_key = "uk"
    }
  }

  tenants = {
    infrastructure = {
      name = "Infrastructure"
      slug = "infrastructure"
    }
  }

  tags = {
    terraform = {
      name        = "Terraform"
      slug        = "terraform"
      color       = "7b42bc"
      description = "Managed by Terraform"
    }
  }
}
```

## 🖥️ Virtualisation Example

The following example registers a virtualisation cluster,
a virtual machine, its disks, network interface and IP address.

```hcl
module "netbox" {
  source = "../../modules/netbox"

  sites = {
    lab = {
      name = "DevOps Lab"
      slug = "devops-lab"
    }
  }

  cluster_types = {
    proxmox = {
      name = "Proxmox VE"
      slug = "proxmox-ve"
    }
  }

  cluster_groups = {
    infrastructure = {
      name = "Infrastructure"
      slug = "infrastructure"
    }
  }

  clusters = {
    proxmox01 = {
      name              = "PROXMOX-01"
      cluster_type_key  = "proxmox"
      cluster_group_key = "infrastructure"
      site_key          = "lab"
    }
  }

  platforms = {
    ubuntu = {
      name = "Ubuntu 24.04 LTS"
      slug = "ubuntu-2404"
    }
  }

  device_roles = {
    server = {
      name    = "Application Server"
      slug    = "application-server"
      color   = "2196f3"
      vm_role = true
    }
  }

  virtual_machines = {
    teamcity = {
      name            = "LAB-TEAMCITY-01"
      cluster_key     = "proxmox01"
      platform_key    = "ubuntu"
      device_role_key = "server"
      vcpus           = 8
      memory_mb       = 16384
      status          = "active"
      description     = "TeamCity CI/CD server"
    }
  }

  virtual_disks = {
    teamcity_os = {
      name                = "OS"
      virtual_machine_key = "teamcity"
      size_mb             = 51200
    }

    teamcity_data = {
      name                = "Data"
      virtual_machine_key = "teamcity"
      size_mb             = 204800
    }
  }

  virtual_interfaces = {
    teamcity_eth0 = {
      name                = "eth0"
      virtual_machine_key = "teamcity"
      enabled             = true
    }
  }

  ip_addresses = {
    teamcity = {
      address               = "192.168.10.20/24"
      dns_name              = "teamcity.lab.internal"
      virtual_interface_key = "teamcity_eth0"
    }
  }

  virtual_machine_primary_ips = {
    teamcity = {
      virtual_machine_key = "teamcity"
      ip_address_key      = "teamcity"
      ip_address_version  = 4
    }
  }
}
```

> NetBox manages infrastructure inventory and metadata.
> This module does not provision actual virtual machines.
> Use a hypervisor-specific Terraform provider to provision VMs.

## 🌐 IPAM Example

```hcl
module "netbox" {
  source = "../../modules/netbox"

  vlan_groups = {
    lab = {
      name = "Lab Networks"
      slug = "lab-networks"
    }
  }

  vlans = {
    management = {
      name      = "Management"
      vid       = 10
      group_key = "lab"
    }

    servers = {
      name      = "Servers"
      vid       = 20
      group_key = "lab"
    }

    kubernetes = {
      name      = "Kubernetes"
      vid       = 30
      group_key = "lab"
    }
  }

  vrfs = {
    lab = {
      name           = "LAB"
      rd             = "65000:1"
      enforce_unique = true
    }
  }

  prefixes = {
    management = {
      prefix   = "10.10.10.0/24"
      vlan_key = "management"
      vrf_key  = "lab"
    }

    servers = {
      prefix   = "10.10.20.0/24"
      vlan_key = "servers"
      vrf_key  = "lab"
    }

    kubernetes = {
      prefix   = "10.10.30.0/24"
      vlan_key = "kubernetes"
      vrf_key  = "lab"
    }
  }
}
```

## 📥 Inputs

All resource collections are optional and default to an empty map.

Only supply the collections required by your environment.

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| regions | Geographical regions | map(object) | {} | No |
| sites | Infrastructure sites | map(object) | {} | No |
| locations | Physical locations | map(object) | {} | No |
| tenants | Infrastructure tenants | map(object) | {} | No |
| manufacturers | Hardware manufacturers | map(object) | {} | No |
| device_types | Hardware device types | map(object) | {} | No |
| device_roles | Device and VM roles | map(object) | {} | No |
| platforms | Operating system platforms | map(object) | {} | No |
| racks | Equipment racks | map(object) | {} | No |
| devices | Physical devices | map(object) | {} | No |
| interfaces | Physical network interfaces | map(object) | {} | No |
| cluster_types | Virtualisation cluster types | map(object) | {} | No |
| cluster_groups | Virtualisation cluster groups | map(object) | {} | No |
| clusters | Virtualisation clusters | map(object) | {} | No |
| virtual_machines | Virtual machine inventory | map(object) | {} | No |
| virtual_interfaces | Virtual network interfaces | map(object) | {} | No |
| virtual_disks | Virtual machine disks | map(object) | {} | No |
| virtual_machine_primary_ips | VM primary IP assignments | map(object) | {} | No |
| vrfs | Virtual routing instances | map(object) | {} | No |
| prefixes | Network prefixes | map(object) | {} | No |
| ip_addresses | IPv4 and IPv6 addresses | map(object) | {} | No |
| vlan_groups | VLAN groups | map(object) | {} | No |
| vlans | Virtual LANs | map(object) | {} | No |
| tags | Resource classification tags | map(object) | {} | No |

## 📤 Outputs

| Name | Description |
|------|-------------|
| region_ids | Map of region IDs |
| site_ids | Map of site IDs |
| location_ids | Map of location IDs |
| tenant_ids | Map of tenant IDs |
| manufacturer_ids | Map of manufacturer IDs |
| device_type_ids | Map of device type IDs |
| device_role_ids | Map of device role IDs |
| platform_ids | Map of platform IDs |
| rack_ids | Map of rack IDs |
| device_ids | Map of physical device IDs |
| interface_ids | Map of physical interface IDs |
| cluster_type_ids | Map of cluster type IDs |
| cluster_group_ids | Map of cluster group IDs |
| cluster_ids | Map of cluster IDs |
| virtual_machine_ids | Map of virtual machine IDs |
| virtual_machine_names | Map of virtual machine names |
| virtual_interface_ids | Map of virtual interface IDs |
| virtual_disk_ids | Map of virtual disk IDs |
| virtual_machine_primary_ip_ids | Map of primary IP assignment IDs |
| virtual_machine_primary_ips | Map of VM primary IP addresses |
| vrf_ids | Map of VRF IDs |
| prefix_ids | Map of network prefix IDs |
| ip_address_ids | Map of IP address IDs |
| ip_addresses | Map of managed IP addresses |
| vlan_group_ids | Map of VLAN group IDs |
| vlan_ids | Map of VLAN IDs |
| tag_ids | Map of tag IDs |

## 🏗️ Architecture

```mermaid
flowchart TD
    TF[Terraform Module] --> NB[NetBox API]

    NB --> DCIM[DCIM]
    NB --> VIRT[Virtualisation]
    NB --> IPAM[IPAM]
    NB --> ORG[Organisation]

    DCIM --> REG[Regions]
    REG --> SITE[Sites]
    SITE --> LOC[Locations]
    LOC --> RACK[Racks]
    RACK --> DEV[Devices]
    DEV --> INT[Physical Interfaces]

    VIRT --> CT[Cluster Types]
    VIRT --> CG[Cluster Groups]
    CT --> CL[Clusters]
    CG --> CL
    CL --> VM[Virtual Machines]
    VM --> VI[Virtual Interfaces]
    VM --> VD[Virtual Disks]

    IPAM --> VRF[VRFs]
    IPAM --> VG[VLAN Groups]
    VG --> VLAN[VLANs]
    VRF --> PREFIX[Prefixes]
    VLAN --> PREFIX
    PREFIX -. Network Membership .-> IP[IP Addresses]

    INT --> IP
    VI --> IP
    IP --> PRIMARY[Primary IP Assignment]
    VM --> PRIMARY

    ORG --> TENANT[Tenants]
    ORG --> TAG[Tags]
    ORG --> ROLE[Roles]
```

## 🔗 Resource References

Resources reference each other using logical map keys instead of
hard-coded NetBox resource IDs.

For example:

```hcl
sites = {
  london = {
    name = "London"
    slug = "london"
  }
}

clusters = {
  production = {
    name             = "PRODUCTION-01"
    cluster_type_key = "proxmox"
    site_key         = "london"
  }
}
```

Terraform resolves the NetBox resource IDs automatically and builds
the dependency graph.

Logical keys should remain stable throughout the resource lifecycle.

Renaming a logical key changes its Terraform resource address and
may cause replacement unless a state migration or `moved` block
is used.

## ⚙️ Deployment

### Initialise

```bash
terraform init
```

### Format

```bash
terraform fmt -recursive
```

### Validate

```bash
terraform validate
```

### Generate execution plan

```bash
terraform plan -out=tfplan
```

### Apply execution plan

```bash
terraform apply tfplan
```

### Display outputs

```bash
terraform output
```

### Destroy

```bash
terraform destroy
```

> WARNING: Destroying this module removes Terraform-managed
> inventory records from NetBox. Always review the destruction
> plan before proceeding.

## 🔄 Importing Existing Resources

Existing NetBox resources can be brought under Terraform management
using Terraform import.

Example:

```bash
terraform import \
  'module.netbox.netbox_site.this["lab"]' \
  1
```

Importing a virtual machine:

```bash
terraform import \
  'module.netbox.netbox_virtual_machine.this["teamcity"]' \
  42
```

The corresponding resource must also be declared in the module inputs.

Verify the provider-specific import identifier format before importing.

After importing resources, run:

```bash
terraform plan
```

Review any differences before applying changes.

## 🔐 Security

The following security practices are recommended:

- Use dedicated NetBox service accounts.
- Apply least-privilege API permissions.
- Never commit API tokens to Git.
- Store credentials in a secrets management platform.
- Use HTTPS with certificate verification enabled.
- Encrypt Terraform state at rest and in transit.
- Restrict access to Terraform state and plan files.
- Enable remote state locking where supported.
- Review destructive changes before deployment.
- Rotate API credentials periodically.
- Maintain an audit trail of infrastructure changes.
- Avoid storing secrets in NetBox custom fields or configuration context.

### Recommended Secrets Management Platforms

- HashiCorp Vault
- Azure Key Vault
- AWS Secrets Manager
- CyberArk
- Bitwarden Secrets Manager

## 🧪 Testing and Quality Assurance

The following tools can be used to validate the module.

| Tool | Purpose |
|------|---------|
| Terraform Validate | Terraform configuration validation |
| Terraform Test | Module behaviour testing |
| TFLint | Terraform linting |
| Trivy | Infrastructure security scanning |
| Checkov | Infrastructure policy scanning |
| Conftest | OPA-based policy enforcement |
| Mondoo | Security and compliance assessment |
| terraform-docs | Automated documentation generation |
| pre-commit | Local quality gates |
| Gitleaks | Secrets detection |

Terraform native testing requires Terraform 1.6 or later.

### Local Validation

```bash
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
tflint --init
tflint --recursive
trivy config .
checkov -d .
gitleaks detect --source .
```

### Policy Recommendations

- Require valid CIDR notation.
- Prevent invalid VLAN identifiers.
- Require virtual machines to belong to a site or cluster.
- Prevent conflicting IP interface assignments.
- Require valid resource lifecycle statuses.
- Require resource ownership where appropriate.
- Require consistent naming conventions.
- Prevent plaintext credentials.
- Require approved Terraform provider versions.
- Detect overlapping network prefixes where prohibited.
- Prevent unauthorised resource deletion.
- Require mandatory infrastructure classification tags.

Some NetBox-specific policies require custom OPA or Mondoo rules.

## 🔁 CI/CD Integration

The module can be integrated with:

- GitHub Actions
- Azure DevOps
- GitLab CI/CD
- TeamCity
- Jenkins
- Octopus Deploy

Recommended pipeline stages:

```mermaid
flowchart LR
    A[Checkout] --> B[Format]
    B --> C[Validate]
    C --> D[Lint]
    D --> E[Security Scan]
    E --> F[Terraform Plan]
    F --> G[Policy Evaluation]
    G --> H[Manual Approval]
    H --> I[Terraform Apply]
    I --> J[Publish Outputs]
```

Production deployments should require approval before applying
infrastructure changes.

## 🔄 Infrastructure Integration

NetBox can act as a central infrastructure source of truth for
a wider infrastructure automation ecosystem.

```mermaid
flowchart TD
    GIT[Git Repository] --> CI[CI/CD Platform]
    CI --> TF[Terraform]

    TF --> NB[NetBox]
    TF --> PROX[Proxmox]
    TF --> VMWARE[VMware]
    TF --> CLOUD[Cloud Infrastructure]

    PROX -. Inventory Metadata .-> NB
    VMWARE -. Inventory Metadata .-> NB
    CLOUD -. Inventory Metadata .-> NB

    NB --> ANS[Ansible]
    NB --> MON[Monitoring]
    NB --> DNS[DNS Automation]
    NB --> DOC[Infrastructure Documentation]

    VAULT[Secrets Management] --> CI
    VAULT --> TF
```

Integration with other platforms requires separate providers,
inventory plugins or automation workflows.

## 📏 Naming Conventions

Consistent naming conventions are recommended.

| Resource | Example |
|----------|---------|
| Site | LONDON-DC01 |
| Rack | RACK-01 |
| Cluster | PROXMOX-01 |
| Physical Server | PRD-SRV-01 |
| Virtual Machine | LAB-TEAMCITY-01 |
| Network Interface | eth0 |
| VLAN | LAB-MANAGEMENT |
| VRF | LAB |
| Tag | terraform-managed |

Suggested virtual machine naming convention:

```text
<ENVIRONMENT>-<SERVICE>-<INSTANCE>
```

Examples:

```text
LAB-NETBOX-01
LAB-TEAMCITY-01
LAB-VAULT-01
LAB-GRAFANA-01
LAB-PROMETHEUS-01
PRD-KUBERNETES-01
```

## ⚠️ Operational Considerations

- Terraform manages only resources declared in its configuration
  and tracked in its state.
- Existing NetBox resources must be imported before Terraform
  can manage them.
- Manual changes in NetBox may introduce configuration drift.
- Removing resource definitions may result in resource deletion.
- Provider upgrades may introduce breaking schema changes.
- Physical and virtual interface IP assignments are mutually exclusive.
- Individual virtual disks should not conflict with aggregate
  VM disk capacity configuration.
- Avoid multiple Terraform states managing the same NetBox resource.
- Review provider and NetBox API compatibility before upgrading.

## 🗺️ Roadmap

### DCIM

- [x] Regions
- [x] Sites
- [x] Locations
- [x] Racks
- [x] Manufacturers
- [x] Device types
- [x] Device roles
- [x] Platforms
- [x] Devices
- [x] Physical interfaces
- [ ] Rack roles
- [ ] Rack types
- [ ] Cables
- [ ] Power feeds
- [ ] Power panels
- [ ] Device bays
- [ ] Module types
- [ ] Modules
- [ ] Physical device primary IP assignments

### Virtualisation

- [x] Cluster types
- [x] Cluster groups
- [x] Clusters
- [x] Virtual machines
- [x] Virtual interfaces
- [x] Virtual disks
- [x] VM primary IP assignments
- [ ] Virtualisation host membership
- [ ] Automated hypervisor inventory synchronisation

### IPAM

- [x] VRFs
- [x] Prefixes
- [x] IP addresses
- [x] VLAN groups
- [x] VLANs
- [ ] Aggregates
- [ ] Regional Internet Registries
- [ ] IP ranges
- [ ] Autonomous System Numbers
- [ ] Route targets
- [ ] Network services

### Circuits

- [ ] Providers
- [ ] Provider networks
- [ ] Circuit types
- [ ] Circuits
- [ ] Circuit terminations

### Organisation and Extensibility

- [x] Tenants
- [x] Tags
- [ ] Tenant groups
- [ ] Contacts
- [ ] Contact groups
- [ ] Contact roles
- [ ] Custom fields
- [ ] Custom field choice sets
- [ ] Configuration contexts
- [ ] Configuration templates
- [ ] Event rules
- [ ] Webhooks
- [ ] Users
- [ ] User groups
- [ ] Object permissions

### Engineering

- [ ] Terraform native tests
- [ ] Integration tests
- [ ] Automated provider compatibility testing
- [ ] OPA policies
- [ ] Mondoo policies
- [ ] Automated documentation
- [ ] Semantic versioning
- [ ] Automated release management

Roadmap items are subject to Terraform provider support.

## 📚 Documentation

- [NetBox Documentation](https://netbox.readthedocs.io/)
- [NetBox Terraform Provider](https://registry.terraform.io/providers/e-breuninger/netbox/latest/docs)
- [Terraform Documentation](https://developer.hashicorp.com/terraform/docs)
- [Terraform Registry](https://registry.terraform.io/)
- [Open Policy Agent](https://www.openpolicyagent.org/)
- [Mondoo Documentation](https://mondoo.com/docs/)
- [Terraform Docs](https://terraform-docs.io/)

## 🤝 Contributing

1. Create a feature branch.
2. Implement the required changes.
3. Update input variables and outputs.
4. Run formatting and validation checks.
5. Update the documentation.
6. Add or update automated tests.
7. Submit a pull request for review.

All changes should follow the existing resource organisation
and logical key reference conventions.

## 📦 Versioning

This module follows Semantic Versioning where releases are published.

- MAJOR: Breaking changes.
- MINOR: Backwards-compatible functionality.
- PATCH: Backwards-compatible fixes.

## 📄 Licence

Licence to be defined by the repository owner.

---

Built for declarative infrastructure management,
automation and infrastructure governance.

**Terraform | NetBox | DCIM | IPAM | DevOps | Infrastructure as Code**
