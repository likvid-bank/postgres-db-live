locals {
  ske_project_id   = "47787660-94b9-4fb6-8bf7-53a90c41b26a"
  ske_cluster_name = "starterkit"

  postgres_project_id = "e6b5a5ef-6207-4eb2-94b8-be843e057999"
  postgres_instance_ids = {
    "ske-namespace-dev"  = "c9b57beb-f726-42cd-8c3a-1047b3ca96d4"
    "ske-namespace-prod" = "b5f0614d-6cff-4682-9778-0deab031d2e0"
    "ske-deep-dive-dev"  = "c9b57beb-f726-42cd-8c3a-1047b3ca96d4"
    "ske-deep-dive-prod" = "b5f0614d-6cff-4682-9778-0deab031d2e0"
  }

  platform_namespace = "devops-platform-shared-postgres"
  tenant_name        = replace("${var.workspace_identifier}_${var.project_identifier}", "-", "_")
  job_name           = substr("isolate-${var.platform_tenant_id}", 0, 63)
}

module "database" {
  source = "git::https://github.com/meshcloud/meshstack-hub.git//modules/stackit/postgres/buildingblock/modules/database?ref=865da316ac07c76c5a65b633a07cc53097a8cdc9"

  project_id    = local.postgres_project_id
  instance_id   = local.postgres_instance_ids[var.landing_zone_identifier]
  database_name = local.tenant_name
  username      = local.tenant_name
}

resource "kubernetes_secret_v1" "postgres" {
  metadata {
    name      = "postgres"
    namespace = var.platform_tenant_id
  }

  data = {
    SPRING_DATASOURCE_URL      = module.database.jdbc_url
    SPRING_DATASOURCE_USERNAME = module.database.username
    SPRING_DATASOURCE_PASSWORD = module.database.password
  }
}

resource "kubernetes_secret_v1" "isolate" {
  metadata {
    name      = local.job_name
    namespace = local.platform_namespace
  }

  data = {
    PGPASSWORD = module.database.password
  }
}

resource "kubernetes_job_v1" "isolate" {
  metadata {
    name      = local.job_name
    namespace = local.platform_namespace
  }

  spec {
    backoff_limit = 3

    template {
      metadata {}

      spec {
        restart_policy = "Never"

        container {
          name  = "psql"
          image = "postgres:17-alpine"

          command = [
            "psql", "--set=ON_ERROR_STOP=1",
            "--command=REVOKE ALL ON DATABASE \"${module.database.database}\" FROM PUBLIC",
            "--command=REVOKE ALL ON SCHEMA public FROM PUBLIC",
          ]

          env {
            name  = "PGHOST"
            value = module.database.host
          }
          env {
            name  = "PGPORT"
            value = tostring(module.database.port)
          }
          env {
            name  = "PGDATABASE"
            value = module.database.database
          }
          env {
            name  = "PGUSER"
            value = module.database.username
          }
          env {
            name  = "PGSSLMODE"
            value = "require"
          }
          env_from {
            secret_ref {
              name = kubernetes_secret_v1.isolate.metadata[0].name
            }
          }

          resources {
            requests = {
              cpu    = "50m"
              memory = "64Mi"
            }
            limits = {
              cpu    = "200m"
              memory = "128Mi"
            }
          }
        }
      }
    }
  }

  wait_for_completion = true

  timeouts {
    create = "5m"
    update = "5m"
  }
}
