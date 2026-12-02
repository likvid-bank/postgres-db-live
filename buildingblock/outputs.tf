output "summary" {
  description = "Markdown summary shown in meshPanel after the run."
  value       = <<-EOT
    # PostgreSQL database `${module.database.database}`

    On the shared instance `${module.database.instance_name}`. Only clients inside the SKE cluster reach it.

    The Secret `postgres` in the namespace `${var.platform_tenant_id}` holds `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME` and `SPRING_DATASOURCE_PASSWORD`.
  EOT
}
