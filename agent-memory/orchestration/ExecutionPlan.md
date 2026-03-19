# Execution Plan — COMPLETED (v11) — ARM + Grafana Dashboard
**trace_id:** `d9e1f3a2-7b4c-4f6e-8a2d-1c3b5e7f9a0d`  
**Date:** 2026-03-19  
**Last updated:** 2026-03-19T09:00:00Z

---

## Environment Summary

| Resource | Name | Region |
|---|---|---|
| Resource Group | `rg-aks-sln-vc-ai-cluster-centus` | centralus |
| AKS Cluster | `aks-sln-vc-ai-cluster-centus` | centralus |
| Node Resource Group | `infra-rec-aks-sln-vc-ai-cluster-centus` | centralus |
| Container Registry | `acrvirtualconciergeaicentralus` | centralus |
| Prometheus DCE | `MSProm-centus-aks-sln-vc-ai-cluster-cen` | centralus |
| Prometheus DCR | `MSProm-centus-aks-sln-vc-ai-cluster-centus` | centralus |
| Azure Monitor Workspace | `amn-sln-vc-ai-cus` | centralus |
| Log Analytics Workspace | `law-sln-vc-ai-cus` (GUID: `6635fa50-369a-4dfd-b95e-38c6bb327da9`) | centralus |
| Grafana | `grafana-vc-ai-cus` v11.6.9 | centralus |
| Kubernetes Version | `1.34.2` | — |
| Network Plugin | `azure` (overlay mode) | — |
| Service Mesh | `Istio asm-1-27` | — |
| Public IP — Egress | `pip-aks-sln-vc-ai-outbound` → `aks-sln-vc-ai-egress-cus.centralus.cloudapp.azure.com` | centralus |
| Public IP — Gateway | `pip-aks-sln-vc-ai-gateway` → `aks-sln-vc-ai-gateway-cus.centralus.cloudapp.azure.com` | centralus |

---

## Grafana Dashboard State

| Property | Value |
|---|---|
| UID | `aks-k8s-pod-logs-v1` |
| Title | `Kubernetes Pod Logs Details (like DataDog)` |
| Version | **17** |
| Datasource | `azure-monitor-oob` (MSI auth) |
| forceUpdateTag | `2026-03-19-v11-timefilter` |
| template.json resources | 31 |

### Dashboard Layout (final)
```
y=0   timeseries  "Log Volume by Level Over Time"    h=8  w=24
y=8   stat ×6     Total Logs / Errors / Warnings / Active Pods / Containers / Namespaces  h=4  w=4
y=12  table       "Log Detail Table — All Filters"   h=16 w=24
y=28  piechart×2  Logs by Namespace + Logs by Level  h=8  w=8
y=28  bargauge    Top Pods by Log Volume              h=8  w=8  x=16
y=36  logs        "Pod Logs — Live Stream"            h=20 w=24
```

### Variables (pre-populated options)
- `namespace`: `aks-istio-ingress`, `aks-istio-system`
- `pod`: 6 pods (istio ingress + istiod)
- `container`: `discovery`, `istio-proxy`
- `loglevel`: `error`, `info`, `unknown`, `warning`

---

## Root Causes Fixed (Grafana)

| Version | Root Cause | Fix |
|---|---|---|
| v7 | KQL column `Namespace` → `PodNamespace` | Updated all queries |
| v8 | Variable `queryType` missing → HTTP 400 | Added `queryType: "Azure Log Analytics"` |
| v9 | Variable endpoint needs GUID not ARM ID | Changed to `workspace: LAW_GUID` |
| v10 | Grafana 11.6.9 never auto-populates `options[]` | Pre-populate array at deploy time via PS script |
| v11 | **All 12 panels used hardcoded `ago(3h)`** — ignoring time picker | Replaced with `$__timeFilter()` macro |

---

## Static IPs + Networking

- **AKS egress**: `pip-aks-sln-vc-ai-outbound` assigned via `networkProfile.loadBalancerProfile.outboundIPs`
- **Gateway API**: `pip-aks-sln-vc-ai-gateway` assigned via K8s service annotation `azure-pip-name`
- **Istio Ingress Gateways**: disabled (`istioInternalIngressGateway: false`, `istioExternalIngressGateway: false`)
- **Kubernetes Gateway API**: GatewayClass `istio`, Gateway `aks-main-gateway` in `gateway-system`, CRDs v1.2.0
- **Network Contributor** role assigned to AKS system identity on both Public IPs

---

## Execution Steps (all completed ✅)

1. ✅ Subscription verified (`2f4d77d2-3144-4ee8-8da6-373b8749275d`)
2. ✅ Resource Group created/verified
3. ✅ ARM template deployed (AKS + ACR + Monitoring + Grafana)
4. ✅ Deployment verified
5. ✅ template.json fixed ($schema, adminGroupObjectIDs, kubernetesVersion, azureMonitorProfile)
6. ✅ parameters.json fixed (issuerURL, all new params)
7. ✅ Managed Identity created (mi-grafana-dashboard-provisioner)
8. ✅ Grafana Admin role assigned to provisioner MI
9. ✅ Dashboard deployed (uid: aks-k8s-pod-logs-v1)
10. ✅ Dashboard v7→v11 — all root causes fixed (see table above)
11. ✅ Static Public IPs added (outbound + gateway)
12. ✅ Gateway API configured (replaces Istio ingress gateways)
13. ✅ All queries fixed with `$__timeFilter()` — **USER CONFIRMED WORKING**

## Selected Agents
- `OrchestratorAgent` — coordinating direct ARM deployment

## Security Mode
- `NOT_APPLICABLE` (infrastructure-as-code ARM deployment, no application code)
