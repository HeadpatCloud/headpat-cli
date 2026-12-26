# headpat_domain_rules

The redirect rules of a domain and the names they are on. One resource holds everything of one domain, because the order of the rules matters: the first one that fits decides.

Redirect rules are in early access. Without it the API answers `FORBIDDEN`.

```hcl
resource "headpat_domain_rules" "old_shop" {
  domain = "example.com"
  names  = ["example.com", "www.example.com"]

  # The blog stays where it is.
  rule {
    stay = true
    condition {
      field = "path"
      op    = "startsWith"
      value = "/blog"
    }
  }

  rule {
    target = "https://example.nl/"
    condition {
      field  = "language"
      op     = "is"
      values = ["nl"]
    }
  }

  rule {
    target    = "https://example.org"
    keep_path = "whole"
    status    = 301
  }
}
```

The resource owns the whole list. Rules and names someone adds in the panel or with the CLI go with the next apply, and a name that is taken out of `names` loses its rules and gets its old DNS records back. An A record that led to us before the name was in `names` goes too.

The API key needs `dns:read`, `dns:write` and `dns:delete`. A domain without a DNS zone here also needs `domains:read` and `domains:write`.

## Names and DNS

A rule only works on a name that leads to us. The panel writes the A record of every name in `names` itself, so don't declare it as a `headpat_dns_record` too. Before anything is written the provider looks at what is there, and stops when the configuration leaves one of these open:

- A name has a website record already, or gets one from a wildcard: set `replace_records`.
- Other names use its address, such as a `www` that is a CNAME: set `followers`, or add them to `names`.
- Mail goes to its address: set `mail`.
- A wildcard record would no longer answer for it: set `wildcard`.

When the DNS of a domain is at another provider, nothing is changed there. The apply succeeds with a warning that names the A record to add.

A new name works with http at once. Its certificate for https usually takes some minutes; until then the apply shows a warning and `name_status` says `certificate`. Neither is an error, and the panel goes on by itself.

## Argument reference

- `domain` (String, Required) The domain, or the name of a DNS zone. Another domain replaces the resource.
- `names` (Set of String, Required) The names the rules are on. Wildcards aren't possible.
- `replace_records` (Boolean, Optional) Replaces the website records a name has now (A, AAAA, CNAME, ALIAS). Without it they are an error. They come back when the name is taken off.
- `followers` (String, Optional) What becomes of names that use the address of one of `names`: `keep` leaves the old address there, `turn_on` gives them the rules too. The ones that came along only show in `name_status`.
- `mail` (String, Optional) Mail that goes to the address of one of `names`: `keep` leaves it where it is, `none` says there is no mail.
- `wildcard` (String, Optional) What a wildcard record no longer answers once a name has a record of its own: `keep` copies its records there, `drop` goes without.
- `rule` (Block List, Optional) The rules, first to last, see below.

### rule

Values have to be in their one right form, such as `https://example.org` and not `example.org`. The error names the right form.

- `target` (String) Full address visitors are sent to. `$1` to `$5` insert what the first to fifth `*` of a `pattern` caught. Either this or `stay`.
- `stay` (Boolean) `true` makes the rule an exception: visits that fit are left alone, and no rule below applies.
- `name` (String, Optional) A label, without spaces around it.
- `enabled` (Boolean, Optional) Default `true`.
- `hosts` (List of String, Optional) Only on these names. Without it on every name.
- `keep_path` (String, Optional) What of the page they asked for is added to the target: `none` (default), `whole`, or `rest`, which is what comes after a `startsWith` path.
- `keep_query` (String, Optional) Which parameters are passed on: `all` (default), `none`, `only` or `except` the ones in `query_names`.
- `query_names` (List of String, Optional) For `only` and `except`. A `*` at the end stands for any ending, such as `utm_*`.
- `status` (Number, Optional) `302` temporary (default), `301` permanent, `307` and `308` the same with sent forms. A rule that looks at language, device or website can't be permanent.
- `condition` (Block List, Optional) What has to be true, all of them together:

| `field` | `op` | Also set |
| --- | --- | --- |
| `path` | `is`, `startsWith`, `pattern` (with `*`) | `value`, optionally `match_case` |
| `query` | `is`, `isNot` | `name`, `value` |
| `query` | `present`, `absent` | `name` |
| `language` | `is`, `isNot` | `values`, such as `["nl", "de-at"]` |
| `device` | `is`, `isNot` | `value`: `ios`, `android` or `phone` |
| `comesFrom` | `is`, `isNot` | `values`, such as `["partner.example"]` |
| `scheme` | `is` | `value`: `http` or `https` |

## Attribute reference

- `name_status` (Map of String) How each name stands: `works`, `certificate` (works with http, https is on its way), `in_line` (waits for its turn to get one), `waiting_dns` (its A record is still missing at the other DNS provider), `elsewhere` (its DNS leads somewhere else, it comes off after 7 days), `paused`, `locked` (stopped by our staff), `stopped` (our staff stopped the rules of everybody), `turning_off`, `other_route`, `dns_failed` or `unreachable`. The domain's Rules page in the panel says more.

## When the API key ends

Rules and names of a key that belongs to the account's owner stay when it expires or is revoked. What a team member's key added ends with their access, so use a key of the owner. A rule that stopped this way shows as `enabled = false`, and the next apply with a valid key starts it again.

## Import

```bash
terraform import headpat_domain_rules.old_shop example.com
```

A domain that has rules already has to be imported before the first apply.
