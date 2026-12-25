# headpat_dns_record

One record set in a zone: every value of a given name and type. Creating or updating the resource replaces the whole set. `local.example_zone_id` comes from the [`headpat_dns_zones`](../data-sources/dns_zones.md) data source.

```hcl
resource "headpat_dns_record" "www" {
  zone_id = local.example_zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  values  = ["203.0.113.4", "203.0.113.5"]
}

resource "headpat_dns_record" "spf" {
  zone_id = local.example_zone_id
  name    = "example.com"
  type    = "TXT"
  values  = ["\"v=spf1 -all\""]
}
```

## Argument reference

- `zone_id` (String, Required, forces replacement) The zone.
- `name` (String, Required, forces replacement) Record name, e.g. `www.example.com`. A name outside the zone is taken as relative to it: `www`, or `@` for the zone itself. A trailing dot is accepted.
- `type` (String, Required, forces replacement) One of `A`, `AAAA`, `CAA`, `CNAME`, `MX`, `SRV`, `TLSA`, `TXT`.
- `values` (List of String, Required) Record contents. TXT values must be quoted as they appear in a zone file. If the panel stores them in another order or with a dot behind a host name, no plan shows that as a change.
- `ttl` (Number, Optional, default `3600`) Seconds, 60 to 86400.

A zone with DNSSEC can't have a `CNAME` for the zone itself. If its target is an app in the panel, the panel stores an `A` record instead and the apply fails with that address: use it with `type = "A"`.

## Attribute reference

- `id` (String) `<zone-id>/<name>/<type>`.

## Import

```bash
terraform import headpat_dns_record.www <zone-id>/www.example.com/A
```
