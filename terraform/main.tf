terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# Local Docker Desktop daemon.
provider "docker" {}

# User-defined network: lets the containers resolve each other by name.
resource "docker_network" "app_net" {
  name = "visits-net"
}

# Named volume holding Redis data so it outlives the Redis container.
resource "docker_volume" "redis_data" {
  name = "redis-data"
}

resource "docker_image" "redis" {
  name = "redis:7-alpine"
}

# The Flask app image is built by Terraform from the local Dockerfile.
resource "docker_image" "app" {
  name = "flask-visits:latest"

  build {
    context = "${path.module}/../app"
  }
}

# Container 1: Redis with append-only persistence writing to the named volume.
resource "docker_container" "redis" {
  name  = "redis"
  image = docker_image.redis.image_id

  command = ["redis-server", "--appendonly", "yes"]

  networks_advanced {
    name = docker_network.app_net.name
  }

  volumes {
    volume_name    = docker_volume.redis_data.name
    container_path = "/data"
  }
}

# Container 2: Flask visit counter, reaches Redis by container name.
resource "docker_container" "app" {
  name  = "visits-app"
  image = docker_image.app.image_id

  env = ["REDIS_HOST=${docker_container.redis.name}"]

  networks_advanced {
    name = docker_network.app_net.name
  }

  ports {
    internal = 5000
    external = 5000
  }
}

output "app_url" {
  value = "http://localhost:5000"
}
