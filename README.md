# terraform-practice-classwork

Terraform lab (TechUStart): deploys a basic web server on Azure.

> Versión en español: [README.es.md](README.es.md) · Resumen en español más abajo.

## What it creates (8 resources)

- Resource group
- Virtual network and subnet
- Static public IP
- Network security group (only port 80 / HTTP inbound)
- Network interface, associated with the NSG
- Ubuntu 22.04 Linux VM (Canonical image) with `custom_data` in Base64 that installs Apache

The output `direccion_ip_publica_vm` prints the public IP of the server.

## Requirements

- Terraform >= 1.5.0
- Azure CLI, logged in (`az login`)
- An SSH public key (default path: `~/.ssh/id_rsa.pub`)

## Variables

| Variable | Default | Description |
|---|---|---|
| `subscription_id` | none (required) | Azure subscription ID |
| `azure_region` | `eastus` | Azure region |
| `tamano_vm` | `Standard_B1s` | VM size |
| `ssh_public_key_path` | `~/.ssh/id_rsa.pub` | Path to the SSH public key |

## Usage

```bash
az login
terraform init
terraform validate
terraform plan  -var="subscription_id=YOUR_SUBSCRIPTION_ID"   # 8 to add
terraform apply -var="subscription_id=YOUR_SUBSCRIPTION_ID"
# open the printed IP in a browser to see the Apache page
terraform destroy -var="subscription_id=YOUR_SUBSCRIPTION_ID"  # avoid spending credits
```

If the region fails, add `-var="azure_region=eastus2"`.

Never commit `*.tfstate`, `*.tfvars` or `.terraform/` (already in `.gitignore`).

## Resumen en español

Laboratorio de Terraform (TechUStart) que despliega un servidor web básico en Azure: grupo de recursos, red, IP pública, NSG con solo el puerto 80, interfaz de red y una VM Ubuntu con Apache instalado por `custom_data` en Base64. El output imprime la IP pública. Para los pasos completos, mira [README.es.md](README.es.md).
