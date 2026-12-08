# Persistent DNS and TLS for `natours.app`

This Terraform root owns a public Route 53 hosted zone and a non-exportable ACM public certificate for `natours.app` and `*.natours.app`. The certificate is requested in `us-east-1` for use by an Application Load Balancer HTTPS listener in the same region. The hosted zone and certificate both have `prevent_destroy` protection. [AWS ALB certificate documentation](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/https-listener-certificates.html)

## Initialize

Run the commands below from `iac/persistent/`. Use Terraform 1.5 or later within the 1.x series and AWS credentials for the intended account.

```sh
cd iac/persistent
aws sts get-caller-identity --region us-east-1
terraform init
terraform validate
```

The existing `iac/` root uses Terraform's default local backend. This root explicitly uses its own local state at `iac/persistent/terraform.tfstate`. Use this directory for all Phase 1 operations and keep a secure backup of its state for future runs. Git ignores local state, saved plans, environment files, and variable files in this root.

## Preflight and manual cleanup

Before the first creation, use the same AWS profile for the CLI checks and Terraform. Check for the old hosted zone and matching ACM certificates.

```sh
aws route53 list-hosted-zones-by-name --region us-east-1 \
  --dns-name natours.app \
  --query 'HostedZones[?Name==`natours.app.`].{Id:Id,Private:Config.PrivateZone}'

aws acm list-certificates --region us-east-1 \
  --includes 'keyTypes=RSA_1024,RSA_2048,RSA_3072,RSA_4096,EC_prime256v1,EC_secp384r1,EC_secp521r1' \
  --query 'CertificateSummaryList[?DomainName==`natours.app` || DomainName==`*.natours.app` || contains(SubjectAlternativeNameSummaries || `[]`, `natours.app`) || contains(SubjectAlternativeNameSummaries || `[]`, `*.natours.app`)].{Arn:CertificateArn,Domain:DomainName,Status:Status}'
```

1. In the Route 53 console, identify the old public `natours.app` hosted zone by its ID and save a copy of any records you may need later. If DNSSEC is enabled, remove the old DS record at the registrar and wait for it to expire before disabling signing in Route 53. Remove the old zone's custom records, then delete the zone. Route 53 removes its default NS and SOA records when it deletes the zone. Services that depend on the old zone can lose DNS resolution during the transition. [AWS instructions for deleting a public hosted zone](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/DeleteHostedZone.html)
2. In ACM, switch to **US East (N. Virginia)** and identify the previous certificate by its domains and ARN. If it is still associated with a service, coordinate its removal from that service before deleting it in ACM. [AWS instructions for deleting ACM certificates](https://docs.aws.amazon.com/acm/latest/userguide/gs-acm-delete.html)
3. Repeat the read-only checks. Proceed when the old public zone and matching certificate are gone. A private hosted zone may coexist. Route 53 allows duplicate public zones, so verify the results before the first apply. Preserve this root's state for subsequent runs so Terraform can continue managing the resources it creates.

## Stage A — Create the public hosted zone

Use resource targeting once to create the zone before requesting the certificate. Review the plan and confirm it proposes creation of only `aws_route53_zone.public` before applying it.

```sh
terraform plan -target=aws_route53_zone.public -out=route53.tfplan
terraform apply route53.tfplan
terraform output -json name_servers
```

### Delegate the domain at Name.com

1. Sign in to Name.com and open **My Domains**.
2. Select **natours.app** and open **Manage Nameservers** under **Domain Actions**.
3. Clear the existing entries using **Delete All** or remove them individually.
4. Enter each of the four Terraform output values in **Add Nameserver** and click **Add** after each entry.
5. Click **Save Changes**. [Name.com nameserver instructions](https://www.name.com/support/articles/205934547-changing-nameservers-for-dns-management)

Check that the public delegation lists the same four servers as the Terraform output and that public resolvers return the new zone. If an old DNSSEC DS record remains at the registrar, clear the stale DS for the previous DNS provider before proceeding.

```sh
dig +trace natours.app NS
dig @1.1.1.1 natours.app NS +short
dig @8.8.8.8 natours.app NS +short
```

Allow cached delegation to expire if the answers still show the old servers. ACM checks DNS publicly, so the new Route 53 zone must be authoritative before it can validate the certificate. [AWS ACM DNS validation documentation](https://docs.aws.amazon.com/acm/latest/userguide/dns-validation.html)

## Stage B — Request and validate the certificate

Run a full plan and confirm it retains the existing zone and creates the ACM request, validation CNAME, and certificate validation resource. Apply the reviewed plan.

```sh
terraform plan -out=acm.tfplan
terraform apply acm.tfplan
terraform output
```

ACM provides one shared CNAME for the apex and wildcard. Terraform creates it and waits for issuance before exposing `acm_certificate_arn`. If the wait times out, verify the public delegation and the ACM CNAME in Route 53, then generate and apply a fresh full plan. Keep the CNAME in place for ACM renewal. [AWS ACM DNS validation documentation](https://docs.aws.amazon.com/acm/latest/userguide/dns-validation.html)

The outputs are `hosted_zone_id`, `hosted_zone_name`, `name_servers`, and `acm_certificate_arn`. Use full plans for subsequent runs. EKS operations use the separate `iac/` root, so the existing hosted zone and issued certificate can be reused across cluster deployments.
