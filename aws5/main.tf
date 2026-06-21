module "iam" {
  source = "./modules/iam"
}

module "vpc" {
  source = "./modules/vpc"
}

module "security-group"{
  source = "./modules/security-group"
  
  my_vpc_id = module.vpc.vpc_id
  my_vpc_cidr = module.vpc.my_vpc_cidr
}

module "alb"{
  source = "./modules/alb"
 
  sg_alb_id = module.security-group.sg_alb_id 
  my_vpc_id = module.vpc.vpc_id

  public_subnet1_id = module.vpc.public_subnet1_id
  private_subnet1_id = module.vpc.private_subnet1_id
  
  public_subnet2_id = module.vpc.public_subnet2_id
  private_subnet2_id = module.vpc.private_subnet2_id
}

module "asg"{
  source = "./modules/auto-scaling"

  sg_ec2_id = module.security-group.sg_ec2_id
  tg_arn = module.alb.tg_arm

  private_subnet1_id = module.vpc.private_subnet1_id
  private_subnet2_id = module.vpc.private_subnet2_id  
}

module "s3"{
  source = "./modules/s3"
}

module "cdn"{
  source = "./modules/cloudfront"
 
  s3_bucket_regional_domain_name = module.s3.s3_bucket_regional_domain_name
  my_alb_dns_name = module.alb.my_alb_dns_name
  s3_bucket_id = module.s3.s3_bucket_id
  s3_bucket_arn = module.s3.s3_bucket_arn
}
