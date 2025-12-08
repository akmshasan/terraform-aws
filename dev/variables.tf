variable "cidr_block" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "user_keys" {
  description = "Map of usernames to their SSH public keys"
  type        = map(string)
  default = {
    # "alice"   = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC... alice@example.com"
    # "bob"     = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC... bob@example.com"
    # "charlie" = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC... charlie@example.com"
    "shafiul" = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDcROCHIKvobqaMIEnLNxKlRfhSMowZIzI2Rh21aVI8zNYnWbaTEaK/B3XIuSaDigvPaD25/aBIcqjI1sLSIrmdWVLzmObjgF+y0/A8dJGzV71O7QQLfuZUbYV+itWqFslFXzKf1Ac8xRal6bAIr3cyJya3mHl5LKdIp6quTMYhpSaSwMh5QE5Zs7pxJwQ4ax/tfL5ysplDkvaIfvSveSEcznzbfZscYY/nrxvD6G1iNJjmF4Hc+KhM534gnVIXmaNuyJXyNWr/Ug8DUu6oOwYBH6vbbKDEGD3h/TosQjyD0pC+8lkg1hV1gEGyzVNyxtLTGWo54fpADpM2JTvz4nnKGYbmO5pUgC5DcnGRW/4xqFvfKwp0EIy5SHvRSTsM06vIKxzQ2743Wa85V3FfC7bwnbxsjA/p8pmvmT6Sef0RTkUqBSBsvXNIKgxWq3pcFGO8G3zZ1f6Gd3y18vWhJcl2vi1ECuHIkQwT/QWllR6C1kFGp3XEdcK6eUD0GtwlW8k= Saikot@DESKTOP-DEN5C8L"
  }
}

variable "server_access" {
  description = "Map of server names to list of users who should have access"
  type        = map(list(string))
  default = {
    "bastion" = ["shafiul", ] # All users
    # "web-server"     = ["alice", "bob"]            # Web team
    # "db-server"      = ["alice"]                   # DBA only
    # "windows-server" = ["alice", "bob"]            # Windows admin team
  }
}

variable "ami_configs" {
  description = "Map of AMI configurations for different use cases"
  type = map(object({
    owner          = optional(string, "amazon")
    name_pattern   = string
    architecture   = optional(string, "x86_64")
    virtualization = optional(string, "hvm")
    default_user   = optional(string, "ec2-user")
    os_type        = optional(string, "linux") # linux or windows
  }))
  default = {
    amazon_linux_2023_x86 = {
      name_pattern = "al2023-ami-*-x86_64"
      architecture = "x86_64"
      default_user = "ec2-user"
      os_type      = "linux"
    }
    amazon_linux_2023_arm = {
      name_pattern = "al2023-ami-*-arm64"
      architecture = "arm64"
      default_user = "ec2-user"
      os_type      = "linux"
    }
    ubuntu_22_04_x86 = {
      owner        = "099720109477" # Canonical
      name_pattern = "ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-*-server-*"
      architecture = "x86_64"
      default_user = "ubuntu"
      os_type      = "linux"
    }
    ubuntu_22_04_arm = {
      owner        = "099720109477" # Canonical
      name_pattern = "ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-*-server-*"
      architecture = "arm64"
      default_user = "ubuntu"
      os_type      = "linux"
    }
    rhel_9_x86 = {
      owner        = "309956199498" # Red Hat
      name_pattern = "RHEL-9.*-x86_64-*"
      architecture = "x86_64"
      default_user = "ec2-user"
      os_type      = "linux"
    }
    debian_12_x86 = {
      owner        = "679593333241" # Debian
      name_pattern = "debian-12-amd64-*"
      architecture = "x86_64"
      default_user = "admin"
      os_type      = "linux"
    }
    windows_2022_x86 = {
      owner        = "801119661308" # Microsoft
      name_pattern = "Windows_Server-2022-English-Full-Base-*"
      architecture = "x86_64"
      default_user = "Administrator"
      os_type      = "windows"
    }
  }
}
