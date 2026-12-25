# DevSecOps release pipeline on Azure

This project takes a small Python web service from a code change to production on Azure, with security checks on the way.

Every change is tested and scanned first. If the scan finds a serious problem, the release stops. If everything is clean, the service goes to a test environment (UAT), where its health is checked. It reaches production only after a person approves it.

The service itself is simple on purpose. The project is about the way to production: the pipeline, the Azure setup in Terraform and the security checks.

[How it works](#how-it-works) · [Blocked run](#the-first-run-was-blocked) · [Deployment](#from-uat-to-production) · [Decisions](#decisions-and-trade-offs) · [Run it](#run-it)

| 3 min 7 s | 8 | 9 | 0 |
|:---:|:---:|:---:|:---:|
| from tests to production, without the approval wait | serious findings blocked and fixed | resources created with Terraform | passwords stored in the pipeline |

![Architecture](docs/architecture.png)

**Azure Pipelines · Terraform · AKS · Azure Container Registry · Docker · Trivy · Kustomize · FastAPI · pytest**

## How it works

| Stage | What happens | It stops when |
|---|---|---|
| **1. Security gate** | Runs the unit tests, builds the image and scans the Terraform code, the Kubernetes files and the image | A test fails or Trivy reports a HIGH or CRITICAL finding |
| **2. UAT** | Deploys the scanned image and calls `/health` | The service is unhealthy or reports the wrong version |
| **3. Production** | Deploys the same image after a manual approval and repeats the check | Nobody approves it, or the check fails |

A normal push runs the security gate only. Releases are started by hand. The image scan ignores findings that have no fix yet.

![Release with all three stages green](docs/release.png)

## The first run was blocked

All three scans failed on the first version. I fixed the 8 findings and the next run passed.

![Run 1 blocked and run 2 passed](docs/security-gate.png)

| Scan | Findings | Risk | Fix |
|---|:---:|---|---|
| Terraform | 2 | Anyone could reach the cluster API, and role-based access was not set | Trusted IP addresses only, role-based access on |
| Kubernetes | 1 | A process could change files in the container | Read-only file system |
| Docker image | 5 | Known vulnerabilities in Starlette and in Python build tools | Newer Starlette, build tools removed |

<details>
<summary>Show the five image findings</summary>

![Trivy findings in the first image](docs/image-scan.png)

</details>

## From UAT to production

| Production waits for approval | Build 5 is healthy after the release |
|:---:|:---:|
| ![Approval request](docs/approval.png) | ![Health check in production](docs/production-health.png) |

<details>
<summary>Show the pods in both environments</summary>

![Pods in UAT and production](docs/pods.png)

</details>

<details>
<summary>Show the Terraform plan</summary>

![Terraform plan with 9 resources](docs/terraform-plan.png)

</details>

## Decisions and trade-offs

| Problem | Decision |
|---|---|
| Azure refused to create the cluster because its default service range was the same as my network range | Moved the services to `172.16.0.0/16` |
| The Azure tenant does not allow app registrations | Used a managed identity with workload identity federation, so there is no password to store or rotate |
| Only my IP address can reach the cluster API, so the build agent cannot | Deployed through `az aks command invoke` and kept the API closed |
| Two clusters would double the cost | Used two namespaces on one cluster. A real production system should have its own |

The cluster was deleted after the test to avoid costs, so there is no live link. The Bicep version compiles, but only Terraform was used for the deployment.

## Run it

```bash
python -m pip install -r app/requirements-dev.txt
python -m pytest app/test_main.py
```

| Folder | Content |
|---|---|
| [`app`](app) | FastAPI service and unit tests |
| [`infra`](infra) | Terraform and Bicep |
| [`k8s`](k8s), [`environments`](environments) | Kubernetes files and settings for each environment |
| [`scripts`](scripts), [`templates`](templates) | Deployment and health check |
| [`azure-pipelines.yml`](azure-pipelines.yml) | The three stages |

---

Built by **Jabin Tasnim Khan Urmy**, MSc student in High Performance Computing at the University of Luxembourg.
[Portfolio](https://jabintasnimurmy.com) · [LinkedIn](https://www.linkedin.com/in/jabin-tasnim-khan-urmy)
