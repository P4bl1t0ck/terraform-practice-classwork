# terraform-practice-classwork

Laboratorio de Terraform (TechUStart): despliega un servidor web básico en Azure.

> English version: [README.md](README.md)

## Qué crea (8 recursos)

- Grupo de recursos
- Red virtual y subred
- IP pública estática
- Grupo de seguridad de red (NSG), solo entrada por el puerto 80 (HTTP)
- Interfaz de red, asociada al NSG
- VM Linux Ubuntu 22.04 (imagen de Canonical) con `custom_data` en Base64 que instala Apache

El output `direccion_ip_publica_vm` imprime la IP pública del servidor.

## Requisitos

- Terraform >= 1.5.0
- Azure CLI con sesión iniciada (`az login`)
- Una llave pública SSH (ruta por defecto: `~/.ssh/id_rsa.pub`)

## Variables

| Variable | Valor por defecto | Descripción |
|---|---|---|
| `subscription_id` | ninguno (obligatoria) | ID de la suscripción de Azure |
| `azure_region` | `eastus` | Región de Azure |
| `tamano_vm` | `Standard_B1s` | Tamaño de la VM |
| `ssh_public_key_path` | `~/.ssh/id_rsa.pub` | Ruta a la llave pública SSH |

## Uso

```bash
az login
terraform init
terraform validate
terraform plan  -var="subscription_id=TU_ID"   # debe decir 8 to add
terraform apply -var="subscription_id=TU_ID"
# abre en el navegador la IP que imprime el output y verás la página de Apache
terraform destroy -var="subscription_id=TU_ID"  # para no gastar créditos
```

Si la región falla, agrega `-var="azure_region=eastus2"`.

Nunca subas `*.tfstate`, `*.tfvars` ni `.terraform/` (ya están en `.gitignore`).
