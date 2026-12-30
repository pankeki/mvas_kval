class Admin::VaccinesController < ApplicationController
  # Pārbauda, vai lietotājs ir pierakstījies sistēmā.
  before_action :authenticate_user!

  # Pārbauda, vai lietotājam ir administratora tiesības.
  before_action :require_admin

  # Pirms norādītajām darbībām atrod izvēlēto vakcīnu.
  before_action :set_vaccine, only: [:show, :edit, :update, :destroy]

  def index
    # Iegūst visas vakcīnas kopā ar to vakcināciju ierakstiem un sakārto tās pēc nosaukuma.
    @vaccines = Vaccine.includes(:vaccinations).order(:name)
  end

  def show
    # Iegūst izvēlētās vakcīnas vakcināciju ierakstus.
    # Vienlaikus ielādē mājdzīvnieku un to īpašnieku datus.
    @vaccinations = @vaccine.vaccinations
                            .includes(pet: :user)
                            .order(vaccination_date: :desc)
  end

  def new
    # Izveido jaunu vakcīnas objektu pievienošanas formai.
    @vaccine = Vaccine.new
  end

  def create
    # Izveido jaunu vakcīnu, izmantojot formas iesniegtos datus.
    @vaccine = Vaccine.new(vaccine_params)

    # Mēģina saglabāt jauno vakcīnu datu bāzē.
    if @vaccine.save
      # Ja saglabāšana ir veiksmīga, atgriež administratoru vakcīnu sarakstā.
      redirect_to admin_vaccines_path,
                  notice: "Vakcīna veiksmīgi pievienota!"
    else
      # Ja saglabāšana neizdodas, atkārtoti parāda pievienošanas formu ar kļūdu paziņojumiem.
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    # Parāda izvēlētās vakcīnas rediģēšanas formu.
  end

  def update
    # Mēģina atjaunināt izvēlētās vakcīnas datus.
    if @vaccine.update(vaccine_params)
      # Ja atjaunināšana ir veiksmīga, atver vakcīnas informācijas lapu.
      redirect_to admin_vaccine_path(@vaccine),
                  notice: "Vakcīnas informācija veiksmīgi atjaunota!"
    else
      # Ja atjaunināšana neizdodas, atkārtoti parāda rediģēšanas formu ar kļūdu paziņojumiem.
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # Mēģina dzēst izvēlēto vakcīnu.
    if @vaccine.destroy
      # Ja dzēšana ir veiksmīga, atgriež administratoru vakcīnu sarakstā.
      redirect_to admin_vaccines_path,
                  notice: "Vakcīna veiksmīgi dzēsta!"
    else
      # Ja dzēšana neizdodas, parāda kļūdas paziņojumu.
      redirect_to admin_vaccines_path,
                  alert: @vaccine.errors.full_messages.to_sentence
    end
  end

  private

  def set_vaccine
    # Atrod vakcīnu pēc ID, kas norādīts pieprasījumā.
    @vaccine = Vaccine.find(params[:id])
  end

  def vaccine_params
    # Atļauj no formas saņemt tikai vakcīnas nosaukumu un aprakstu.
    params.require(:vaccine).permit(:name, :description)
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end