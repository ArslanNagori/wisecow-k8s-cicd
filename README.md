# Wisecow on Kubernetes

The [Wisecow](https://github.com/nyrahul/wisecow) app, put in a Docker container and deployed on Kubernetes with HTTPS (TLS) and an automatic GitHub Actions pipeline.

```
git push  ->  GitHub Actions  ->  build image  ->  push to GHCR  ->  deploy to Kubernetes
Browser  ->  HTTPS  ->  Ingress (TLS)  ->  Service  ->  2 pods
```

## What is in this repo

| Path | What it is |
|---|---|
| `Dockerfile` | Builds the image (Ubuntu 24.04, cowsay, fortune, netcat) |
| `k8s/` | Namespace, Deployment (2 pods), Service, Ingress with TLS |
| `kind/kind-config.yaml` | Config for the local kind cluster |
| `.github/workflows/ci-cd.yml` | Build, push and deploy pipeline |
| `screenshots/` | Proof that it works |

## Run it yourself

You need Docker, kind and kubectl.

```bash
# 1. Create the cluster and the ingress controller
kind create cluster --name wisecow --config kind/kind-config.yaml
kubectl apply -f https://kind.sigs.k8s.io/examples/ingress/deploy-ingress-nginx.yaml

# 2. Build the image and load it into the cluster
docker build -t wisecow:v1 .
kind load docker-image wisecow:v1 --name wisecow

# 3. Create the namespace and the TLS secret
kubectl apply -f k8s/namespace.yaml
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key -out tls.crt \
  -subj "/CN=wisecow.local" -addext "subjectAltName=DNS:wisecow.local"
kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key -n wisecow

# 4. Deploy the app
kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml -f k8s/ingress.yaml

# 5. Test over HTTPS
curl -k --resolve wisecow.local:443:127.0.0.1 https://wisecow.local/
```

## TLS

The Ingress ends the HTTPS connection using a certificate stored in the Kubernetes secret `wisecow-tls`. The certificate is self-signed, so `curl` needs `-k` and browsers show a warning. The key is never committed to the repo.

## CI/CD

On every push to `main`, the workflow:

1. **build:** builds the Docker image and pushes it to GitHub Container Registry (`ghcr.io/arslannagori/wisecow`), tagged `latest` and with the commit ID.
2. **deploy:** runs only if the build passed. It updates the Deployment to the new image and waits for the rollout to finish.

My cluster runs on an AWS EC2 instance that GitHub cannot reach from the internet, so the deploy job runs on a self-hosted runner installed on that instance.

## Screenshots

**Pods, service and ingress running**

![pods](screenshots/01-pods-and-service.png)

**HTTPS working**

![https](screenshots/02-https-working.png)

**Pipeline: build and deploy both passed**

![actions](screenshots/03-github-actions.png)

**Cluster is running the image from GHCR (same commit ID as the pipeline run)**

![image](screenshots/04-ghcr-image.png)

**Self-hosted runner**

![runner](screenshots/05-runner-idle.png)

## Credit

The app is from [nyrahul/wisecow](https://github.com/nyrahul/wisecow) (Apache-2.0). The Dockerfile, Kubernetes files and pipeline are my work.
