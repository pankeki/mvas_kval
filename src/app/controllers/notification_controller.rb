class NotificationController < ApplicationController
  before_action :authenticate_user!

  def index
    @notifications = current_user.notifications
                                 .includes(:pet, :vaccination, :vet_visit, :medication_course)
                                 .order(created_at: :desc)
    @total_count = @notifications.count
    @unread_count = @notifications.where(read: false).count
  end

  def mark_as_read
    notification = current_user.notifications.find(params[:id])
    notification.update!(read: true)

    redirect_to notifications_path
  end

  def mark_all_as_read
    current_user.notifications.where(read: false).update_all(read: true)

    redirect_to notifications_path
  end
end