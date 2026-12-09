{{/*
Expand the name of the chart.
*/}}
{{- define "vertice.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "vertice.fullname" -}}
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
Common labels
*/}}
{{- define "vertice.labels" -}}
helm.sh/chart: {{ include "vertice.chart" . }}
app.kubernetes.io/name: {{ include "vertice.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "vertice.selectorLabels" -}}
app.kubernetes.io/name: {{ include "vertice.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "vertice.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "vertice.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "vertice.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Secret that holds the plugin runner token and the egress secret. Either the one
the chart creates or the user's existingSecret.
*/}}
{{- define "vertice.pluginsSecretName" -}}
{{- if .Values.plugins.runner.existingSecret }}
{{- .Values.plugins.runner.existingSecret }}
{{- else }}
{{- printf "%s-plugins" (include "vertice.fullname" .) }}
{{- end }}
{{- end }}

{{/*
Image for the plugin runner and the egress proxy: the backend image unless the
user pointed them somewhere else.
*/}}
{{- define "vertice.pluginsImage" -}}
{{- $repository := .Values.plugins.runner.image.repository | default .Values.backend.image.repository }}
{{- $tag := .Values.plugins.runner.image.tag | default .Values.backend.image.tag }}
{{- printf "%s:%s" $repository $tag }}
{{- end }}

{{/*
Stable checksum for the plugin tokens. Renders the same value for every caller
in one render (the Secret template itself uses random values on install), and
changes only when the live Secret data changes.
*/}}
{{- define "vertice.pluginsSecretChecksum" -}}
{{- $secret := lookup "v1" "Secret" .Release.Namespace (include "vertice.pluginsSecretName" .) }}
{{- $explicit := dict "token" .Values.plugins.runner.token "egress" .Values.plugins.runner.egressSecret }}
{{- toJson (dict "data" (default dict ($secret.data)) "explicit" (pick $explicit "token" "egress")) | sha256sum }}
{{- end }}

{{/*
`plugins` is a new top-level value. Under `helm upgrade --reuse-values` Helm
keeps the old value map, so the key can be absent; every condition guards it.
*/}}
{{- define "vertice.pluginsRunnerEnabled" -}}
{{- $plugins := .Values.plugins | default dict }}
{{- $runner := get $plugins "runner" | default dict }}
{{- if get $runner "enabled" }}true{{ end }}
{{- end }}

{{/*
Compute the frontend URL based on global.domain and global.tls
*/}}
{{- define "vertice.frontendUrl" -}}
{{- if .Values.global.tls -}}
https://{{ .Values.global.domain }}
{{- else -}}
http://{{ .Values.global.domain }}
{{- end -}}
{{- end -}}

{{/*
Compute the default OAuth Redirect URI
*/}}
{{- define "vertice.oauthRedirectUri" -}}
{{ include "vertice.frontendUrl" . }}/oauth/callback
{{- end -}}

{{/*
Name of the claim the attachment mounts use: the one the operator already has
when `persistence.attachments.existingClaim` is set, the chart's own otherwise.
*/}}
{{- define "vertice.attachmentsClaimName" -}}
{{- if .Values.persistence.attachments.existingClaim -}}
{{- .Values.persistence.attachments.existingClaim | quote -}}
{{- else -}}
{{- printf "%s-attachments" (include "vertice.fullname" .) -}}
{{- end -}}
{{- end -}}

{{/*
Whether a pod mounts a claim that only one node can attach. Called with
(dict "root" . "backups" true|false): the MCP server does not mount the
backups claim, the other backend-image pods do. Renders "true" or nothing.
*/}}
{{- define "vertice.mountsReadWriteOnce" -}}
{{- $p := .root.Values.persistence -}}
{{- $agents := eq (.root.Values.config.agentsEnabled | toString) "true" -}}
{{- $modes := list -}}
{{- if $p.attachments.enabled -}}
{{- $modes = append $modes $p.attachments.accessMode -}}
{{- end -}}
{{- if and .backups $p.backups.enabled -}}
{{- $modes = append $modes $p.backups.accessMode -}}
{{- end -}}
{{- if and $agents $p.agentKnowledge.enabled -}}
{{- $modes = append $modes $p.agentKnowledge.accessMode -}}
{{- end -}}
{{- if and $agents $p.agentEmbeddingModels.enabled -}}
{{- $modes = append $modes $p.agentEmbeddingModels.accessMode -}}
{{- end -}}
{{- if or (has "ReadWriteOnce" $modes) (has "ReadWriteOncePod" $modes) -}}
true
{{- end -}}
{{- end -}}

{{/*
Deployment strategy for a pod that mounts the shared volumes. Called with
(dict "root" . "component" .Values.<component> "backups" true|false).
A strategy set in the component's values is used as given. Otherwise a pod
that mounts a ReadWriteOnce claim is replaced with Recreate: under
RollingUpdate the new pod can land on another node, wait forever for the
volume the old pod still holds, and time out `helm upgrade --wait`.
`rollingUpdate: null` drops the defaults Kubernetes stored when the
Deployment was rolling, which it refuses next to `type: Recreate`.
*/}}
{{- define "vertice.deploymentStrategy" -}}
{{- if .component.strategy -}}
{{- toYaml .component.strategy -}}
{{- else if include "vertice.mountsReadWriteOnce" (dict "root" .root "backups" .backups) -}}
type: Recreate
rollingUpdate: null
{{- else -}}
type: RollingUpdate
{{- end -}}
{{- end -}}

{{/*
Init container that holds a pod until the database is at the head revision of
the image it runs, the same check Compose makes before each service starts.
The migration Job brings the database there; until it does, new pods stay in
Init and, on an upgrade, the old ones keep serving. Takes a dict: `root` (the
chart's `.`) and `component` (the component's values, for its pull policy,
resources and extras).
*/}}
{{- define "vertice.waitForSchema" -}}
{{- $root := .root -}}
{{- $component := .component -}}
- name: wait-for-schema
  image: "{{ $root.Values.backend.image.repository }}:{{ $root.Values.backend.image.tag }}"
  imagePullPolicy: {{ $component.image.pullPolicy }}
  command:
    - sh
    - -c
    - |
      until alembic current --check-heads; do
        echo "The database is not at this image's migration head yet; waiting for the migration Job..."
        sleep 5
      done
  envFrom:
    - configMapRef:
        name: {{ include "vertice.fullname" $root }}-config
    - secretRef:
        {{- if $root.Values.global.existingSecret }}
        name: {{ $root.Values.global.existingSecret }}
        {{- else }}
        name: {{ include "vertice.fullname" $root }}-secrets
        {{- end }}
    {{- with $component.extraEnvFrom }}
    {{- toYaml . | nindent 4 }}
    {{- end }}
  {{- with $component.extraEnv }}
  env:
    {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with $component.extraVolumeMounts }}
  volumeMounts:
    {{- toYaml . | nindent 4 }}
  {{- end }}
  {{- with $component.resources }}
  resources:
    {{- toYaml . | nindent 4 }}
  {{- end }}
{{- end -}}
