{{- define "nebari.domain" -}}
{{- required "global.nebari.domain is required" .Values.global.nebari.domain -}}
{{- end -}}

{{- define "nebari.labels" -}}
app.kubernetes.io/part-of: nebari
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{/* The issuer that signs the gateway certificate and the per-app ones. */}}
{{- define "nebari.issuer" -}}
{{- if eq .Values.certificate.type "letsencrypt" -}}letsencrypt-issuer
{{- else if eq .Values.certificate.type "existing" -}}selfsigned-issuer
{{- else -}}nebari-ca-issuer
{{- end -}}
{{- end -}}

{{- define "nebari.gatewayTLSSecret" -}}
{{- if eq .Values.certificate.type "existing" -}}{{ required "certificate.existingSecret.name is required" .Values.certificate.existingSecret.name }}
{{- else -}}nebari-gateway-tls
{{- end -}}
{{- end -}}

{{- define "nebari.keycloakURL" -}}
http://keycloak-keycloakx-http.keycloak.svc.cluster.local:8080{{ .Values.global.nebari.keycloakBasePath }}
{{- end -}}
