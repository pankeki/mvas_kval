class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    @pets = current_user.pets.order(:name)
  end
end
