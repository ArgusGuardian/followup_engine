# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2026_01_02_022015) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pgcrypto"
  enable_extension "plpgsql"

  create_table "brands", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "timezone", default: "UTC", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_brands_on_name"
  end

  create_table "campaign_steps", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "campaign_id", null: false
    t.uuid "template_id", null: false
    t.uuid "carrier_id", null: false
    t.integer "step_order", null: false
    t.integer "delay_value", default: 0, null: false
    t.string "delay_unit", default: "minutes", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["campaign_id", "step_order"], name: "index_campaign_steps_on_campaign_id_and_step_order", unique: true
    t.index ["campaign_id"], name: "index_campaign_steps_on_campaign_id"
    t.index ["carrier_id"], name: "index_campaign_steps_on_carrier_id"
    t.index ["template_id"], name: "index_campaign_steps_on_template_id"
  end

  create_table "campaigns", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "brand_id", null: false
    t.uuid "trigger_source_list_id", null: false
    t.string "name", null: false
    t.string "status", default: "draft", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["brand_id", "name"], name: "index_campaigns_on_brand_id_and_name"
    t.index ["brand_id"], name: "index_campaigns_on_brand_id"
    t.index ["status"], name: "index_campaigns_on_status"
    t.index ["trigger_source_list_id"], name: "index_campaigns_on_trigger_source_list_id"
  end

  create_table "carriers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "brand_id", null: false
    t.string "name", null: false
    t.string "channel", null: false
    t.jsonb "configuration", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["brand_id", "name"], name: "index_carriers_on_brand_id_and_name", unique: true
    t.index ["brand_id"], name: "index_carriers_on_brand_id"
    t.index ["channel"], name: "index_carriers_on_channel"
  end

  create_table "contact_lists", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "brand_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "description"
    t.index ["brand_id", "name"], name: "index_contact_lists_on_brand_id_and_name", unique: true
    t.index ["brand_id"], name: "index_contact_lists_on_brand_id"
  end

  create_table "contacts", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "brand_id", null: false
    t.string "phone_number", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["brand_id", "phone_number"], name: "index_contacts_on_brand_id_and_phone_number", unique: true
    t.index ["brand_id"], name: "index_contacts_on_brand_id"
    t.index ["email"], name: "index_contacts_on_email"
    t.index ["phone_number"], name: "index_contacts_on_phone_number"
  end

  create_table "interaction_logs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "brand_id", null: false
    t.uuid "workflow_enrollment_id", null: false
    t.uuid "contact_id", null: false
    t.uuid "carrier_id", null: false
    t.datetime "sent_at"
    t.string "status", default: "pending", null: false
    t.string "provider_message_id"
    t.decimal "cost", precision: 10, scale: 4
    t.jsonb "provider_response", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["brand_id"], name: "index_interaction_logs_on_brand_id"
    t.index ["carrier_id"], name: "index_interaction_logs_on_carrier_id"
    t.index ["contact_id"], name: "index_interaction_logs_on_contact_id"
    t.index ["provider_message_id"], name: "index_interaction_logs_on_provider_message_id"
    t.index ["sent_at"], name: "index_interaction_logs_on_sent_at"
    t.index ["status"], name: "index_interaction_logs_on_status"
    t.index ["workflow_enrollment_id"], name: "index_interaction_logs_on_workflow_enrollment_id"
  end

  create_table "list_memberships", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "contact_list_id", null: false
    t.uuid "contact_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["contact_id"], name: "index_list_memberships_on_contact_id"
    t.index ["contact_list_id", "contact_id"], name: "index_list_memberships_on_list_and_contact", unique: true
  end

  create_table "templates", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "brand_id", null: false
    t.string "name", null: false
    t.text "content", null: false
    t.string "media_url"
    t.string "message_type", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["brand_id", "name"], name: "index_templates_on_brand_id_and_name"
    t.index ["brand_id"], name: "index_templates_on_brand_id"
    t.index ["message_type"], name: "index_templates_on_message_type"
  end

  create_table "workflow_enrollments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "campaign_id", null: false
    t.uuid "contact_id", null: false
    t.uuid "current_step_id"
    t.string "status", default: "pending", null: false
    t.datetime "next_execution_at"
    t.text "failure_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["campaign_id", "contact_id"], name: "index_enrollments_on_campaign_and_contact", unique: true
    t.index ["campaign_id"], name: "index_workflow_enrollments_on_campaign_id"
    t.index ["contact_id"], name: "index_workflow_enrollments_on_contact_id"
    t.index ["current_step_id"], name: "index_workflow_enrollments_on_current_step_id"
    t.index ["next_execution_at"], name: "index_workflow_enrollments_on_next_execution_at"
    t.index ["status"], name: "index_workflow_enrollments_on_status"
  end

  add_foreign_key "campaign_steps", "campaigns"
  add_foreign_key "campaign_steps", "carriers"
  add_foreign_key "campaign_steps", "templates"
  add_foreign_key "campaigns", "brands"
  add_foreign_key "campaigns", "contact_lists", column: "trigger_source_list_id"
  add_foreign_key "carriers", "brands"
  add_foreign_key "contact_lists", "brands"
  add_foreign_key "contacts", "brands"
  add_foreign_key "interaction_logs", "brands"
  add_foreign_key "interaction_logs", "carriers"
  add_foreign_key "interaction_logs", "contacts"
  add_foreign_key "interaction_logs", "workflow_enrollments"
  add_foreign_key "list_memberships", "contact_lists"
  add_foreign_key "list_memberships", "contacts"
  add_foreign_key "templates", "brands"
  add_foreign_key "workflow_enrollments", "campaign_steps", column: "current_step_id"
  add_foreign_key "workflow_enrollments", "campaigns"
  add_foreign_key "workflow_enrollments", "contacts"
end
