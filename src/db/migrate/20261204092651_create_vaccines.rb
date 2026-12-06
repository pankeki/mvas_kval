class CreateVaccines < ActiveRecord::Migration[8.1]
  def change
    create_table :vaccines do |t|
      t.string :name, null: false
      t.text :description

      t.timestamps
    end
  end
end