# headpat_s3_bucket

A bucket in an S3 storage space.

```hcl
data "headpat_s3_space" "main" {}

resource "headpat_s3_bucket" "uploads" {
  space_id     = data.headpat_s3_space.main.id
  name         = "acme-uploads"
  cors_origins = ["https://app.example.com"]
}

resource "headpat_s3_bucket" "backups" {
  space_id         = data.headpat_s3_space.main.id
  name             = "acme-backups"
  object_lock_days = 30
}
```

## Argument reference

- `space_id` (String, Required, forces replacement) The storage space, from the `headpat_s3_space` data source.
- `name` (String, Required, forces replacement) 3 to 63 lowercase letters, digits and hyphens. Names are shared with every other customer, so one can be taken.
- `public` (Boolean, Optional) Lets anyone read the files. Default `false`. The API key also needs `object-storage:credentials` to turn it on.
- `cors_origins` (Set of String, Optional) Websites that may upload from a visitor's browser, such as `https://example.com`: lowercase, without a path. `*` allows every website, `http` only works for localhost.
- `object_lock_days` (Number, Optional) Object lock: for how many days (1 to 365) no access key can delete a newly uploaded file for good. Overwritten and deleted files are kept for as long and count toward the storage; files already in the bucket aren't locked. It can be turned on or made longer here. Shortening it or turning it off is only possible in the panel, so a leaked API key can't weaken it.
- `force_destroy` (Boolean, Optional) Deletes the bucket's files with it. Default `false`: destroying a bucket that still holds files fails. Apply the change to `true` before you destroy. It has no effect while object lock is on: turn that off in the panel first, or delete the bucket there.

Changing `space_id` or `name` replaces the bucket. Its files are not moved.

## Attribute reference

- `id` (String) Bucket id.
- `public_url` (String) Where the files are once the bucket is public.

## Import

```bash
terraform import headpat_s3_bucket.uploads <space-id>/<bucket-id>
```

`headpat s3 info` and `headpat s3 buckets` of the CLI print both ids.
