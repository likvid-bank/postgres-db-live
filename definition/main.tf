data "meshstack_landingzone" "dev" {
  metadata = { name = "ske-namespace-dev" }
}

data "meshstack_landingzone" "prod" {
  metadata = { name = "ske-namespace-prod" }
}

data "meshstack_landingzone" "deep_dive_dev" {
  metadata = { name = "ske-deep-dive-dev" }
}

data "meshstack_landingzone" "deep_dive_prod" {
  metadata = { name = "ske-deep-dive-prod" }
}

resource "meshstack_building_block_definition" "postgres_db" {
  metadata = {
    owned_by_workspace = "devops-platform"
  }

  spec = {
    display_name = "Postgres DB"
    description  = "A PostgreSQL database on the shared instance of the landing zone, with its login in a Kubernetes Secret."
    target_type  = "TENANT_LEVEL"
    supported_platforms = [
      data.meshstack_landingzone.dev.ref,
      data.meshstack_landingzone.prod.ref,
      data.meshstack_landingzone.deep_dive_dev.ref,
      data.meshstack_landingzone.deep_dive_prod.ref,
    ]
  }

  version_spec = {
    draft      = true
    runner_ref = { uuid = "98520496-627d-43e6-82da-ce499179ff3f" }

    implementation = {
      terraform = {
        terraform_version = "1.12.5"
        repository_url    = "https://github.com/likvid-bank/postgres-db-live.git"
        repository_path   = "buildingblock"
        ref_name          = "69d7805718017aafcdbc63147cd965b2111bf566"
      }
    }

    inputs = {
      STACKIT_SERVICE_ACCOUNT_EMAIL = {
        display_name    = "STACKIT service account"
        type            = "STRING"
        assignment_type = "STATIC"
        argument        = jsonencode("ske-namespace-kt6i2pi8@sa.stackit.cloud")
        is_environment  = true
      }
      STACKIT_USE_OIDC = {
        display_name    = "STACKIT OIDC login"
        type            = "STRING"
        assignment_type = "STATIC"
        argument        = jsonencode("1")
        is_environment  = true
      }
      STACKIT_FEDERATED_TOKEN_FILE = {
        display_name    = "STACKIT federated token file"
        type            = "STRING"
        assignment_type = "STATIC"
        argument        = jsonencode("/var/run/secrets/workload-identity/azure/token")
        is_environment  = true
      }
      workspace_identifier = {
        display_name    = "Workspace"
        type            = "STRING"
        assignment_type = "WORKSPACE_IDENTIFIER"
      }
      project_identifier = {
        display_name    = "Project"
        type            = "STRING"
        assignment_type = "PROJECT_IDENTIFIER"
      }
      platform_tenant_id = {
        display_name    = "Namespace"
        type            = "STRING"
        assignment_type = "PLATFORM_TENANT_ID"
      }
      landing_zone_identifier = {
        display_name    = "Landing zone"
        type            = "STRING"
        assignment_type = "LANDING_ZONE_IDENTIFIER"
      }
      enable_audit = {
        display_name    = "Enable audit"
        description     = "Audit logging for the database."
        type            = "BOOLEAN"
        assignment_type = "USER_INPUT"
        default_value   = jsonencode(false)
        condition       = "input.landing_zone_identifier == 'ske-namespace-prod'"
      }
    }

    outputs = {
      summary = {
        display_name    = "Summary"
        type            = "STRING"
        assignment_type = "SUMMARY"
      }
    }
  }
}
