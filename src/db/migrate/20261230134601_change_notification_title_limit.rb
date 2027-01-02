class ChangeNotificationTitleLimit < ActiveRecord::Migration[8.1]
  def change
    change_column :notifications, :title, :string, limit: 255
  end
end
