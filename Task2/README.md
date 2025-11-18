# Shop Backend API - Kubernetes Deployment

## Overview

This solution deploys a shop backend API to Kubernetes with the following features:

### Deployment Features
- **High Availability**: 3 pod replicas with rolling updates
- **Health Checking**: Liveness (TCP) and Readiness (HTTP) probes
- **Resource Management**: CPU and memory requests/limits
- **Container Image**: `strm/helloworld-http:latest`
- **Port Exposure**: Container port 80

### CronJob Features
- **Scheduled Task**: Runs every 30 minutes
- **Output**: Prints "Hello SRE" to stdout
- **Lightweight**: Uses busybox image
- **Auto Cleanup**: TTL for completed jobs

### Two Deployment Methods
1. **Plain YAML Manifests** - Direct `kubectl apply`
2. **Helm Chart** - Templated, configurable deployment

## Prerequisites

### Required Tools

| Tool | Version | Installation |
|------|---------|--------------|
| **kubectl** | >= 1.25 | [Install Guide](https://kubernetes.io/docs/tasks/tools/) |
| **Helm** | >= 3.0 | [Install Guide](https://helm.sh/docs/intro/install/) |
| **Kubernetes Cluster** | >= 1.25 | minikube, kind, or cloud provider |


## 📁 Solution Structure

```
Task2/
├── yaml-manifests/          # Plain Kubernetes YAML files
│   ├── deployment.yaml      # Shop backend deployment (3 replicas)
│   └── cronjob.yaml         # CronJob for "Hello SRE" output
│
├── helm-chart/              # Helm chart solution
│   └── shop-backend/
│       ├── Chart.yaml       # Chart metadata
│       ├── values.yaml      # Default configuration values
│       ├── .helmignore      # Files to ignore during packaging
│       └── templates/       # Kubernetes resource templates
│           ├── _helpers.tpl       # Template helpers
│           ├── deployment.yaml    # Deployment template
│           ├── service.yaml       # Service template
│           ├── serviceaccount.yaml
│           ├── cronjob.yaml       # CronJob template
│           └── NOTES.txt          # Post-install instructions
│
├── README.md               # This file

```

## Deployment Options

### Option 1: Plain YAML Manifests

#### Deploy Both Resources

```bash
cd Task2/yaml-manifests

# Deploy deployment and cronjob together
kubectl apply -f .

# Or deploy individually
kubectl apply -f deployment.yaml
kubectl apply -f cronjob.yaml
```

#### Verify Deployment

```bash
# Check deployment status
kubectl get deployment shop-backend
kubectl rollout status deployment/shop-backend

# Check pods
kubectl get pods -l app=shop-backend

# Check cronjob
kubectl get cronjob hello-sre
```

#### View Logs

```bash
# Deployment logs
kubectl logs -l app=shop-backend --tail=50

# CronJob logs (find the job pod first)
kubectl get jobs
kubectl get jobs -l app=hello-sre

# Manual check of job logs
kubectl logs job/hello-sre-<timestamp>

# Or automatically get the latest job's logs
kubectl logs $(kubectl get pods -l app=hello-sre --sort-by=.metadata.creationTimestamp -o name | tail -1)
```

#### Access the Application

```bash
# Port forward to access locally
kubectl port-forward deployment/shop-backend 8080:80

# Test in another terminal
curl http://localhost:8080
```

#### Update Configuration

```bash
# Edit the deployment
kubectl edit deployment shop-backend

# Or modify YAML and reapply
vim deployment.yaml
kubectl apply -f deployment.yaml
```

#### Cleanup

```bash
# Delete all resources
kubectl delete -f .

# Or delete individually
kubectl delete deployment shop-backend
kubectl delete cronjob hello-sre
```

### Option 2: Helm Chart

#### Install the Chart

```bash
cd Task2/helm-chart

# Install with default values
helm install shop-backend ./shop-backend

# Install with custom values
helm install shop-backend ./shop-backend \
  --set replicaCount=5 \
  --set image.tag=v1.2.3

# Install with custom values file
helm install shop-backend ./shop-backend \
  --values custom-values.yaml

# Install in a specific namespace
helm install shop-backend ./shop-backend \
  --namespace production \
  --create-namespace
```

#### Verify Installation

```bash
# Check release status
helm status shop-backend

# List all releases
helm list

# Get all resources
kubectl get all -l "app.kubernetes.io/instance=shop-backend"
```

#### Upgrade the Release

```bash
# Upgrade with new values
helm upgrade shop-backend ./shop-backend \
  --set replicaCount=10

# Upgrade with custom values file
helm upgrade shop-backend ./shop-backend \
  --values production-values.yaml

# Upgrade and wait for completion
helm upgrade shop-backend ./shop-backend \
  --wait \
  --timeout 5m
```

#### Rollback

```bash
# View revision history
helm history shop-backend

# Rollback to previous version
helm rollback shop-backend

# Rollback to specific revision
helm rollback shop-backend 2
```

#### View Configuration

```bash
# Show computed values
helm get values shop-backend

# Show all values (including defaults)
helm get values shop-backend --all

# Show rendered manifests
helm get manifest shop-backend
```

#### Validate Before Installing

```bash
# Lint the chart
helm lint ./shop-backend

# Dry run to see rendered templates
helm install shop-backend ./shop-backend \
  --dry-run \
  --debug

# Template rendering only
helm template shop-backend ./shop-backend
```

#### Cleanup

```bash
# Uninstall the release
helm uninstall shop-backend

# Uninstall and keep history
helm uninstall shop-backend --keep-history
```

## 💡 Usage Examples

### Example 1: Basic Deployment with kubectl

```bash
# Navigate to yaml-manifests directory
cd Task2/yaml-manifests

# Deploy everything
kubectl apply -f .

# Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app=shop-backend --timeout=60s

# Check status
kubectl get pods,deployment,cronjob
```

### Example 2: Access Application Locally

```bash
# Port forward
kubectl port-forward svc/shop-backend 8080:80 &

# Test the endpoint
curl http://localhost:8080

# Expected output: HTML response from strm/helloworld-http
```

### Example 3: Scale the Deployment

```bash
# Using kubectl
kubectl scale deployment shop-backend --replicas=5

# Using Helm
helm upgrade shop-backend ./shop-backend --set replicaCount=5
```

### Example 4: View CronJob Execution

```bash
# Watch cronjob executions
kubectl get jobs --watch

# View latest job logs
kubectl logs -l app=hello-sre --tail=10

# Manually trigger the cronjob (for testing)
kubectl create job --from=cronjob/hello-sre manual-test-1
kubectl logs job/manual-test-1
```

## Verification

### Check Deployment Health

#### For Plain YAML Deployment

```bash
# Deployment status
kubectl get deployment shop-backend
# Should show: READY 3/3, UP-TO-DATE 3, AVAILABLE 3

# Pod status (using plain YAML labels)
kubectl get pods -l app=shop-backend
# All pods should be Running with READY 1/1

# Describe deployment for details
kubectl describe deployment shop-backend
```

#### For Helm Deployment

```bash
# Deployment status
kubectl get deployment shop-backend
# Should show: READY 3/3, UP-TO-DATE 3, AVAILABLE 3

# Pod status (using Helm labels)
kubectl get pods -l app.kubernetes.io/name=shop-backend
# Or using component label
kubectl get pods -l component=api
# All pods should be Running with READY 1/1

# Describe deployment for details
kubectl describe deployment shop-backend
```

### Test Health Probes

#### For Plain YAML Deployment

```bash
# Check liveness probe
kubectl get pods -l app=shop-backend -o json | \
  jq '.items[0].status.containerStatuses[0].state'

# Check readiness probe
kubectl get pods -l app=shop-backend -o json | \
  jq '.items[0].status.conditions[] | select(.type=="Ready")'

# View probe configuration
kubectl get deployment shop-backend -o yaml | \
  grep -A 20 "livenessProbe\|readinessProbe"
```

#### For Helm Deployment

```bash
# Check liveness probe (using Helm labels)
kubectl get pods -l app.kubernetes.io/name=shop-backend -o json | \
  jq '.items[0].status.containerStatuses[0].state'

# Check readiness probe
kubectl get pods -l app.kubernetes.io/name=shop-backend -o json | \
  jq '.items[0].status.conditions[] | select(.type=="Ready")'

# View probe configuration
kubectl get deployment shop-backend -o yaml | \
  grep -A 20 "livenessProbe\|readinessProbe"
```

### Test CronJob

#### For Plain YAML Deployment

```bash
# Check cronjob schedule
kubectl get cronjob hello-sre -o yaml | grep schedule

# View job history
kubectl get jobs -l app=hello-sre

# Check latest job status
kubectl describe job $(kubectl get jobs -l app=hello-sre --sort-by=.metadata.creationTimestamp -o name | tail -1)

# View logs from latest job
kubectl logs $(kubectl get pods -l app=hello-sre --sort-by=.metadata.creationTimestamp -o name | tail -1)
# Should output: Hello SRE
```

#### For Helm Deployment

```bash
# Check cronjob schedule
kubectl get cronjob hello-sre -o yaml | grep schedule

# View job history (using Helm labels)
kubectl get jobs -l component=cronjob

# Check latest job status
kubectl describe job $(kubectl get jobs -l component=cronjob --sort-by=.metadata.creationTimestamp -o name | tail -1)

# View logs from latest job
kubectl logs $(kubectl get pods -l component=cronjob-pod --sort-by=.metadata.creationTimestamp -o name | tail -1)
# Should output: Hello SRE
```


