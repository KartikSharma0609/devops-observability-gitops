# ShopFlow: Observability + GitOps on Kubernetes
Orders and payments microservices deployed with ArgoCD, monitored with Prometheus, Grafana, Loki and Jaeger.

## Architecture
Git push -> GitHub Actions (build, Trivy scan, push to ECR via OIDC) -> bot commits image tag -> ArgoCD syncs -> Kubernetes.
Monitoring (Prometheus, Grafana, Loki, Jaeger) is also deployed by ArgoCD.

## Structure
app/ services | k8s/ manifests | argocd/ Applications | terraform/ ECR + IAM | monitoring/ dashboard.json

## Run
1. minikube start --driver=docker --cpus=4 --memory=6144
2. Install ArgoCD, then kubectl apply -f argocd/
3. Port-forward: orders 8080:3001, Grafana 3000:80, Jaeger 16686, ArgoCD 8443:443

## Demo
Scale replicas in Git, delete a pod, break payments, find the cause via metrics -> logs -> traces.
