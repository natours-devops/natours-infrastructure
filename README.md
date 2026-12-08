# Natours Terraform stack outputs

The infrastructure root uses local state at `iac/terraform.tfstate`. The [persistent DNS and TLS root](persistent/README.md) uses its own state at `iac/persistent/terraform.tfstate`.

## Handoff to cluster bootstrap

The operator or pipeline that owns the states reads the five `iac/` outputs below and passes them as string input variables to the [cluster-bootstrap root](cluster-bootstrap/README.md). The bootstrap runner uses its own state and receives only those values. The persistent stack outputs are available for a later application deployment. [Terraform output command](https://developer.hashicorp.com/terraform/cli/commands/output)

| Source root | Output | Use |
|---|---|---|
| `iac/` | `eks_cluster_name` | Select the EKS cluster for AWS authentication. |
| `iac/` | `eks_cluster_endpoint` | Connect to the Kubernetes API. |
| `iac/` | `eks_cluster_certificate_authority_data` | Verify the API server's TLS certificate. Pass it through as base64 and decode it once if a consumer expects PEM. |
| `iac/` | `vpc_id` | Identify the cluster's VPC. |
| `iac/` | `aws_region` | Configure AWS lookups and EKS authentication for the cluster's region. |
| `iac/persistent/` | `hosted_zone_id` | Identify the public Route 53 zone. |
| `iac/persistent/` | `acm_certificate_arn` | Identify the issued TLS certificate for an ALB in `us-east-1`. |

After a successful apply has recorded the outputs in each source state, read the individual strings. For example, run these commands from the workspace root and use the same pattern for the other output names.

```sh
terraform -chdir=iac output -raw eks_cluster_name
terraform -chdir=iac/persistent output -raw hosted_zone_id
```

The handoff can supply the strings through `TF_VAR_<output_name>` environment variables or a generated `.tfvars.json` file passed with `-var-file`. Stop before planning bootstrap if any required output is missing. Read the outputs again before each bootstrap run so a recreated cluster supplies its current endpoint and CA data. The persistent zone and issued certificate keep their existing values across EKS replacements. [EKS cluster API reference](https://docs.aws.amazon.com/eks/latest/APIReference/API_DescribeCluster.html)

For an existing EKS deployment, the new root outputs become readable once an approved apply records them in state. The persistent certificate ARN is available after Stage B completes certificate validation.
