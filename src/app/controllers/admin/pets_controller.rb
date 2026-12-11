class Admin::PetsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_pet, only: [:show]

  def index
    @pets = Pet.includes(:user).order(created_at: :desc)
  end

  def show
  end

  private

  def set_pet
    @pet = Pet.find(params[:id])
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end