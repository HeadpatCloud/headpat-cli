# headpat_s3_space (data source)

The account's S3 storage space. It is ordered in the panel; Terraform manages the buckets and access keys in it.

```hcl
data "headpat_s3_space" "main" {}
```

## Argument reference

- `id` (String, Optional) Storage space to read. Only needed when the API key sees more than one.

## Attribute reference

- `status` (String) `active` once the space can be used.
- `endpoint` (String) S3 endpoint for your tools.
- `region` (String) S3 region.
- `quota_bytes` (Number) Size limit of the space.
- `used_bytes` (Number) What its buckets hold now.
