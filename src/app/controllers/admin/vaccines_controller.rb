class Admin::VaccinesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_vaccine, only: [:show, :edit, :update, :destroy]

  def index
    @vaccines = Vaccine.includes(:vaccinations).order(:name)
  end

  def show
    @vaccinations = @vaccine.vaccinations
                            .includes(pet: :user)
                            .order(vaccination_date: :desc)
  end

  def new
    @vaccine = Vaccine.new
  end

  def create
    @vaccine = Vaccine.new(vaccine_params)

    if @vaccine.save
      redirect_to admin_vaccines_path,
                  notice: "Vakcīna veiksmīgi pievienota!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @vaccine.update(vaccine_params)
      redirect_to admin_vaccine_path(@vaccine),
                  notice: "Vakcīnas informācija veiksmīgi atjaunota!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @vaccine.destroy
      redirect_to admin_vaccines_path,
                  notice: "Vakcīna veiksmīgi dzēsta!"
    else
      redirect_to admin_vaccines_path,
                  alert: @vaccine.errors.full_messages.to_sentence
    end
  end

  private

  def set_vaccine
    @vaccine = Vaccine.find(params[:id])
  end

  def vaccine_params
    params.require(:vaccine).permit(:name, :description)
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end