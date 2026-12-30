class Admin::SystemConfigurationsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin

  def index
    # Iegūst visas sistēmas konfigurācijas un sakārto tās pēc nosaukuma.
    @configurations = SystemConfiguration.order(:name)
  end

  def update
    # Atrod atjaunināmo konfigurācijas ierakstu pēc tā ID.
    @configuration = SystemConfiguration.find(params[:id])

    # Mēģina atjaunināt konfigurācijas vērtību ar formā norādītajiem datiem.
    if @configuration.update(configuration_params)
      # Ja atjaunināšana ir veiksmīga, atgriež administratoru konfigurāciju sarakstā.
      redirect_to admin_system_configurations_path,
                  notice: "Sistēmas konfigurācija veiksmīgi atjaunināta!"
    else
      # Ja atjaunināšana neizdodas, parāda kļūdas paziņojumu.
      redirect_to admin_system_configurations_path,
                  alert: @configuration.errors[:value].to_sentence.presence ||
                    "Neizdevās atjaunināt sistēmas konfigurāciju."
    end
  end

  private

  def configuration_params
    # Atļauj no formas saņemt tikai konfigurācijas vērtību.
    params.require(:system_configuration).permit(:value)
  end

  def require_admin
    # Pārbauda administratora tiesības un, ja lietotājam to nav, novirza viņu uz sākumlapu ar piekļuves kļūdas paziņojumu.
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end