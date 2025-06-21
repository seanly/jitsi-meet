variable "VERSION" {
  default = "1.0.2-1"
}

variable "FIXID" {
  default = "medicup-1"
}

group "default" {
  targets = ["jitsi-web-amd64"]
}

variable "ACR_REGISTRY" {
  default = "registry.cn-chengdu.aliyuncs.com"
}

target "jitsi-web-amd64" {
    labels = {
        "cloud.opsbox.author" = "seanly"
        "cloud.opsbox.image.name" = "jitsi-web"
        "cloud.opsbox.image.version" = "${VERSION}"
        "cloud.opsbox.image.fixid" = "${FIXID}"
    }
    dockerfile = "Dockerfile"
    context  = "./"
    args = {
        VERSION="${VERSION}"
    }
    platforms = ["linux/amd64"]
    tags = [
      "${ACR_REGISTRY}/seanly/jitsi:jitsi-web-${VERSION}-${FIXID}"
    ]
    output = ["type=image,push=true"]
}