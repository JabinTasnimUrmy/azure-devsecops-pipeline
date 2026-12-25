# DevSecOps pipeline

A small FastAPI service with an Azure Pipelines workflow. The workflow runs unit tests and three Trivy security scans, then releases the same image to UAT and production.

| Stage | What happens |
|---|---|
| 1. Unit tests and security gate | Tests, image build, scans of Terraform, Kubernetes and the image, then push to the registry |
| 2. Deploy to UAT | Release to the `uat` namespace and a health check |
| 3. Deploy to production | Manual approval, release to the `production` namespace and a health check |

A HIGH or CRITICAL finding stops the release. Stages 2 and 3 run only when **Deploy to Azure after the scans** is selected.

| Folder | Content |
|---|---|
| `app` | FastAPI service and unit tests |
| `infra/terraform` | Azure network, container registry and AKS cluster |
| `infra/bicep` | The same idea in Bicep, for comparison |
| `k8s` | Kubernetes deployment and service |
| `environments` | UAT and production settings |
| `scripts`, `templates` | Release steps used by the pipeline |
