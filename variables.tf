variable "fc_domain" {
  description = <<-EOT
    The ACI FC domain to manage (resource aci_fc_domain, class fcDomP, DN uni/fc-{name}).

    An FC domain is a fabric-scoped access-policy object that represents a class of
    Fibre Channel / FCoE connectivity in the ACI policy model. It carries no tenant
    scope of its own — it is bound to a VSAN pool (and, optionally, a VSAN attribute
    policy and a VLAN pool for FCoE encapsulation) and, from the consuming side, to
    an Attachable Access Entity Profile (AAEP) and, ultimately, to application EPGs
    that need Fibre Channel connectivity. The minimal call (only `name`) produces
    the safe object: the Terraform orchestrator annotation is preserved and no pool
    relation is forced, so the domain is inert until deliberately bound.

    object({
      name        = string                                     # REQUIRED. FC domain name; immutable — a change forces replacement. 1-64 chars.
      annotation  = optional(string, "orchestrator:terraform") # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias  = optional(string, null)                     # Display alias shown in the APIC GUI.

      vsan_pool_dn = optional(string, null) # DN of a VSAN pool (fvnsVsanInstP, e.g. module.vsan_pool.id) bound as this domain's VSAN namespace (fcRsVsanNs). null leaves the domain unbound to any VSAN pool.

      vsan_pool_definitive_dn = optional(string, null) # DN of the resolved/definitive VSAN namespace association (fcRsVsanNsDef, fvnsAVsanInstP). The provider normally computes this from vsan_pool_dn; set it explicitly only when working around a specific migration/import scenario.

      vsan_attribute_dn = optional(string, null) # DN of a VSAN attribute policy (fcVsanAttrP, fcRsVsanAttr) that sets per-VSAN load-balancing/rewrite attributes for this domain. null applies no VSAN attribute policy.

      vsan_attribute_definitive_dn = optional(string, null) # DN of the resolved/definitive VSAN attribute policy association (fcRsVsanAttrDef, fcVsanAttrP). Provider-computed in the common case; exposed for advanced migration/import scenarios.

      vlan_pool_dn = optional(string, null) # DN of a VLAN pool (fvnsVlanInstP, infraRsVlanNs) bound as this domain's FCoE encapsulation namespace. Only needed for FCoE deployments; null leaves the domain unbound to any VLAN pool.

      vlan_pool_definitive_dn = optional(string, null) # DN of the resolved/definitive VLAN namespace association (infraRsVlanNsDef, fvnsAInstP). Provider-computed in the common case; exposed for advanced migration/import scenarios.

      vip_address_pool_dn = optional(string, null) # DN of a VIP address pool (fvnsAddrInst, infraRsVipAddrNs) used in GOLF / multi-pod endpoint-tracking scenarios. Rarely needed for a conventional FC domain.

      vxlan_pool_definitive_dn = optional(string, null) # DN of the resolved/definitive VXLAN instance pool association (infraRsDomVxlanNsDef, fvnsAInstP). Provider-computed in the common case; exposed for advanced remote-leaf / multi-site scenarios.
    })
  EOT

  type = object({
    name       = string
    annotation = optional(string, "orchestrator:terraform")
    name_alias = optional(string, null)

    vsan_pool_dn = optional(string, null)

    vsan_pool_definitive_dn = optional(string, null)

    vsan_attribute_dn = optional(string, null)

    vsan_attribute_definitive_dn = optional(string, null)

    vlan_pool_dn = optional(string, null)

    vlan_pool_definitive_dn = optional(string, null)

    vip_address_pool_dn = optional(string, null)

    vxlan_pool_definitive_dn = optional(string, null)
  })

  validation {
    condition     = length(var.fc_domain.name) >= 1 && length(var.fc_domain.name) <= 64
    error_message = "fc_domain.name must be 1-64 characters (the ACI managed-object name limit)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.fc_domain.name))
    error_message = "fc_domain.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }

  validation {
    condition     = var.fc_domain.vsan_pool_dn == null || can(regex("^uni/", var.fc_domain.vsan_pool_dn))
    error_message = "fc_domain.vsan_pool_dn must be a Distinguished Name beginning with \"uni/\" (e.g. uni/infra/vsanns-[pool]-static)."
  }

  validation {
    condition     = var.fc_domain.vsan_pool_definitive_dn == null || can(regex("^uni/", var.fc_domain.vsan_pool_definitive_dn))
    error_message = "fc_domain.vsan_pool_definitive_dn must be a Distinguished Name beginning with \"uni/\"."
  }

  validation {
    condition     = var.fc_domain.vsan_attribute_dn == null || can(regex("^uni/", var.fc_domain.vsan_attribute_dn))
    error_message = "fc_domain.vsan_attribute_dn must be a Distinguished Name beginning with \"uni/\" (e.g. uni/infra/vsanattrp-[policy])."
  }

  validation {
    condition     = var.fc_domain.vsan_attribute_definitive_dn == null || can(regex("^uni/", var.fc_domain.vsan_attribute_definitive_dn))
    error_message = "fc_domain.vsan_attribute_definitive_dn must be a Distinguished Name beginning with \"uni/\"."
  }

  validation {
    condition     = var.fc_domain.vlan_pool_dn == null || can(regex("^uni/", var.fc_domain.vlan_pool_dn))
    error_message = "fc_domain.vlan_pool_dn must be a Distinguished Name beginning with \"uni/\" (e.g. uni/infra/vlanns-[pool]-static)."
  }

  validation {
    condition     = var.fc_domain.vlan_pool_definitive_dn == null || can(regex("^uni/", var.fc_domain.vlan_pool_definitive_dn))
    error_message = "fc_domain.vlan_pool_definitive_dn must be a Distinguished Name beginning with \"uni/\"."
  }

  validation {
    condition     = var.fc_domain.vip_address_pool_dn == null || can(regex("^uni/", var.fc_domain.vip_address_pool_dn))
    error_message = "fc_domain.vip_address_pool_dn must be a Distinguished Name beginning with \"uni/\" (e.g. uni/infra/addrinst-[pool])."
  }

  validation {
    condition     = var.fc_domain.vxlan_pool_definitive_dn == null || can(regex("^uni/", var.fc_domain.vxlan_pool_definitive_dn))
    error_message = "fc_domain.vxlan_pool_definitive_dn must be a Distinguished Name beginning with \"uni/\"."
  }
}
