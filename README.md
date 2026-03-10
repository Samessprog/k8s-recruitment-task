# Kubernetes Recruitment Task

A production-grade Kubernetes deployment on a local Minikube cluster, demonstrating namespace isolation, reverse-proxy architecture, horizontal pod autoscaling, Ingress routing, resource limits, and readiness probes.

## Architecture Overview

The application is deployed in a dedicated `recruitment-task` namespace and consists of four layers:

1. **Ingress Controller** — Entry point to the cluster, routing HTTP traffic for the local domain `zadanie.local`.
2. **Frontend (Test Pod)** — A standalone Nginx pod acting as a **reverse proxy**. It fulfills the "simple test pod" requirement while forwarding all traffic to the backend.
3. **Backend (Main Application)** — A `Deployment` with **2 replicas** running the `hello-kubernetes` image. Each response displays the name of the serving Pod, verifying that load balancing works correctly.
4. **HPA (Horizontal Pod Autoscaler)** — Automatically scales the backend between **2–5 replicas** based on CPU utilization.

## Tech Stack

| Component | Technology |
|-----------|------------|
| Local cluster | [Minikube](https://minikube.sigs.k8s.io/) |
| Container orchestration | Kubernetes |
| Reverse proxy | Nginx (standalone Pod) |
| Backend application | [paulbouwer/hello-kubernetes:1.10](https://github.com/paulbouwer/hello-kubernetes) |
| Ingress controller | Minikube Nginx Ingress addon |
| Autoscaling metrics | Minikube Metrics Server addon |

## File Structure

```
application/
├── 01-namespace.yml        # Namespace: recruitment-task
├── 02-backend.yml          # Deployment (2 replicas) + ClusterIP Service for the backend
├── 03-nginx-config.yml     # ConfigMap with Nginx reverse-proxy configuration
├── 04-frontend-pod.yaml    # ClusterIP Service for the frontend test pod
├── 06-hpa.yml              # HorizontalPodAutoscaler (2–5 replicas, 50% CPU target)
├── 07-ingress.yaml         # Ingress routing zadanie.local → frontend-svc
├── 08-network-policy.yml   # NetworkPolicy restricting backend ingress to frontend only
└── deploy.sh               # One-command deployment script
```

## Prerequisites

- [Minikube](https://minikube.sigs.k8s.io/docs/start/) installed and configured
- [kubectl](https://kubernetes.io/docs/tasks/tools/) installed
- A hypervisor supported by Minikube (Docker, VirtualBox, KVM, etc.)

The deployment script automatically enables the required Minikube addons (`metrics-server`, `ingress`).

## Quick Start

```bash
cd application
chmod +x deploy.sh
./deploy.sh
```

### What `deploy.sh` does

1. Checks if Minikube is running; starts it if not
2. Enables the **metrics-server** addon (required for HPA)
3. Enables the **ingress** addon (Nginx Ingress Controller)
4. Waits for the Ingress Controller pod to become ready (up to 120 s)
5. Applies all Kubernetes manifests (`kubectl apply -f .`)
6. Waits for backend pods to become ready (up to 90 s)
7. Waits for the frontend test pod to become ready (up to 90 s)
8. Displays current HPA status
9. Prints the Minikube IP and domain for `/etc/hosts` configuration

## Accessing the Application

After deployment, add the following entry to your `/etc/hosts` file (the script prints the exact line):

```bash
# Get the Minikube IP
minikube ip

# Add to /etc/hosts (replace <MINIKUBE_IP> with the actual IP)
echo "<MINIKUBE_IP> zadanie.local" | sudo tee -a /etc/hosts
```

Then open **http://zadanie.local** in your browser. Each refresh may show a different Pod name, confirming that load balancing is working.

## Key Kubernetes Features Demonstrated

| Feature | Details |
|---------|---------|
| **Namespace isolation** | All resources live in the `recruitment-task` namespace |
| **Deployment** | Backend runs 2 replicas of `hello-kubernetes` with rolling update strategy |
| **Services (ClusterIP)** | `backend-svc` (port 8080) and `frontend-svc` (port 80) for internal routing |
| **ConfigMap** | `nginx-config` stores the Nginx reverse-proxy configuration |
| **Horizontal Pod Autoscaler** | Scales backend from 2 to 5 replicas at 50% CPU utilization target |
| **Ingress** | Routes `zadanie.local` traffic through the Nginx Ingress Controller |
| **Readiness probe** | HTTP GET on `/` (port 8080), 2 s initial delay, 2 s period |
| **Resource limits** | CPU: 50 m request / 250 m limit; Memory: 64 Mi request / 128 Mi limit |
| **NetworkPolicy** | Restricts backend pod ingress — only pods labeled `app: frontend` can reach port 8080 |

## Verification Commands

```bash
# Check all resources in the namespace
kubectl get all -n recruitment-task

# Check pod status
kubectl get pods -n recruitment-task

# Check HPA status and scaling metrics
kubectl get hpa -n recruitment-task

# Check services
kubectl get svc -n recruitment-task

# Check ingress
kubectl get ingress -n recruitment-task

# Describe the backend deployment
kubectl describe deployment backend-app -n recruitment-task

# View Nginx proxy configuration
kubectl get configmap nginx-config -n recruitment-task -o yaml

# Check network policies
kubectl get networkpolicy -n recruitment-task

# Watch pods scaling in real time
kubectl get pods -n recruitment-task -w
```
