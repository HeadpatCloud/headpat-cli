# headpat provider

Manages Headpat panel resources: apps, custom hostnames, DNS zones and records, S3 buckets and access keys.

## Authentication

Create an API key under Dashboard > API keys with the scopes the configuration needs (`apps:read`, `apps:write`, `dns:read`, `dns:write`, plus `apps:exec` to change the `image` of an existing Container App and `apps:delete` to destroy apps). S3 storage needs `object-storage:read` and `object-storage:write`, `object-storage:credentials` for access keys and public buckets, and `object-storage:delete` to destroy buckets. Pass it as `api_key` or through `HEADPAT_API_KEY`.

```hcl
provider "headpat" {
  api_key = var.headpat_api_key
}
```

## Schema

- `api_key` (String, Sensitive, Optional) Panel API key. Defaults to `HEADPAT_API_KEY`.
- `url` (String, Optional) API origin. Defaults to `HEADPAT_API_URL`, then `https://api.headpat.space`.

## Payment

Creating a `headpat_app` charges the saved payment method of the account at once, and the provider waits until the app is running. Without a saved payment method the create fails.

Replacing an app counts as a new order: the new one is charged, and the old one is cancelled at the end of its billing period. Check `terraform plan` for `must be replaced` before you apply.
