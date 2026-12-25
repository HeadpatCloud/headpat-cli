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
- `tier` (String, Required) Tier slug of that template. Changed in place, see below.
- `name` (String, Required) Display name. Changed in place.
- `slug` (String, Optional, forces replacement) Hostname slug; generated when omitted.
- `version_image` (String, Optional) Pin a catalog version image at creation. It only applies then: changing it later shows a warning and leaves the app as it is. To switch the version of an existing app, use its page in the panel or `headpat apps set-version`.
- `image` (String, Optional) Container App: image reference. Changing it redeploys the app and needs the `apps:exec` scope.
- `port` (Number, Optional) Container App: port the image listens on. Required with `image`.
- `env` (Map of String, Optional, Sensitive) Container App: environment variables. The whole set is replaced on change. Values are write-only: the API returns names only, so drift is detected for added or removed names but not for changed values, and an imported app's first apply resends every value. Needs a provider release from after the API stopped returning values; older releases see every value as changed.
- `volume_path` (String, Optional) Container App: mount path of a persistent volume. For a new app, `port`, `env` and `volume_path` without an `image` are refused in the plan, since they would have no effect.
- `accept_immediate_start` (Boolean, Optional) Asks for the service to start immediately. You lose your right of withdrawal once it is fully performed, and owe payment for what you used if you withdraw before. Required on create unless the account's billing profile is a business.
- `delete_immediately` (Boolean, Optional, default `false`, deprecated) Destroy deletes the app right away instead of cancelling at the end of the billing period. Only staff can do that, in the panel: with an API key the destroy fails.
- `create_timeout_minutes` (Number, Optional, default `10`) How long creation waits for `running` when no payment step is needed. After that the create still succeeds, with a warning.

## Creating

Once the app is ordered it stays in the state, whatever happens afterwards. If it isn't running after `create_timeout_minutes`, or the status can't be read, `terraform apply` ends with a warning that names the last status. The panel goes on setting the app up, and the next plan shows the new status.

The app is charged to the default payment method of the account. That has to be a card or another method that pays at once: with a bank debit as the default, the create fails before anything is charged.

Every order is sent with a key of its own. If it gets no clear answer (a dropped connection, a server error), the provider asks again with the same key for about two minutes, which never orders a second app. If that doesn't help, `terraform apply` ends with a warning, and the resource stays in the state without an `id`. Run `terraform apply` again a few minutes later: it finds the app if it was ordered, and orders it if it wasn't. Until the panel knows, plans stop with an error that says so. Don't remove the resource from the state before that, because the key is kept there.

Provider releases before 0.5.3 sent no key. With those, look in the panel after a lost answer, or the app is ordered and charged twice.

Older provider releases reported an app that was slow to start as failed, and Terraform marked it as tainted. If a plan says `is tainted, so must be replaced` for an app you want to keep, run `terraform untaint headpat_app.api` before you apply.

## Changing the tier

The app keeps its data and its address. A tier with a higher price is charged to the saved payment method right away, for the rest of the billing period. A lower price applies from the next period. If the payment needs your confirmation or a bank debit is still on its way, the apply fails and says so, and the app moves to the new tier by itself once the payment has arrived.

The name and the tier can also be changed in the panel. The next plan then shows the difference and would set them back, so change them in the configuration too.

## Replacing

Another `template` or `slug` replaces the app: a new, empty one is ordered and charged, and the old one is cancelled at the end of its billing period. The old app keeps its slug until then. A plan with another `template` and the same `slug` is therefore refused. With `-replace`, change or leave out `slug` yourself, or the old app is cancelled and the new order fails.

## Attribute reference

- `id` (String) App id.
- `status` (String) Lifecycle status, e.g. `provisioning`, `running`, `stopped`, `draft`.
- `hostname` (String) The app's default hostname. Databases and caches are reached under it on `database_port`.
- `database_port` (Number) Port of a database or cache on its hostname. Null for other apps.
- `checkout_url` (String) Empty for API orders, which are charged to the saved payment method.

## Import

```bash
terraform import headpat_app.api <app-id>
```
