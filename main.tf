# 1. Bloque de Configuración de Terraform (Bloqueo de versiones)
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# 2. Proveedor (Provider)
provider "azurerm" {
  features {}
  # Nota: Al usar 'az login' en la terminal, Terraform detecta automáticamente tu suscripción activa.
  # Si necesitas forzar una específica, usa la variable de entorno ARM_SUBSCRIPTION_ID para no exponerla aquí.
}

# 3. Grupo de Recursos
resource "azurerm_resource_group" "rg_techustart" {
  name     = "rg-techustart-dev"
  location = var.azure_region

  tags = {
    Name        = "TechUStart-RG"
    Environment = "Development"
  }
}

# 4. Red Básica (VNet, Subred e IP Pública)
resource "azurerm_virtual_network" "vnet_techustart" {
  name                = "vnet-techustart-dev"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name

  tags = {
    Name = "TechUStart-VNet"
  }
}

resource "azurerm_subnet" "subnet_techustart" {
  name                 = "subnet-techustart-web"
  resource_group_name  = azurerm_resource_group.rg_techustart.name
  virtual_network_name = azurerm_virtual_network.vnet_techustart.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "public_ip_vm" {
  name                = "pip-techustart-vm"
  resource_group_name = azurerm_resource_group.rg_techustart.name
  location            = azurerm_resource_group.rg_techustart.location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    Name = "TechUStart-PublicIP"
  }
}

# 5. Grupo de Seguridad de Red (NSG - Menor privilegio: solo puerto 80 HTTP)
resource "azurerm_network_security_group" "nsg_web" {
  name                = "nsg-techustart-web"
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name

  security_rule {
    name                       = "permitir_http_entrante"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    Name = "TechUStart-NSG-Web"
  }
}

# 6. Interfaz de Red (NIC) y Asociación con NSG
resource "azurerm_network_interface" "nic_vm" {
  name                = "nic-techustart-vm"
  location            = azurerm_resource_group.rg_techustart.location
  resource_group_name = azurerm_resource_group.rg_techustart.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet_techustart.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.public_ip_vm.id
  }

  tags = {
    Name = "TechUStart-NIC"
  }
}

resource "azurerm_network_interface_security_group_association" "nic_nsg_assoc" {
  network_interface_id      = azurerm_network_interface.nic_vm.id
  network_security_group_id = azurerm_network_security_group.nsg_web.id
}

# 7. Máquina Virtual Linux con Automatización (custom_data en Base64)
resource "azurerm_linux_virtual_machine" "vm_web_server" {
  name                = "vm-techustart-web"
  resource_group_name = azurerm_resource_group.rg_techustart.name
  location            = azurerm_resource_group.rg_techustart.location
  size                = var.tamano_vm
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.nic_vm.id,
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(var.ssh_public_key_path)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(<<-EOF
    #!/bin/bash
    sudo apt update && sudo apt install apache2 -y
    sudo systemctl enable apache2
    sudo systemctl start apache2
    echo "<h1>Servidor Web TechUStart desplegado con Terraform</h1>" | sudo tee /var/www/html/index.html
  EOF
  )

  tags = {
    Name = "TechUStart-WebServer"
  }
}

# 8. Output (Imprimir IP Pública en terminal)
output "direccion_ip_publica_vm" {
  description = "Dirección IP pública asignada al servidor web de TechUStart"
  value       = azurerm_public_ip.public_ip_vm.ip_address
}