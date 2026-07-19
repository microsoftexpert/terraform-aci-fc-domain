# ── Keystone: the FC domain ──────────────────────────────────────────────────────
# The FC domain (fcDomP) is a fabric-scoped access-policy object; its id is the
# Distinguished Name uni/fc-{name}. It takes no parent DN — it composes directly
# under uni, not under a tenant. `name` is immutable — a change forces a new FC
# domain. The pool/attribute relations are the provider's classic (SDKv2) flat
# relation_* string attributes (not yet migrated to a typed relation_to_* shape).
resource "aci_fc_domain" "this" {
  name = var.fc_domain.name

  annotation = var.fc_domain.annotation
  name_alias = var.fc_domain.name_alias

  # VSAN pool binding (fcRsVsanNs) — the VSAN namespace this domain draws from.
  # null leaves the domain unbound to any VSAN pool.
  relation_fc_rs_vsan_ns = var.fc_domain.vsan_pool_dn

  # Resolved/definitive VSAN namespace association (fcRsVsanNsDef). The provider
  # computes this from relation_fc_rs_vsan_ns in the common case; only set
  # explicitly for advanced migration/import scenarios.
  relation_fc_rs_vsan_ns_def = var.fc_domain.vsan_pool_definitive_dn

  # VSAN attribute policy binding (fcRsVsanAttr) — per-VSAN load-balancing/rewrite
  # attributes applied to this domain.
  relation_fc_rs_vsan_attr = var.fc_domain.vsan_attribute_dn

  # Resolved/definitive VSAN attribute policy association (fcRsVsanAttrDef).
  relation_fc_rs_vsan_attr_def = var.fc_domain.vsan_attribute_definitive_dn

  # VLAN pool binding (infraRsVlanNs) — the FCoE encapsulation namespace, only
  # needed for FCoE deployments.
  relation_infra_rs_vlan_ns = var.fc_domain.vlan_pool_dn

  # Resolved/definitive VLAN namespace association (infraRsVlanNsDef).
  relation_infra_rs_vlan_ns_def = var.fc_domain.vlan_pool_definitive_dn

  # VIP address pool binding (infraRsVipAddrNs) — GOLF / multi-pod scenarios.
  relation_infra_rs_vip_addr_ns = var.fc_domain.vip_address_pool_dn

  # Resolved/definitive VXLAN instance pool association (infraRsDomVxlanNsDef).
  relation_infra_rs_dom_vxlan_ns_def = var.fc_domain.vxlan_pool_definitive_dn
}
