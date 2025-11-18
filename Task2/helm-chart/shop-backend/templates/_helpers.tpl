{{/*
Expand the name of the chart.
Returns: The chart name or nameOverride from values, truncated to 63 chars
Usage: Used as a base name component in resource names
Example: "shop-backend"
*/}}
{{- define "shop-backend.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
Returns: A complete resource name combining release name and chart name
Truncation: 63 chars max (DNS naming spec requirement for Kubernetes)
Logic:
  - If fullnameOverride is set, use it
  - If release name already contains chart name, use release name only
  - Otherwise, combine as "release-name-chart-name"
Usage: Primary naming function for all Kubernetes resources
Example: "my-release-shop-backend"
*/}}
{{- define "shop-backend.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
Returns: Chart name and version in label-safe format
Processing: Replaces "+" with "_" (labels can't contain "+")
Usage: Applied to helm.sh/chart label on all resources
Example: "shop-backend-0.1.0"
*/}}
{{- define "shop-backend.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels applied to all resources.
Returns: Standard set of Kubernetes recommended labels
Includes:
  - helm.sh/chart: Chart name and version
  - app.kubernetes.io/name: Application name
  - app.kubernetes.io/instance: Release instance name
  - app.kubernetes.io/version: Application version (if set)
  - app.kubernetes.io/managed-by: Helm
  - Any custom labels from .Values.labels
Usage: Include in metadata.labels of all resources for consistency
*/}}
{{- define "shop-backend.labels" -}}
helm.sh/chart: {{ include "shop-backend.chart" . }}
{{ include "shop-backend.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- with .Values.labels }}
{{ toYaml . }}
{{- end }}
{{- end }}

{{/*
Selector labels used to identify pods belonging to this release.
Returns: Minimal label set for pod selection
Labels:
  - app.kubernetes.io/name: Application name
  - app.kubernetes.io/instance: Release instance name
Usage: Applied to:
  - Deployment spec.selector.matchLabels
  - Pod template metadata.labels
  - Service spec.selector
Important: These labels MUST match between Deployment and Pods for selection to work
*/}}
{{- define "shop-backend.selectorLabels" -}}
app.kubernetes.io/name: {{ include "shop-backend.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use.
Returns: ServiceAccount name for pod identity
Logic:
  - If serviceAccount.create=true: Use custom name or default to fullname
  - If serviceAccount.create=false: Use custom name or "default"
Usage: Referenced in Deployment spec.serviceAccountName
Example: "my-release-shop-backend" or "default"
*/}}
{{- define "shop-backend.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "shop-backend.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}
