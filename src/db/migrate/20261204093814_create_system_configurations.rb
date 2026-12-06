class CreateSystemConfigurations < ActiveRecord::Migration[8.1]
  def change
    create_table :system_configurations do |t|
      t.string :name, null: false
      t.text :value
      t.text :description

      t.timestamps
    end

    add_index :system_configurations, :name, unique: true
  end
end