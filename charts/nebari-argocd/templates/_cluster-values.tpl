{{- /*
The values each chart gets from the cluster Secret. These are templates for the
ApplicationSet controller, not for Helm, so they are written as raw strings.
Each one reads the Secret's annotations from $a and defines $cluster.
*/ -}}

{{- define "nebari-argocd.cluster.nebari-base" -}}
{{`{{- $cluster := dict }}`}}
{{- end }}

{{- define "nebari-argocd.cluster.nebari-controllers" -}}
{{`{{- $domain := index $a "nebari.dev/domain" }}`}}
{{`{{- $cluster := dict "nebari-operator" (dict "manager" (dict "envOverrides" (dict "KEYCLOAK_EXTERNAL_URL" (printf "https://keycloak.%s" $domain)))) }}`}}
{{- end }}

{{- define "nebari-argocd.cluster.nebari" -}}
{{`{{- $domain := index $a "nebari.dev/domain" }}`}}
{{`{{- $keycloak := printf "https://keycloak.%s" $domain }}`}}
{{`{{- $global := dict "nebari" (dict "domain" $domain "httpsPort" (index $a "nebari.dev/https-port" | default "443" | int)) }}`}}
{{`{{- $gateway := dict "hostPorts" (dict "enabled" (eq (index $a "nebari.dev/gateway-host-ports" | default "false") "true")) "annotations" (index $a "nebari.dev/load-balancer-annotations" | default "{}" | fromJson) }}`}}
{{`{{- $storage := dict "class" (index $a "nebari.dev/storage-class" | default "") }}`}}
{{`{{- $landing := dict "httpRoute" (dict "hostname" $domain) "frontend" (dict "keycloak" (dict "url" $keycloak) "oauth2Proxy" (dict "oidcIssuerUrl" (printf "%s/realms/nebari" $keycloak))) "webapi" (dict "keycloak" (dict "issuerUrl" $keycloak)) }}`}}
{{`{{- $cluster := dict "global" $global "gateway" $gateway "storage" $storage "nebari-landing" $landing }}`}}
{{- end }}

{{- define "nebari-argocd.cluster.nebari-argocd-ui" -}}
{{`{{- $cluster := dict "hostname" (printf "argocd.%s" (index $a "nebari.dev/domain")) }}`}}
{{- end }}
