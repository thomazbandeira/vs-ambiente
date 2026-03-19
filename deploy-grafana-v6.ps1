# =============================================================================
# Deploy DataDog-like Kubernetes Pod Logs Dashboard to Azure Managed Grafana
# v6 — allValue=".*" + matches regex + refresh on page-load + multi-select
# =============================================================================

$grafanaUrl = "https://grafana-vc-ai-cus-a5fqbqahaxbvfef2.cus.grafana.azure.com"
$sub        = "2f4d77d2-3144-4ee8-8da6-373b8749275d"
$rg         = "rg-aks-sln-vc-ai-cluster-centus"
$lawName    = "law-sln-vc-ai-cus"
$lawArmId   = "/subscriptions/$sub/resourceGroups/$rg/providers/Microsoft.OperationalInsights/workspaces/$lawName"

Write-Host "--- Acquiring Grafana token..."
$token   = (az account get-access-token --resource "ce34e7e5-485f-4d76-964f-b3d2b16d1e4f" --query accessToken -o tsv)
$headers = @{ Authorization = "Bearer $token"; "Content-Type" = "application/json; charset=utf-8" }

Write-Host "--- Building dashboard JSON (v6 — DataDog-like)..."

# Single-quoted here-string: PowerShell will NOT expand ${...} Grafana variables
$dashJson = @'
{
  "dashboard": {
    "uid": "aks-k8s-pod-logs-v1",
    "title": "Kubernetes Pod Logs — AKS VirtualConcierge",
    "tags": ["aks","kubernetes","logs","container-insights"],
    "schemaVersion": 38,
    "version": 0,
    "refresh": "30s",
    "time": { "from": "now-3h", "to": "now" },
    "timepicker": { "refresh_intervals": ["10s","30s","1m","5m","15m","30m"] },
    "timezone": "browser",
    "graphTooltip": 1,
    "annotations": { "list": [] },
    "links": [],
    "templating": {
      "list": [
        {
          "name": "namespace",
          "label": "Namespace",
          "description": "Kubernetes namespace — auto-refreshes on every page open",
          "type": "query",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "includeAll": true,
          "allValue": ".*",
          "multi": false,
          "refresh": 1,
          "sort": 1,
          "hide": 0,
          "current": {},
          "options": [],
          "query": {
            "rawMode": true,
            "rawQuery": true,
            "azureLogAnalytics": {
              "query": "ContainerLogV2 | where TimeGenerated >= ago(6h) | summarize by Namespace | sort by Namespace asc",
              "resources": ["__LAW__"],
              "resultFormat": "table"
            }
          }
        },
        {
          "name": "pod",
          "label": "Pod",
          "description": "Pod name — multi-select, filtered by Namespace, auto-refreshes on open",
          "type": "query",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "includeAll": true,
          "allValue": ".*",
          "multi": true,
          "refresh": 1,
          "sort": 1,
          "hide": 0,
          "current": {},
          "options": [],
          "query": {
            "rawMode": true,
            "rawQuery": true,
            "azureLogAnalytics": {
              "query": "ContainerLogV2 | where TimeGenerated >= ago(6h) | where Namespace matches regex \"^(${namespace:regex})$\" | summarize by PodName | sort by PodName asc",
              "resources": ["__LAW__"],
              "resultFormat": "table"
            }
          }
        },
        {
          "name": "container",
          "label": "Container",
          "description": "Container name — filtered by Pod selection, auto-refreshes on open",
          "type": "query",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "includeAll": true,
          "allValue": ".*",
          "multi": false,
          "refresh": 1,
          "sort": 1,
          "hide": 0,
          "current": {},
          "options": [],
          "query": {
            "rawMode": true,
            "rawQuery": true,
            "azureLogAnalytics": {
              "query": "ContainerLogV2 | where TimeGenerated >= ago(6h) | where Namespace matches regex \"^(${namespace:regex})$\" | where PodName matches regex \"^(${pod:regex})$\" | summarize by ContainerName | sort by ContainerName asc",
              "resources": ["__LAW__"],
              "resultFormat": "table"
            }
          }
        },
        {
          "name": "loglevel",
          "label": "Log Level",
          "description": "Severity — dynamic from real data, multi-select, auto-refreshes on open",
          "type": "query",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "includeAll": true,
          "allValue": ".*",
          "multi": true,
          "refresh": 1,
          "sort": 1,
          "hide": 0,
          "current": {},
          "options": [],
          "query": {
            "rawMode": true,
            "rawQuery": true,
            "azureLogAnalytics": {
              "query": "ContainerLogV2 | where TimeGenerated >= ago(6h) | where isnotempty(LogLevel) | summarize by LogLevel | sort by LogLevel asc",
              "resources": ["__LAW__"],
              "resultFormat": "table"
            }
          }
        },
        {
          "name": "search",
          "label": "Search",
          "description": "Free-text search inside LogMessage",
          "type": "textbox",
          "hide": 0,
          "current": { "value": "" },
          "query": "",
          "options": []
        }
      ]
    },
    "panels": [
      {
        "id": 1,
        "type": "stat",
        "title": "Total Logs (3h)",
        "gridPos": { "h": 4, "w": 4, "x": 0, "y": 0 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false },
          "orientation": "auto", "textMode": "auto", "colorMode": "background", "graphMode": "none", "justifyMode": "auto"
        },
        "fieldConfig": {
          "defaults": {
            "color": { "mode": "thresholds" },
            "thresholds": { "mode": "absolute", "steps": [{"color":"green","value":null},{"color":"yellow","value":5000},{"color":"orange","value":20000}] },
            "mappings": []
          },
          "overrides": []
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(3h) | where Namespace matches regex \"^(${namespace:regex})$\" | where PodName matches regex \"^(${pod:regex})$\" | count"
          }
        }]
      },
      {
        "id": 2,
        "type": "stat",
        "title": "Errors (3h)",
        "gridPos": { "h": 4, "w": 4, "x": 4, "y": 0 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false },
          "colorMode": "background", "graphMode": "none", "justifyMode": "auto"
        },
        "fieldConfig": {
          "defaults": {
            "color": { "mode": "thresholds" },
            "thresholds": { "mode": "absolute", "steps": [{"color":"green","value":null},{"color":"orange","value":1},{"color":"red","value":10}] }
          },
          "overrides": []
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(3h) | where Namespace matches regex \"^(${namespace:regex})$\" | where LogLevel in~ (\"Error\",\"Critical\",\"Fatal\") | count"
          }
        }]
      },
      {
        "id": 3,
        "type": "stat",
        "title": "Warnings (3h)",
        "gridPos": { "h": 4, "w": 4, "x": 8, "y": 0 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false },
          "colorMode": "background", "graphMode": "none", "justifyMode": "auto"
        },
        "fieldConfig": {
          "defaults": {
            "color": { "mode": "thresholds" },
            "thresholds": { "mode": "absolute", "steps": [{"color":"green","value":null},{"color":"yellow","value":1},{"color":"orange","value":50}] }
          },
          "overrides": []
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(3h) | where Namespace matches regex \"^(${namespace:regex})$\" | where LogLevel in~ (\"Warning\",\"Warn\") | count"
          }
        }]
      },
      {
        "id": 4,
        "type": "stat",
        "title": "Active Pods",
        "gridPos": { "h": 4, "w": 4, "x": 12, "y": 0 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false },
          "colorMode": "background", "graphMode": "none", "justifyMode": "auto"
        },
        "fieldConfig": {
          "defaults": {
            "color": { "mode": "fixed", "fixedColor": "blue" },
            "thresholds": { "mode": "absolute", "steps": [{"color":"blue","value":null}] }
          },
          "overrides": []
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(1h) | where Namespace matches regex \"^(${namespace:regex})$\" | summarize dcount(PodName)"
          }
        }]
      },
      {
        "id": 5,
        "type": "stat",
        "title": "Active Containers",
        "gridPos": { "h": 4, "w": 4, "x": 16, "y": 0 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false },
          "colorMode": "background", "graphMode": "none", "justifyMode": "auto"
        },
        "fieldConfig": {
          "defaults": {
            "color": { "mode": "fixed", "fixedColor": "purple" },
            "thresholds": { "mode": "absolute", "steps": [{"color":"purple","value":null}] }
          },
          "overrides": []
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(1h) | where Namespace matches regex \"^(${namespace:regex})$\" | summarize dcount(ContainerName)"
          }
        }]
      },
      {
        "id": 6,
        "type": "stat",
        "title": "Active Namespaces",
        "gridPos": { "h": 4, "w": 4, "x": 20, "y": 0 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "reduceOptions": { "calcs": ["lastNotNull"], "fields": "", "values": false },
          "colorMode": "background", "graphMode": "none", "justifyMode": "auto"
        },
        "fieldConfig": {
          "defaults": {
            "color": { "mode": "fixed", "fixedColor": "dark-green" },
            "thresholds": { "mode": "absolute", "steps": [{"color":"dark-green","value":null}] }
          },
          "overrides": []
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(1h) | summarize dcount(Namespace)"
          }
        }]
      },
      {
        "id": 7,
        "type": "timeseries",
        "title": "Log Volume Over Time (stacked by Log Level)",
        "gridPos": { "h": 8, "w": 24, "x": 0, "y": 4 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "tooltip": { "mode": "multi", "sort": "desc" },
          "legend": { "displayMode": "table", "placement": "bottom", "calcs": ["sum","max"] }
        },
        "fieldConfig": {
          "defaults": {
            "custom": { "lineWidth": 1, "fillOpacity": 25, "stacking": { "mode": "normal", "group": "A" }, "showPoints": "never" },
            "color": { "mode": "palette-classic" }
          },
          "overrides": [
            { "matcher": { "id": "byName", "options": "Error" },    "properties": [{ "id": "color", "value": { "fixedColor": "red",    "mode": "fixed" } }] },
            { "matcher": { "id": "byName", "options": "Critical" }, "properties": [{ "id": "color", "value": { "fixedColor": "dark-red","mode": "fixed" } }] },
            { "matcher": { "id": "byName", "options": "Warning" },  "properties": [{ "id": "color", "value": { "fixedColor": "orange", "mode": "fixed" } }] },
            { "matcher": { "id": "byName", "options": "Info" },     "properties": [{ "id": "color", "value": { "fixedColor": "green",  "mode": "fixed" } }] }
          ]
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "time_series",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(3h) | where Namespace matches regex \"^(${namespace:regex})$\" | where PodName matches regex \"^(${pod:regex})$\" | where ContainerName matches regex \"^(${container:regex})$\" | where LogLevel matches regex \"^(${loglevel:regex})$\" | where \"${search}\" == \"\" or LogMessage has \"${search}\" | summarize count() by bin(TimeGenerated, 1m), LogLevel | order by TimeGenerated asc"
          }
        }]
      },
      {
        "id": 8,
        "type": "logs",
        "title": "Pod Logs — Live Stream",
        "description": "Real-time log stream. Click any line to expand full details. All filters applied.",
        "gridPos": { "h": 18, "w": 24, "x": 0, "y": 12 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "dedupStrategy": "none",
          "enableLogDetails": true,
          "prettifyLogMessage": false,
          "showLabels": true,
          "showTime": true,
          "sortOrder": "Descending",
          "wrapLogMessage": true
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "logs",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(3h) | where Namespace matches regex \"^(${namespace:regex})$\" | where PodName matches regex \"^(${pod:regex})$\" | where ContainerName matches regex \"^(${container:regex})$\" | where LogLevel matches regex \"^(${loglevel:regex})$\" | where \"${search}\" == \"\" or LogMessage has \"${search}\" | project TimeGenerated, Namespace, PodName, ContainerName, LogLevel, LogMessage | sort by TimeGenerated desc | take 1000"
          }
        }]
      },
      {
        "id": 9,
        "type": "piechart",
        "title": "Logs by Namespace",
        "gridPos": { "h": 8, "w": 8, "x": 0, "y": 30 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "pieType": "pie",
          "displayLabels": ["name","percent"],
          "legend": { "displayMode": "table", "placement": "right", "values": ["value","percent"] }
        },
        "fieldConfig": { "defaults": { "color": { "mode": "palette-classic" } }, "overrides": [] },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(3h) | summarize TotalLogs=count() by Namespace | sort by TotalLogs desc | take 10"
          }
        }]
      },
      {
        "id": 10,
        "type": "piechart",
        "title": "Logs by Level",
        "gridPos": { "h": 8, "w": 8, "x": 8, "y": 30 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "pieType": "donut",
          "displayLabels": ["name","percent"],
          "legend": { "displayMode": "table", "placement": "right", "values": ["value","percent"] }
        },
        "fieldConfig": {
          "defaults": { "color": { "mode": "palette-classic" } },
          "overrides": [
            { "matcher": { "id": "byName", "options": "Error" },    "properties": [{ "id": "color", "value": { "fixedColor": "red",    "mode": "fixed" } }] },
            { "matcher": { "id": "byName", "options": "Critical" }, "properties": [{ "id": "color", "value": { "fixedColor": "dark-red","mode": "fixed" } }] },
            { "matcher": { "id": "byName", "options": "Warning" },  "properties": [{ "id": "color", "value": { "fixedColor": "orange", "mode": "fixed" } }] },
            { "matcher": { "id": "byName", "options": "Info" },     "properties": [{ "id": "color", "value": { "fixedColor": "green",  "mode": "fixed" } }] }
          ]
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(3h) | where Namespace matches regex \"^(${namespace:regex})$\" | summarize TotalLogs=count() by LogLevel | sort by TotalLogs desc"
          }
        }]
      },
      {
        "id": 11,
        "type": "bargauge",
        "title": "Top Pods by Log Volume",
        "gridPos": { "h": 8, "w": 8, "x": 16, "y": 30 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "orientation": "horizontal",
          "reduceOptions": { "calcs": ["lastNotNull"], "fields": "TotalLogs", "values": false },
          "displayMode": "gradient",
          "showUnfilled": true
        },
        "fieldConfig": { "defaults": { "color": { "mode": "palette-classic" } }, "overrides": [] },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(3h) | where Namespace matches regex \"^(${namespace:regex})$\" | summarize TotalLogs=count() by PodName | sort by TotalLogs desc | take 10"
          }
        }]
      },
      {
        "id": 12,
        "type": "table",
        "title": "Log Detail Table — All Filters (last 1000 lines)",
        "description": "Full log table with all active filters. Sortable and searchable.",
        "gridPos": { "h": 14, "w": 24, "x": 0, "y": 38 },
        "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
        "options": {
          "sortBy": [{ "displayName": "TimeGenerated", "desc": true }],
          "footer": { "show": false }
        },
        "fieldConfig": {
          "defaults": { "custom": { "align": "auto", "inspect": true } },
          "overrides": [
            { "matcher": { "id": "byName", "options": "TimeGenerated" },  "properties": [{ "id": "custom.width", "value": 190 }, { "id": "displayName", "value": "Time" }] },
            { "matcher": { "id": "byName", "options": "Namespace" },      "properties": [{ "id": "custom.width", "value": 120 }] },
            { "matcher": { "id": "byName", "options": "PodName" },        "properties": [{ "id": "custom.width", "value": 200 }] },
            { "matcher": { "id": "byName", "options": "ContainerName" },  "properties": [{ "id": "custom.width", "value": 160 }] },
            { "matcher": { "id": "byName", "options": "LogLevel" },       "properties": [{ "id": "custom.width", "value": 80  }] },
            { "matcher": { "id": "byName", "options": "LogMessage" },     "properties": [{ "id": "custom.width", "value": 700 }, { "id": "custom.wrap", "value": true }] }
          ]
        },
        "targets": [{
          "refId": "A",
          "queryType": "Azure Log Analytics",
          "datasource": { "type": "grafana-azure-monitor-datasource", "uid": "azure-monitor-oob" },
          "azureLogAnalytics": {
            "resources": ["__LAW__"],
            "resultFormat": "table",
            "query": "ContainerLogV2 | where TimeGenerated >= ago(3h) | where Namespace matches regex \"^(${namespace:regex})$\" | where PodName matches regex \"^(${pod:regex})$\" | where ContainerName matches regex \"^(${container:regex})$\" | where LogLevel matches regex \"^(${loglevel:regex})$\" | where \"${search}\" == \"\" or LogMessage has \"${search}\" | project TimeGenerated, Namespace, PodName, ContainerName, LogLevel, LogMessage | sort by TimeGenerated desc | take 1000"
          }
        }]
      }
    ]
  },
  "overwrite": true,
  "folderId": 0,
  "message": "v6 — DataDog-like: allValue=.* matches regex, refresh=1 on page-load, multi-select pod+level, logs panel + auto-complete vars"
}
'@

