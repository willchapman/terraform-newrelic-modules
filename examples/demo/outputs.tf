output "policy_id" {
  value = module.policy.id
}

output "condition_ids" {
  value = merge(
    { for k, id in module.windows.condition_ids : "windows_${k}" => id },
    merge([for m in module.ubuntu : { for k, id in m.condition_ids : "ubuntu_${k}" => id }]...),
    merge([for m in module.rds : { for k, id in m.condition_ids : "rds_${k}" => id }]...),
    merge([for m in module.ebs : { for k, id in m.condition_ids : "ebs_${k}" => id }]...),
  )
}
