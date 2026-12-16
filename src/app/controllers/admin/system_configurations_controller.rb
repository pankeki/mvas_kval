class Admin::SystemConfigurationsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin

  def index
    @configurations = SystemConfiguration.order(:name)
  end

  def update
    @configuration = SystemConfiguration.find(params[:id])

    if @configuration.update(configuration_params)
      redirect_to admin_system_configurations_path,
                  notice: "Sistēmas konfigurācija veiksmīgi atjaunināta!"
    else
      redirect_to admin_system_configurations_path,
                  alert: @configuration.errors[:value].to_sentence.presence ||
                    "Neizdevās atjaunināt sistēmas konfigurāciju."
    end
  end

  private

  def configuration_params
    params.require(:system_configuration).permit(:value)
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end