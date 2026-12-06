class PetController < ApplicationController
  before_action :authenticate_user!

  def index
    @pets = current_user.pets.order(:name)

    @total_pets = @pets.count
    @cats_count = @pets.where(species: "Kaķis").count
    @dogs_count = @pets.where(species: "Suns").count
  end

  def new
    @pet = current_user.pets.build
  end

  def create
    @pet = current_user.pets.build(pet_params)

    if @pet.save
      redirect_to pets_path, notice: "Mājdzīvnieks veiksmīgi pievienots!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @pet = current_user.pets.find(params[:id])
  end

  private

  def pet_params
    params.require(:pet).permit(
      :name,
      :species,
      :breed,
      :gender,
      :birth_date,
      :microchip_number,
      :photo
    )
  end
end