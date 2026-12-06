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

ActiveRecord::Schema[8.1].define(version: 2026_12_04_202524) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "medication_courses", force: :cascade do |t|
    t.bigint "pet_id", null: false
    t.bigint "medication_id", null: false
    t.string "dose"
    t.string "frequency"
    t.date "start_date"
    t.date "end_date"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "vet_visit_id"
    t.index ["medication_id"], name: "index_medication_courses_on_medication_id"
    t.index ["pet_id"], name: "index_medication_courses_on_pet_id"
  end

  create_table "medications", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.text "message", null: false
    t.boolean "read", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "pet_id"
    t.bigint "vaccination_id"
    t.bigint "vet_visit_id"
    t.bigint "medication_course_id"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "pets", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.string "species", null: false
    t.string "breed"
    t.string "gender"
    t.date "birth_date"
    t.string "microchip_number"
    t.string "photo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_pets_on_user_id"
  end

  create_table "system_configurations", force: :cascade do |t|
    t.string "name", null: false
    t.text "value"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_system_configurations_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "role", default: "owner", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  create_table "vaccinations", force: :cascade do |t|
    t.bigint "pet_id", null: false
    t.bigint "vaccine_id", null: false
    t.date "vaccination_date", null: false
    t.date "next_vaccination_date"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "clinic"
    t.bigint "vet_visit_id"
    t.index ["pet_id"], name: "index_vaccinations_on_pet_id"
    t.index ["vaccine_id"], name: "index_vaccinations_on_vaccine_id"
  end

  create_table "vaccines", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "vet_visits", force: :cascade do |t|
    t.bigint "pet_id", null: false
    t.date "visit_date", null: false
    t.string "veterinarian"
    t.string "clinic"
    t.text "diagnosis"
    t.text "treatment"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pet_id"], name: "index_vet_visits_on_pet_id"
  end

  add_foreign_key "medication_courses", "medications"
  add_foreign_key "medication_courses", "pets"
  add_foreign_key "medication_courses", "vet_visits", name: "fk_medication_courses_vet_visits", on_delete: :nullify
  add_foreign_key "notifications", "medication_courses", name: "fk_notifications_medication_courses", on_delete: :nullify
  add_foreign_key "notifications", "pets", name: "fk_notifications_pets", on_delete: :nullify
  add_foreign_key "notifications", "users"
  add_foreign_key "notifications", "vaccinations", name: "fk_notifications_vaccinations", on_delete: :nullify
  add_foreign_key "notifications", "vet_visits", name: "fk_notifications_vet_visits", on_delete: :nullify
  add_foreign_key "pets", "users"
  add_foreign_key "vaccinations", "pets"
  add_foreign_key "vaccinations", "vaccines"
  add_foreign_key "vaccinations", "vet_visits", name: "fk_vaccinations_vet_visits", on_delete: :nullify
  add_foreign_key "vet_visits", "pets"
end
