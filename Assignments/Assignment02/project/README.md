# Assignment 02: Multi-Tier Web Stack (Terraform + Nginx)

## Architecture Overview
```mermaid
flowchart TD
  client[Client] -->|HTTPS 443| igw[Internet Gateway]
  igw --> nginx[Nginx proxy]
  nginx -->|HTTP 80| web1[web-1 primary]
  nginx -->|HTTP 80| web2[web-2 primary]
  nginx -->|HTTP 80| web3[web-3 backup]
```

## Prerequisites
GitHub Codespace, AWS CLI, Terraform, SSH key `~/.ssh/id_ed25519`, region ap-southeast-1.

## Deployment
    cp terraform.tfvars.example terraform.tfvars
    terraform init
    terraform plan -out=assignment02.tfplan
    terraform apply assignment02.tfplan

## Networking
The VPC is defined in root `main.tf`. Its ID and default route table ID are passed to the networking module, which creates the public subnet, Internet Gateway and the `0.0.0.0/0` route through that gateway.

## Modules
| Module | Inputs | Outputs |
|---|---|---|
| networking | vpc_id, default_route_table_id, subnet_cidr_block, availability_zone, env_prefix | vpc_id, subnet_id, igw_id, route_table_id |
| security | vpc_id, env_prefix, my_ip | nginx_sg_id, backend_sg_id |
| webserver | env_prefix, instance_name, instance_type, ami_id, availability_zone, subnet_id, security_group_id, public_key, script_path, instance_suffix, common_tags | instance_id, public_ip, private_ip |

## Security Groups
- Nginx: SSH 22 from Codespace /32; HTTP 80 and HTTPS 443 from anywhere.
- Backends: SSH 22 from Codespace /32; HTTP 80 only from the Nginx security group.

## Backend Configuration
The `upstream backend_servers` block uses private IPs. web-1 and web-2 are primaries; web-3 has the `backup` flag. Final config: `scripts/nginx.conf.final`.

## Features
Self-signed HTTPS, HTTP redirect, caching, custom 404/502/503 pages, rate limit of 5 requests/s (burst 5, status 429), health check script `scripts/health-check.sh`.

## Tests
Load balancing via `/backend-check`, cache MISS then HIT, failover to web-3, error pages, HTTP 429, health alert and recovery.

## Logs
`/var/log/nginx/access.log`, `/var/log/nginx/error.log`, `~/health.log`, `/var/log/cloud-init-output.log`.

## Troubleshooting
- 502: check that httpd is active and the upstream private IPs are correct.
- SSH timeout: the Codespace IP changed; run `terraform apply` again.

## Backup Test and Limitation
With both primaries stopped, web-3 served requests, proving backend failover. The single proxy in one Availability Zone is still a single point of failure.
