# app/models/iam_permissions.rb
module IamPermissions
  # IAM-style permission catalog for the app.
  # service:action pattern, similar to AWS "service:Action".
  #
  # These keys are what you attach to Roles.
  # Ability reads some of them already (dashboard:view, users:read, etc).
  DEFINITIONS = {
    # ───────────── Dashboard ─────────────
    "dashboard:view" => {
      label:    "View dashboard",
      category: "Dashboard",
      description: "Can view the restaurant level dashboard and KPIs."
    },

    # ───────────── Users / Staff ─────────────
    "users:read" => {
      label:    "List and view staff",
      category: "Users",
      description: "Can list and view staff who belong to this restaurant."
    },
    "users:create" => {
      label:    "Invite staff",
      category: "Users",
      description: "Can invite or create new staff accounts for this restaurant."
    },
    "users:update" => {
      label:    "Edit staff",
      category: "Users",
      description: "Can edit staff profile and details for this restaurant."
    },
    "users:delete" => {
      label:    "Remove staff",
      category: "Users",
      description: "Can remove staff membership from this restaurant."
    },

    # ───────────── Menu / Items ─────────────
    "menu:read" => {
      label:    "View menu",
      category: "Menu",
      description: "Can view menu, categories, and items."
    },
    "menu:manage" => {
      label:    "Manage menu",
      category: "Menu",
      description: "Can create, update, and archive menu items and categories."
    },

    # ───────────── Orders / Tickets ─────────────
    "orders:read" => {
      label:    "View orders",
      category: "Orders",
      description: "Can list and view orders for this restaurant."
    },
    "orders:update" => {
      label:    "Update orders",
      category: "Orders",
      description: "Can update order status, mark as served, cancel, or refund."
    },

    # ───────────── Reports / Analytics ─────────────
    "reports:view" => {
      label:    "View reports",
      category: "Reports",
      description: "Can view sales, operations, and performance reports."
    },

    # ───────────── Billing / Subscription ─────────────
    "billing:view" => {
      label:    "View billing",
      category: "Billing",
      description: "Can view subscription, invoices, and payment history."
    },
    "billing:update" => {
      label:    "Manage billing",
      category: "Billing",
      description: "Can update plan, payment method, or billing settings."
    }
  }.freeze

  def self.keys
    DEFINITIONS.keys
  end

  def self.definition_for(key)
    DEFINITIONS[key]
  end

  def self.categories
    DEFINITIONS.values.map { |h| h[:category] }.uniq
  end
end