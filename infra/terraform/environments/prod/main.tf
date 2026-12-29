locals {
  name = "shoplite-orders-prod"
  tags = { project = var.project, env = var.env, owner = var.owner, managed_by = "terraform" }
}

resource "random_password" "db" {
  length           = 24
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

module "networking" {
  source               = "../../modules/networking"
  name                 = local.name
  cidr                 = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  single_nat_gateway   = var.single_nat_gateway
  tags                 = local.tags
}

module "eks" {
  source              = "../../modules/eks"
  name                = local.name
  kubernetes_version  = var.kubernetes_version
  private_subnet_ids  = module.networking.private_subnet_ids
  node_instance_types = var.node_instance_types
  node_desired_size   = var.node_desired_size
  node_min_size       = var.node_min_size
  node_max_size       = var.node_max_size
  tags                = local.tags
}

module "database" {
  source                   = "../../modules/database"
  name                     = local.name
  private_subnet_ids       = module.networking.private_subnet_ids
  worker_security_group_id = module.eks.worker_security_group_id
  instance_class           = var.db_instance_class
  allocated_storage        = var.db_allocated_storage
  db_name                  = var.db_name
  db_username              = var.db_username
  db_password              = random_password.db.result
  tags                     = local.tags
}

module "ecr" {
  source          = "../../modules/ecr"
  repository_name = "shoplite-orders-prod"
  tags            = local.tags
}

module "secrets" {
  source               = "../../modules/secrets"
  name                 = local.name
  db_endpoint          = module.database.endpoint
  db_port              = module.database.port
  db_name              = var.db_name
  db_username          = var.db_username
  db_password          = random_password.db.result
  oidc_issuer_url      = module.eks.oidc_issuer_url
  namespace            = var.namespace
  service_account_name = var.service_account_name
  tags                 = local.tags
}
