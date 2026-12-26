terraform {
  required_providers {
    headpat = {
      source = "headpatcloud/headpat"
    }
  }
}

# api_key comes from HEADPAT_API_KEY; create one under Dashboard > API keys with
# apps:read, apps:write, dns:read and dns:write, plus apps:exec to change the
# image of an existing Container App and apps:delete to destroy it. The S3 part
# needs object-storage:read, :write and :credentials, and :delete to destroy the
# bucket.
provider "headpat" {}

data "headpat_app_catalog" "all" {}

# A domain registered through the panel has its zone already.
data "headpat_dns_zones" "all" {}

locals {
  example_zone_id = [for z in data.headpat_dns_zones.all.zones : z.id if z.zone_name == "example.com."][0]
}

resource "headpat_app" "api" {
  template = "container-app"
  tier     = "standard"
  name     = "api"
  image    = "ghcr.io/acme/api:1.4.0"
  port     = 3000
  env = {
    NODE_ENV = "production"
  }
  volume_path = "/data"

  accept_immediate_start = true
}

resource "headpat_app_domain" "api" {
  app_id   = headpat_app.api.id
  hostname = "api.example.com"
}

resource "headpat_dns_record" "api" {
  zone_id = local.example_zone_id
  name    = "api.example.com"
  type    = "CNAME"
  values  = [headpat_app_domain.api.dns_target]
}

resource "headpat_dns_record" "api_ownership" {
  zone_id = local.example_zone_id
  name    = "${headpat_app_domain.api.ownership_txt_label}.api.example.com"
  type    = "TXT"
  values  = ["\"${headpat_app_domain.api.ownership_txt_value}\""]
}

# Everything on the old domain goes to the same page of the new one.
resource "headpat_domain_rules" "old_domain" {
  domain = "example.org"
  names  = ["example.org", "www.example.org"]

  rule {
    target    = "https://www.example.com"
    keep_path = "whole"
    status    = 301
  }
}

data "headpat_s3_space" "main" {}

resource "headpat_s3_bucket" "uploads" {
  space_id     = data.headpat_s3_space.main.id
  name         = "acme-uploads"
  cors_origins = ["https://api.example.com"]
}

resource "headpat_s3_key" "uploads" {
  space_id   = data.headpat_s3_space.main.id
  name       = "uploads"
  access     = "readwrite"
  bucket_ids = [headpat_s3_bucket.uploads.id]
}

output "app_hostname" {
  value = headpat_app.api.hostname
}
