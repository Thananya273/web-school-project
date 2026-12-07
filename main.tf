terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}


module "networking" {
  source       = "./modules/networking"
  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
  aws_region   = var.aws_region
}

module "security" {
  source       = "./modules/security"
  project_name = var.project_name
  vpc_id       = module.networking.vpc_id
}

module "database" {
  source             = "./modules/database"
  project_name       = var.project_name
  private_subnet_ids = module.networking.db_subnet_ids
  db_sg_id           = module.security.rds_sg_id
  db_name            = var.db_name
  db_username        = var.db_username
  db_password        = var.db_password
}

module "cdn_alb" {
  source              = "./modules/cdn_alb"
  project_name        = var.project_name
  vpc_id              = module.networking.vpc_id
  public_subnet_ids   = module.networking.public_subnet_ids
  alb_sg_id           = module.security.alb_sg_id
  acm_certificate_arn = var.acm_certificate_arn
}

module "compute" {
  source               = "./modules/compute"
  project_name         = var.project_name
  private_subnet_ids   = module.networking.private_subnet_ids
  ec2_sg_id            = module.security.ec2_sg_id
  iam_instance_profile = module.security.ec2_instance_profile_name
  target_group_arn     = module.cdn_alb.target_group_arn
  wordpress_ami_id     = var.wordpress_ami_id
  db_endpoint          = module.database.db_endpoint
  db_name              = var.db_name
  db_username          = var.db_username
  db_password          = var.db_password
}
