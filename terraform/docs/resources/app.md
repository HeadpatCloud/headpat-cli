# headpat_app

A managed app from the catalog. Use `data.headpat_app_catalog` for template and tier slugs.

```hcl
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
```

## Argument reference

- `template` (String, Required, forces replacement) Catalog template slug.
- `tier` (String, Required, forces replacement) Tier slug of that template.
- `name` (String, Required, forces replacement) Display name.
- `slug` (String, Optional, forces replacement) Hostname slug; generated when omitted.
- `version_image` (String, Optional, forces replacement) Pin a catalog version image at creation.
- `image` (String, Optional) Container App: image reference. Changing it redeploys the app and needs the `apps:exec` scope.
- `port` (Number, Optional) Container App: port the image listens on. Required with `image`.
- `env` (Map of String, Optional, Sensitive) Container App: environment variables. The whole set is replaced on change. Values are write-only: the API returns names only, so drift is detected for added or removed names but not for changed values, and an imported app's first apply resends every value. Needs a provider release from after the API stopped returning values; older releases see every value as changed.
- `volume_path` (String, Optional) Container App: mount path of a persistent volume.
- `accept_immediate_start` (Boolean, Optional) Asks for the service to start immediately. You lose your right of withdrawal once it is fully performed, and owe payment for what you used if you withdraw before. Required on create unless the account's billing profile is a business.
- `delete_immediately` (Boolean, Optional, default `false`) Destroy deletes the app right away instead of cancelling at the end of the billing period. Only panel admins may do that; for everyone else the destroy fails.
- `create_timeout_minutes` (Number, Optional, default `10`) How long creation waits for `running` when no payment step is needed.

## Attribute reference

- `id` (String) App id.
- `status` (String) Lifecycle status, e.g. `provisioning`, `running`, `stopped`, `draft`.
- `hostname` (String) The app's default hostname.
- `checkout_url` (String) Empty for API orders, which are charged to the saved payment method.

## Import

```bash
terraform import headpat_app.api <app-id>
```
