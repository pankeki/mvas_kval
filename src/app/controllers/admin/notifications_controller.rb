class Admin::NotificationsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_notification, only: [:show, :destroy]

  def index
    @notifications = Notification
                       .includes(:user, :pet, :vaccination, :vet_visit, :medication_course)
                       .order(created_at: :desc)
  end

  def show
  end

  def destroy
    if @notification.destroy
      redirect_to admin_notifications_path,
                  notice: "Paziņojums veiksmīgi dzēsts!"
    else
      redirect_to admin_notification_path(@notification),
                  alert: "Paziņojumu neizdevās dzēst."
    end
  end

  private

  def set_notification
    @notification = Notification.find(params[:id])
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end