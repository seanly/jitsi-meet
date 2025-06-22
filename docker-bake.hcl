variable "VERSION" {
  default = "10314"
}

variable "FIXID" {
  default = "medicup-1"
}

group "default" {
  targets = ["jitsi-web-amd64", "jitsi-jicofo-amd64", "jitsi-jvb-amd64", "jitsi-prosody-amd64"]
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
    target = "web"
    platforms = ["linux/amd64"]
    tags = [
      "${ACR_REGISTRY}/seanly/jitsi:jitsi-web-${VERSION}-${FIXID}"
    ]
    output = ["type=image,push=true"]
}

target "jitsi-jicofo-amd64" {
    labels = {
        "cloud.opsbox.author" = "seanly"
        "cloud.opsbox.image.name" = "jitsi-jicofo"
        "cloud.opsbox.image.version" = "${VERSION}"
        "cloud.opsbox.image.fixid" = "${FIXID}"
    }
    dockerfile = "Dockerfile"
    context  = "./"
    args = {
        VERSION="${VERSION}"
    }
    target = "jicofo"
    platforms = ["linux/amd64"]
    tags = [
      "${ACR_REGISTRY}/seanly/jitsi:jitsi-jicofo-${VERSION}-${FIXID}"
    ]
    output = ["type=image,push=true"]
}

target "jitsi-jvb-amd64" {
    labels = {
        "cloud.opsbox.author" = "seanly"
        "cloud.opsbox.image.name" = "jitsi-jvb"
        "cloud.opsbox.image.version" = "${VERSION}"
        "cloud.opsbox.image.fixid" = "${FIXID}"
    }
    dockerfile = "Dockerfile"
    context  = "./"
    args = {
        VERSION="${VERSION}"
    }
    target = "jvb"
    platforms = ["linux/amd64"]
    tags = [
      "${ACR_REGISTRY}/seanly/jitsi:jitsi-jvb-${VERSION}-${FIXID}"
    ]
    output = ["type=image,push=true"]
}

target "jitsi-prosody-amd64" {
  labels = {
    "cloud.opsbox.author" = "seanly"
    "cloud.opsbox.image.name" = "jitsi-prosody"
    "cloud.opsbox.image.version" = "${VERSION}"
    "cloud.opsbox.image.fixid" = "${FIXID}"
  }
  dockerfile = "Dockerfile"
  context  = "./"
  args = {
      VERSION="${VERSION}"
  }
  target = "prosody"
  platforms = ["linux/amd64"]
  tags = [
    "${ACR_REGISTRY}/seanly/jitsi:jitsi-prosody-${VERSION}-${FIXID}"
  ]
  output = ["type=image,push=true"]
}