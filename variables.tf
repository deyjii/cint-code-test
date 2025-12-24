variable "name" {
  type    = string
  default = "cint-code-test"
}

variable "vpc_cidr" {
  default = "10.1.0.0/16"
  type    = string
}

variable "newbits" {
  default = 8
  type    = number
}

variable "public_subnet_count" {
  default = 3
  type    = number
}

variable "private_subnet_count" {
  default = 3
  type    = number
}

variable "ami_id" {
  type    = string
  default = "ami-068c0051b15cdb816"
}

variable "instance_type" {
  default = "t2.nano"
  type    = string
}

variable "key_name" {
  type        = string
  default     = "my-key-pair"
  description = "Name of the existing EC2 key pair for SSH access"
}

variable "ssh_cidr" {
  type    = string
  default = "0.0.0.0/0"
}

variable "desired_capacity" {
  default = 2
  type    = number
}

variable "min_size" {
  default = 2
  type    = number
}

variable "max_size" {
  default = 4
  type    = number
}

variable "db_name" {
  type    = string
  default = "appdb"
}

variable "db_username" {
  type      = string
  default   = "admin"
  sensitive = true
}