# Replace LAW placeholder with actual ARM ID
$dashJson = $dashJson -replace '"__LAW__"', ('"' + $lawArmId + '"')

Write-Host "--- Deploying to Grafana..."
$bodyBytes = [System.Text.Encoding]::UTF8.GetBytes($dashJson)
$r = Invoke-RestMethod -Uri "$grafanaUrl/api/dashboards/db" -Method POST -Headers $headers -Body $bodyBytes
Write-Host "STATUS  = $($r.status)"
Write-Host "VERSION = $($r.version)"
Write-Host "URL     = $grafanaUrl$($r.url)"

Write-Host ""
Write-Host "--- Verifying variables saved..."
$db   = Invoke-RestMethod -Uri "$grafanaUrl/api/dashboards/uid/aks-k8s-pod-logs-v1" -Headers (@{ Authorization = "Bearer $token" })
$vars = $db.dashboard.templating.list
$vars | Select-Object name, type, @{n="allValue";e={$_.allValue}}, includeAll, multi, @{n="refresh";e={$_.refresh}} | Format-Table -AutoSize

Write-Host ""
Write-Host "--- Checking datasource config..."
$ds = Invoke-RestMethod -Uri "$grafanaUrl/api/datasources/uid/azure-monitor-oob" -Headers (@{ Authorization = "Bearer $token" })
Write-Host "Datasource: $($ds.name) | subscriptionId=$($ds.jsonData.subscriptionId)"
Write-Host "logAnalyticsDefaultWorkspace=$($ds.jsonData.logAnalyticsDefaultWorkspace)"

Write-Host ""
Write-Host "=== DONE. Open the dashboard at: $grafanaUrl$($r.url) ==="
