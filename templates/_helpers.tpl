{{/*
Expand the name of the chart.
*/}}
{{- define "x-gpu.name" -}}
{{- default ((.Chart).Name) ((.Values).nameOverride) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "x-gpu.fullname" -}}
{{- printf "Debug: ((Values).fullnameOverride)=%s, ((Values).nameOverride)=%s, ((Chart).Name)=%s, ((Release).Name)=%s\n" (($.Values).fullnameOverride) (($.Values).nameOverride) (($.Chart).Name) (($.Release).Name) -}}
{{- if ((.Values).fullnameOverride) }}
{{- ((.Values).fullnameOverride) | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default ((.Chart).Name) ((.Values).nameOverride) | quote }}
{{- if contains $name ((.Release).Name) }}
{{- ((.Release).Name) | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" ((.Release).Name) $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "x-gpu.chart" -}}
{{- printf "%s-%s" ((.Chart).Name) ((.Chart).Version) | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "x-gpu.labels" -}}
helm.sh/chart: {{ include "x-gpu.chart" . }}
{{ include "x-gpu.selectorLabels" . }}
{{- if ((.Chart).AppVersion) }}
app.kubernetes.io/version: {{ ((.Chart).AppVersion) | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ ((.Release).Service) }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "x-gpu.selectorLabels" -}}
app.kubernetes.io/name: {{ include "x-gpu.name" . }}
app.kubernetes.io/instance: {{ ((.Release).Name) }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "x-gpu.serviceAccountName" -}}
{{- if ((.Values.serviceAccount).create) }}
{{- default (include "x-gpu.fullname" .) ((.Values.serviceAccount).name) }}
{{- else }}
{{- default "default" ((.Values.serviceAccount).name) }}
{{- end }}
{{- end }}
