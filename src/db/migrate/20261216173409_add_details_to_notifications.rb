class AddDetailsToNotifications < ActiveRecord::Migration[8.1]
  def change
    add_column :notifications, :title, :string, limit: 150
    add_column :notifications, :type, :string, limit: 50
    add_column :notifications, :status, :string, limit: 20
    add_column :notifications, :sent_at, :datetime

    change_column_null :notifications, :title, false
    change_column_null :notifications, :type, false
    change_column_null :notifications, :status, false
  end
end