class AlignSystemConfigurationsNameLength < ActiveRecord::Migration[8.1]
  def change
    change_column :system_configurations, :name, :string, limit: 150
  end
end