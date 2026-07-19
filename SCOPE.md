# SCOPE.md — terraform-aci-fc-domain

## Design intent

This module manages a single Cisco ACI **FC domain** (`aci_fc_domain`, class `fcDomP`, DN `uni/fc-{name}`) —
a fabric-scoped access-policy object that represents a class of Fibre Channel / FCoE connectivity in the
ACI policy model. An FC domain owns no tenant-scoped configuration of its own; its purpose is to bind a
VSAN pool (and, optionally, a VSAN attribute policy and an FCoE VLAN pool) to a name that downstream
access-policy and tenant objects can reference by DN. This module keeps that binding small, identifiable
(the `orchestrator:terraform` annotation is preserved), and inert by default — the domain is unbound to any
pool until deliberately configured.

## In scope

- `aci_fc_domain.this` — the FC domain (single keystone). Includes the metadata tail (`annotation`,
  `name_alias`) and the eight classic (SDKv2) flat relation attributes: the VSAN pool binding and its
  resolved/definitive counterpart, the VSAN attribute policy binding and its resolved/definitive
  counterpart, the FCoE VLAN pool binding and its resolved/definitive counterpart, and the VIP address pool
  and resolved/definitive VXLAN instance pool associations.

## Out of scope / consumed by DN

- The VSAN pool referenced by `vsan_pool_dn` is owned by `terraform-aci-vsan-pool` and consumed here **by DN**.
- The VLAN pool referenced by `vlan_pool_dn` (FCoE encapsulation) is owned by `terraform-aci-vlan-pool` and
  consumed here **by DN**.
- Any VSAN attribute policy referenced by `vsan_attribute_dn`, and any VIP address pool referenced by
  `vip_address_pool_dn`, are owned by their own fabric-provisioning modules and consumed **by DN**.
- Everything that binds *to* this domain — an Attachable Access Entity Profile's domain relation, or an
  application EPG's static/domain binding — is owned by its own module and consumes this domain's `id` (DN)
  by reference. This module does not create those bindings.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `fc_domain` | `object({ name, annotation, name_alias, vsan_pool_dn, vsan_pool_definitive_dn, vsan_attribute_dn, vsan_attribute_definitive_dn, vlan_pool_dn, vlan_pool_definitive_dn, vip_address_pool_dn, vxlan_pool_definitive_dn })` | caller |
| `fc_domain.vsan_pool_dn` | string (DN) | terraform-aci-vsan-pool |
| `fc_domain.vlan_pool_dn` | string (DN) | terraform-aci-vlan-pool |
| `fc_domain.vsan_attribute_dn` | string (DN) | fabric VSAN attribute policy provisioning |
| `fc_domain.vip_address_pool_dn` | string (DN) | fabric VIP address pool provisioning |

The FC domain is a fabric-scoped access-policy object — it takes **no** parent DN (it composes directly
under `uni`, not under a tenant), and it never takes credentials or the APIC URL (those are provider/caller
configuration).

## 🔑 Required APIC Roles & Privileges

- **Create / delete an FC domain:** the `admin` role, or a custom role granted **write** privilege on fabric
  infrastructure/access-policy configuration (the APIC built-in `access-admin` role covers this), scoped to
  the `all` security domain — FC domains are fabric-wide objects, not tenant-scoped.
- **Referenced VSAN pool / VSAN attribute policy / VLAN pool / VIP address pool:** **read** on any object
  targeted by the relation attributes.

## Cisco ACI Prerequisites

- A reachable APIC (`ACI_URL`) whose version is compatible with the `~> 2.20` provider, configured and
  authenticated by the caller (never in this module).
- In production, the provider set with `insecure = false` and proper CA trust.
- Any VSAN pool referenced by `vsan_pool_dn` (and any VSAN attribute policy, VLAN pool, or VIP address pool
  referenced by the other relations) must exist so the provider's DN validation passes.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | FC domain DN (`uni/fc-{name}`) | attachable-access-entity-profile, application-epg — any module binding Fibre Channel connectivity to this domain |
| `name` | FC domain name | composition / audit |
| `vsan_pool_dn` | DN of the bound VSAN pool, or null | audits / downstream reference |
| `vsan_pool_definitive_dn` | Resolved/definitive VSAN namespace association | audits |
| `vsan_attribute_dn` | DN of the bound VSAN attribute policy, or null | audits / downstream reference |
| `vsan_attribute_definitive_dn` | Resolved/definitive VSAN attribute policy association | audits |
| `vlan_pool_dn` | DN of the bound FCoE VLAN pool, or null | audits / downstream reference |
| `vlan_pool_definitive_dn` | Resolved/definitive VLAN namespace association | audits |
| `vip_address_pool_dn` | DN of the bound VIP address pool, or null | audits / downstream reference |
| `vxlan_pool_definitive_dn` | Resolved/definitive VXLAN instance pool association | audits |

## Provider gotchas

- `name` is immutable (force-new) — a change replaces the FC domain and, server-side, breaks every binding
  that references its DN until they are re-pointed.
- `aci_fc_domain` is a **classic (SDKv2) resource** — it has not migrated to the plugin-framework typed
  `relation_to_*` shape. Its pool/attribute bindings are flat string attributes
  (`relation_fc_rs_vsan_ns`, `relation_fc_rs_vsan_ns_def`, `relation_fc_rs_vsan_attr`,
  `relation_fc_rs_vsan_attr_def`, `relation_infra_rs_vlan_ns`, `relation_infra_rs_vlan_ns_def`,
  `relation_infra_rs_vip_addr_ns`, `relation_infra_rs_dom_vxlan_ns_def`), each holding the target object's DN
  directly rather than a nested typed object.
- The resource carries **no `description`, `owner_key`/`owner_tag`, or `annotations`/`tags` list** in the
  live schema — the metadata tail here is limited to `annotation` and `name_alias`. Do not add fields the
  schema does not expose.
- `relation_fc_rs_vsan_ns_def`, `relation_fc_rs_vsan_attr_def`, `relation_infra_rs_vlan_ns_def`, and
  `relation_infra_rs_dom_vxlan_ns_def` are `optional, computed` — the provider normally derives them once
  the corresponding primary relation is set; only override them for specific migration/import scenarios.
- The FCoE VLAN pool relation (`relation_infra_rs_vlan_ns`) is only meaningful for FCoE deployments — a pure
  native Fibre Channel domain typically leaves it `null`.
- `validate_relation_dn` (provider default `true`) fails apply if a relation points at a DN that does not
  exist — fix the missing object rather than disabling validation.
- Password authentication is subject to APIC login-rate thresholds; signature-based (X.509) auth is
  preferred for automation.

## Design decisions

- Per this module suite's standalone-keystone convention, the single resource is `aci_fc_domain.this` and
  the domain `id` (its DN) is emitted first for cross-module wiring.
- Per this suite's secure-by-default convention, the minimal call preserves the `orchestrator:terraform`
  annotation and forces no pool/attribute relation — the domain is inert until deliberately bound.
- Per this suite's type-is-the-contract convention, `name` is length/character validated at plan time, and
  every relation DN input is validated to begin with `uni/` at plan time.
- Per this suite's scope convention, the FC domain takes no parent DN and no provider configuration — it is
  a fabric-root object, and authentication is the caller's concern.
