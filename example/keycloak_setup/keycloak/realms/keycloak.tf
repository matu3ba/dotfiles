resource "keycloak_realm" "realm_name" {
  realm   = var.keycloak_realm
  enabled = true

  attributes = {
    userProfileEnabled = true
  }

  # security_defenses header should be per client
  # security_defenses {
  #   headers {
  #     content_security_policy = "frame-src 'self'; frame-ancestors 'self' ${var.frontend_url}; object-src 'none';"
  #     x_frame_options         = "SAMEORIGIN"
  #     x_content_type_options  = "nosniff"
  #     x_xss_protection        = "1; mode=block"
  #     referrer_policy         = "no-referrer"
  #   }
  # }
}
resource "keycloak_openid_client" "cwo_web_client" {
  realm_id                     = keycloak_realm.realm_name.id
  client_id                    = var.keycloak_client_id
  name                         = var.keycloak_client_id
  enabled                      = true
  access_type                  = "PUBLIC"
  standard_flow_enabled        = true
  direct_access_grants_enabled = false

  valid_redirect_uris = [
    "${var.frontend_url}/*"
  ]

  web_origins = [
    var.frontend_url
  ]
}

resource "keycloak_user" "test_user" {
  realm_id   = keycloak_realm.realm_name.id
  username   = "testuser"
  enabled    = true
  email      = "testuser@example.com"
  first_name = "Test"
  last_name  = "User"

  initial_password {
    value     = var.test_user_password
    temporary = false
  }
  email_verified   = true
  required_actions = []
}

resource "keycloak_user_roles" "test_user_account_roles" {
  realm_id = keycloak_realm.realm_name.id
  user_id  = keycloak_user.test_user.id

  role_ids = [
    data.keycloak_role.account_view_profile.id,
    data.keycloak_role.account_manage_account.id,
  ]
}

resource "keycloak_realm_user_profile" "realm_name_profile" {
  realm_id = keycloak_realm.realm_name.id
  attribute {
    name         = "username"
    display_name = "Username"
    permissions {
      view = ["admin", "user"]
      edit = ["admin"]
    }
    annotations = {
      inputType = "text"
    }
  }

  attribute {
    name         = "email"
    display_name = "Email"
    permissions {
      view = ["admin", "user"]
      edit = ["admin"]
    }
    annotations = {
      inputType = "email"
    }
  }

  attribute {
    name         = "firstName"
    display_name = "First name"
    permissions {
      view = ["admin", "user"]
      edit = ["admin"]
    }
    annotations = {
      inputType = "text"
    }
  }

  attribute {
    name         = "lastName"
    display_name = "Last name"
    permissions {
      view = ["admin", "user"]
      edit = ["admin"]
    }
    annotations = {
      inputType = "text"
    }
  }
}

# reference existing default client roles
data "keycloak_openid_client" "account" {
  realm_id  = keycloak_realm.realm_name.id
  client_id = "account"
}
data "keycloak_role" "account_view_profile" {
  realm_id  = keycloak_realm.realm_name.id
  client_id = data.keycloak_openid_client.account.id
  name      = "view-profile"
}
data "keycloak_role" "account_manage_account" {
  realm_id  = keycloak_realm.realm_name.id
  client_id = data.keycloak_openid_client.account.id
  name      = "manage-account"
}
