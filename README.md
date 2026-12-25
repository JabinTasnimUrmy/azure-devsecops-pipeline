# DevSecOps pipeline

A small FastAPI service with an Azure Pipelines workflow that runs unit tests and three Trivy security scans before a release.

| Folder | Content |
|---|---|
| `app` | FastAPI service and unit tests |
| `infra/terraform` | Azure network, container registry and AKS cluster |
| `infra/bicep` | The same idea in Bicep, for comparison |
| `k8s` | Kubernetes deployment and service |
