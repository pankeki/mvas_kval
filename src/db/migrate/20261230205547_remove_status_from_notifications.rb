class RemoveStatusFromNotifications < ActiveRecord::Migration[8.1]
  def change
    remove_column :notifications, :status, :string
  end
end
