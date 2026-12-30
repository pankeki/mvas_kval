class PetController < ApplicationController
  # Pārbauda, vai lietotājs ir pieslēdzies, un vajadzīgajām darbībām ielādē mājdzīvnieku.
  before_action :authenticate_user!
  before_action :set_pet, only: [:show, :edit, :update, :destroy]

  def index
    # Atlasa tikai pašreizējam lietotājam piederošos mājdzīvniekus.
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
  end

  def edit
  end

  def update
    if @pet.update(pet_params)
      redirect_to pet_path(@pet), notice: "Mājdzīvnieka informācija veiksmīgi atjaunināta!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @pet.destroy
      redirect_to pets_path, notice: "Mājdzīvnieks veiksmīgi dzēsts!"
    else
      redirect_to pet_path(@pet), alert: "Mājdzīvnieku nevar izdzēst."
    end
  end

  private

  # Atrod mājdzīvnieku tikai starp pašreizējā lietotāja ierakstiem.
  # Ja ieraksts nepieder lietotājam, Rails atgriež 404 kļūdu.
  def set_pet
    @pet = current_user.pets.find(params[:id])
  end

  def pet_params
    params.require(:pet).permit(
      :name,
      :species,
      :breed,
      :gender,
      :birth_date,
      :microchip_number,
      :image
    )
  end
end