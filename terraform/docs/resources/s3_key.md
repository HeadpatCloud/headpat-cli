# headpat_s3_key

An access key for S3 tools and apps.

```hcl
resource "headpat_s3_key" "app" {
  space_id   = data.headpat_s3_space.main.id
  name       = "app"
  access     = "readwrite"
  bucket_ids = [headpat_s3_bucket.uploads.id]
}

resource "headpat_app" "api" {
  # ...
  env = {
    S3_ENDPOINT          = data.headpat_s3_space.main.endpoint
    S3_REGION            = data.headpat_s3_space.main.region
    S3_ACCESS_KEY_ID     = headpat_s3_key.app.access_key_id
    S3_SECRET_ACCESS_KEY = headpat_s3_key.app.secret_access_key
  }
}
```

## Keys end with the API key

An access key hangs on the API key that made it. When that API key is deleted, disabled or expires, the access key stops and every app using it loses access within about a minute. It is not deleted: the next `terraform apply` with a working API key switches it on again, with the same secret.

To replace the API key without an interruption, create the new one, put it in `api_key` and change something about each `headpat_s3_key` (its `name`, for example), so that it moves over to the new API key. Then delete the old one. "Keep" on the panel's S3 storage page also takes a key over, for good.

## Argument reference

- `space_id` (String, Required, forces replacement) The storage space, from the `headpat_s3_space` data source.
- `name` (String, Required) Up to 64 characters.
- `access` (String, Required) `read` or `readwrite`.
- `bucket_ids` (Set of String) Buckets the key opens.
- `all_buckets` (Boolean) Opens every bucket of the space, also later ones.

Set either `bucket_ids` or `all_buckets = true`. Every key can list the names of all buckets in the space, because many S3 tools need that to connect.

## Attribute reference

- `id` (String) Key id.
- `active` (Boolean) `false` after the API key that made it has ended.
- `access_key_id` (String) Access key id.
- `secret_access_key` (String, Sensitive) Secret access key. The panel shows it only when the key is made, so it is kept in the Terraform state (protect that file) and is empty after an import.

## Import

```bash
terraform import headpat_s3_key.app <space-id>/<key-id>
```
