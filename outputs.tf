output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the FC domain — uni/fc-{name}. This is the primary
    cross-module reference: pass it to modules that bind Fibre Channel connectivity
    to this domain (e.g. an Attachable Access Entity Profile's domain relation, or
    an application EPG's static/domain binding).
  EOT
  value       = aci_fc_domain.this.id
}

output "name" {
  description = "The FC domain name (fcDomP.name)."
  value       = aci_fc_domain.this.name
}

output "vsan_pool_dn" {
  description = "DN of the VSAN pool bound to this domain (fcRsVsanNs), or null if unbound."
  value       = aci_fc_domain.this.relation_fc_rs_vsan_ns
}

output "vsan_pool_definitive_dn" {
  description = "Resolved/definitive VSAN namespace association (fcRsVsanNsDef), as computed by the provider."
  value       = aci_fc_domain.this.relation_fc_rs_vsan_ns_def
}

output "vsan_attribute_dn" {
  description = "DN of the VSAN attribute policy bound to this domain (fcRsVsanAttr), or null if unbound."
  value       = aci_fc_domain.this.relation_fc_rs_vsan_attr
}

output "vsan_attribute_definitive_dn" {
  description = "Resolved/definitive VSAN attribute policy association (fcRsVsanAttrDef), as computed by the provider."
  value       = aci_fc_domain.this.relation_fc_rs_vsan_attr_def
}

output "vlan_pool_dn" {
  description = "DN of the VLAN pool bound to this domain (infraRsVlanNs) for FCoE encapsulation, or null if unbound."
  value       = aci_fc_domain.this.relation_infra_rs_vlan_ns
}

output "vlan_pool_definitive_dn" {
  description = "Resolved/definitive VLAN namespace association (infraRsVlanNsDef), as computed by the provider."
  value       = aci_fc_domain.this.relation_infra_rs_vlan_ns_def
}

output "vip_address_pool_dn" {
  description = "DN of the VIP address pool bound to this domain (infraRsVipAddrNs), or null if unbound."
  value       = aci_fc_domain.this.relation_infra_rs_vip_addr_ns
}

output "vxlan_pool_definitive_dn" {
  description = "Resolved/definitive VXLAN instance pool association (infraRsDomVxlanNsDef), as computed by the provider."
  value       = aci_fc_domain.this.relation_infra_rs_dom_vxlan_ns_def
}
