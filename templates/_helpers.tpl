{{/* ---------------------------------------------------------------------------------------------
Names and labels
--------------------------------------------------------------------------------------------- */}}

{{- define "xgpu.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "xgpu.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/* Name of one component: (dict "ctx" $ "component" "backend") */}}
{{- define "xgpu.componentName" -}}
{{- printf "%s-%s" (include "xgpu.fullname" .ctx) .component | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "xgpu.selectorLabels" -}}
app.kubernetes.io/name: {{ include "xgpu.name" .ctx }}
app.kubernetes.io/instance: {{ .ctx.Release.Name }}
app.kubernetes.io/component: {{ .component }}
{{- end -}}

{{- define "xgpu.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .ctx.Chart.Name .ctx.Chart.Version | replace "+" "_" }}
{{ include "xgpu.selectorLabels" . }}
app.kubernetes.io/version: {{ .ctx.Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .ctx.Release.Service }}
{{- end -}}

{{- define "xgpu.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
{{- default (include "xgpu.fullname" .) .Values.serviceAccount.name -}}
{{- else -}}
{{- default "default" .Values.serviceAccount.name -}}
{{- end -}}
{{- end -}}

{{/* image reference: (dict "ctx" $ "component" "backend") */}}
{{- define "xgpu.image" -}}
{{- $image := index .ctx.Values.images .component -}}
{{- printf "%s:%s" $image.repository (default .ctx.Chart.AppVersion $image.tag) -}}
{{- end -}}

{{- define "xgpu.secretName" -}}
{{- default (printf "%s-secrets" (include "xgpu.fullname" .)) .Values.secrets.existingSecret -}}
{{- end -}}

{{/* ---------------------------------------------------------------------------------------------
Connection settings: in-cluster dependency when enabled, otherwise external.*
--------------------------------------------------------------------------------------------- */}}

{{- define "xgpu.postgresql.host" -}}
{{- if .Values.postgresql.enabled -}}
{{- printf "%s:%v" (include "xgpu.componentName" (dict "ctx" . "component" "postgresql")) .Values.postgresql.port -}}
{{- else -}}
{{- required "external.postgresql.host is required when postgresql.enabled=false" .Values.external.postgresql.host -}}
{{- end -}}
{{- end -}}

{{- define "xgpu.redis.url" -}}
{{- if .Values.redis.enabled -}}
{{- printf "redis://%s:%v/0" (include "xgpu.componentName" (dict "ctx" . "component" "redis")) .Values.redis.port -}}
{{- else -}}
{{- required "external.redis.url is required when redis.enabled=false" .Values.external.redis.url -}}
{{- end -}}
{{- end -}}

{{/* Presigned URLs carry this host, so with an in-cluster MinIO exposed by an Ingress the backend
signs for the public host. */}}
{{- define "xgpu.minio.endpoint" -}}
{{- if and .Values.minio.enabled .Values.ingress.minio.enabled -}}
{{- .Values.ingress.minio.host -}}
{{- else if .Values.minio.enabled -}}
{{- printf "%s:%v" (include "xgpu.componentName" (dict "ctx" . "component" "minio")) .Values.minio.port -}}
{{- else -}}
{{- required "external.minio.endpoint is required when minio.enabled=false" .Values.external.minio.endpoint -}}
{{- end -}}
{{- end -}}

{{- define "xgpu.minio.secure" -}}
{{- if and .Values.minio.enabled .Values.ingress.minio.enabled -}}
{{- ternary "true" "false" (not (empty .Values.ingress.minio.tlsSecretName)) -}}
{{- else if .Values.minio.enabled -}}
false
{{- else -}}
{{- .Values.external.minio.secure | toString -}}
{{- end -}}
{{- end -}}

{{/* ---------------------------------------------------------------------------------------------
Pod building blocks shared by every workload
--------------------------------------------------------------------------------------------- */}}

{{/* scheduling knobs of one component: (dict "values" .Values.backend) */}}
{{- define "xgpu.podPlacement" -}}
{{- with .values.nodeSelector }}
nodeSelector: {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .values.tolerations }}
tolerations: {{- toYaml . | nindent 2 }}
{{- end }}
{{- with .values.affinity }}
affinity: {{- toYaml . | nindent 2 }}
{{- end }}
{{- end -}}

{{- define "xgpu.imagePullSecrets" -}}
{{- with .Values.imagePullSecrets }}
imagePullSecrets: {{- toYaml . | nindent 2 }}
{{- end }}
{{- end -}}
