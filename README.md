# Terraform & Docker: Persistent Application Database (Option 2)

Infrastructure as Code assignment using Terraform with the Docker provider. Terraform provisions a two-container environment: a **Flask** web application that counts visits and a **Redis** database that stores the counter. Both containers run on a user-defined Docker network and communicate by container name. Redis writes its data to a named volume with append-only persistence, so the counter survives even if the Redis container is destroyed and recreated.

```
http://localhost:5000 ──> [Flask visits-app] ──> [Redis "redis"]
                              visits-net network      │
                                                redis-data volume
```

## Repository layout

| Path | Purpose |
|---|---|
| `app/` | Flask visit counter (app.py, requirements.txt, Dockerfile) |
| `terraform/main.tf` | Network, named volume, Redis container, Flask container |

## Prerequisites

Docker Desktop running and Terraform installed.

## Deploy

```powershell
cd terraform
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

Terraform builds the Flask image from `app/` automatically.

## Test

```powershell
# Each request increments the counter stored in Redis
curl http://localhost:5000/          # {"message":...,"visits":1}
curl http://localhost:5000/health    # {"status":"ok"}

docker ps
docker network inspect visits-net
```

### Persistence / recovery demo

```powershell
# Note the current counter value, then simulate a Redis crash
docker rm -f redis

# Terraform detects the missing container and recreates it
cd terraform
terraform apply

# Counter continues from where it left off (data lived in the volume)
curl http://localhost:5000/
```

A follow-up `terraform plan` reports **No changes** when the deployment matches the configuration.

## Destroy

```powershell
cd terraform
terraform destroy
```
