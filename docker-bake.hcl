variable "REGISTRY" {
  default = "ghcr.io/m-s-software-engineering-ag"
}

# renovate: datasource=github-releases depName=kubernetes/kubernetes
variable "KUBECTL_VERSION" {
  default = "v1.37.0"
}

# Set by the release workflow from the git tags; this default only tags local builds.
variable "IMAGE_REVISION" {
  default = "0.0"
}

group "default" {
  targets = ["kubectl", "kubectl-debug"]
}

target "kubectl" {
  context    = "."
  dockerfile = "Dockerfile"
  args       = {
    KUBECTL_VERSION = KUBECTL_VERSION
  }
  tags       = [
    "${REGISTRY}/rootless-containers-kubectl:${KUBECTL_VERSION}-${IMAGE_REVISION}",
    "${REGISTRY}/rootless-containers-kubectl:${KUBECTL_VERSION}-${regex_replace(IMAGE_REVISION, "\\.[0-9]+$", "")}",
    "${REGISTRY}/rootless-containers-kubectl:latest",
  ]
  platforms  = [
    "linux/amd64",
    "linux/arm64",
  ]
}

target "kubectl-debug" {
  inherits = ["kubectl"]
  args     = {
    BASE_IMAGE = "gcr.io/distroless/static-debian13:debug-nonroot"
  }
  tags     = [
    "${REGISTRY}/rootless-containers-kubectl:${KUBECTL_VERSION}-${IMAGE_REVISION}-debug",
    "${REGISTRY}/rootless-containers-kubectl:${KUBECTL_VERSION}-${regex_replace(IMAGE_REVISION, "\\.[0-9]+$", "")}-debug",
    "${REGISTRY}/rootless-containers-kubectl:latest-debug",
  ]
}
