variable "subscription_id" {
  description = "ID de la suscripción de Azure"
  type        = string
}

variable "azure_region" {
  description = "Región de Azure donde se desplegará la infraestructura"
  type        = string
  default     = "eastus"
}

variable "tamano_vm" {
  description = "Tamaño de la máquina virtual Linux"
  type        = string
  default     = "Standard_B1s"
}

variable "ssh_public_key_path" {
  description = "Ruta local a la llave pública SSH"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}
