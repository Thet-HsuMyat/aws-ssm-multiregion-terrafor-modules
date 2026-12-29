# pov-s25 — Multi-Region SSM Hub & Spoke with Terraform Modules

Same design as **pov-s25**, rebuilt with **reusable modules** and **one root / one state / one apply**.

- Every region: hub VPC with `ssm`, `ssmmessages` and `ec2messages` interface endpoints, plus 2 spoke VPCs with 1 instance each.
- Singapore only: an `s3` interface endpoint. Tokyo, Ireland and Sydney spokes download the SSM agent through it over cross-region peering.
- No IGW, NAT or public IP. Private hosted zones resolve service names to the endpoint IPs.

## Layout
```text
main.tf                       calls the modules (4 regions + 3 cross-region links)
providers.tf                  one aws provider per region (configured ONLY here)
outputs.tf
modules/
  region/                     everything ONE region needs
    network.tf                hub + spokes (for_each over var.spokes) + peering + routes
    security-groups.tf        hub endpoint SG, spoke SGs
    endpoints.tf              interface endpoints (+ s3 when enable_s3_endpoint)
    dns.tf                    private hosted zones, A records, spoke associations
    iam.tf, instances.tf      SSM role + one instance per spoke
    templates/                install-ssm-agent.sh.tftpl (user_data)
  remote-spoke-access/        connects one region's spokes to the central hub
    main.tf                   peering + accepter, routes, SG rules, s3 zone association
```

##  what changed

| without modules | with modules |
|---|---|
| 3 copied folders (`singapore/`, `tokyo/`, `ireland/`) | `modules/region` called 3 times |
| `spoke1_*` / `spoke2_*` copied resources | `for_each = var.spokes` (add a spoke = add one map entry) |
| Copied Tokyo + Ireland + Sydney cross-region files | `modules/remote-spoke-access` called twice |
| `terraform_remote_state` reading local state files | Module outputs passed directly (`module.singapore.hub`) |
| 4 states, manual apply order | 1 state, Terraform works out the order |
| All Singapore zones shared with remote spokes | Only the `s3` zone (`shared_zones = ["s3"]`) |
| `region` variable | Read from the provider (`data.aws_region.current`) |

## Deploy
```bash
terraform init
terraform plan      ##248
terraform apply
terraform output session_manager_commands
```
Destroy: `terraform destroy`.

The user_data `wget` uses `--timeout=10 --tries=1` and retries for 30 min. Tokyo and Ireland instances may boot before the cross-region peering is ready; they keep retrying and pick up the path once it exists.
