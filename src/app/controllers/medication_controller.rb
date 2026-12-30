class MedicationController < ApplicationController
  before_action :authenticate_user!
  before_action :set_medication_course, only: [:edit, :update, :destroy]

  def index
    @medication_courses = MedicationCourse
                            .joins(:pet)
                            .where(pets: { user_id: current_user.id })
                            .includes(:pet, :medication, :vet_visit)
                            .order(start_date: :desc)
  end

  def new
    @medication_course = MedicationCourse.new
    load_form_data
  end

  def edit
    load_form_data
  end

  def create
    @medication_course = MedicationCourse.new(medication_course_params)
    load_form_data

    # Pārliecinās, ka izvēlētais mājdzīvnieks pieder pašreizējam lietotājam.
    pet = current_user.pets.find_by(id: params[:medication_course][:pet_id])

    unless pet
      @medication_course.errors.add(:pet, "Mājdzīvnieks netika atrasts.")
      return render :new, status: :unprocessable_entity
    end

    vet_visit = find_vet_visit(pet)

    if params[:medication_course][:vet_visit_id].present? && vet_visit.nil?
      @medication_course.errors.add(
        :vet_visit,
        "Izvēlētais veterinārārsta apmeklējums neatbilst izvēlētajam mājdzīvniekam."
      )
      return render :new, status: :unprocessable_entity
    end

    @medication_course.pet = pet
    @medication_course.vet_visit = vet_visit

    if @medication_course.save
      redirect_to medications_path, notice: "Medikaments veiksmīgi saglabāts!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    load_form_data

    pet = current_user.pets.find_by(id: params[:medication_course][:pet_id])

    unless pet
      @medication_course.errors.add(:pet, "Mājdzīvnieks netika atrasts.")
      return render :edit, status: :unprocessable_entity
    end

    vet_visit = find_vet_visit(pet)

    if params[:medication_course][:vet_visit_id].present? && vet_visit.nil?
      @medication_course.errors.add(
        :vet_visit,
        "Izvēlētais veterinārārsta apmeklējums neatbilst izvēlētajam mājdzīvniekam."
      )
      return render :edit, status: :unprocessable_entity
    end

    if @medication_course.update(
      medication_course_params.merge(pet: pet, vet_visit: vet_visit)
    )
      redirect_to medications_path, notice: "Medikaments veiksmīgi atjaunināts!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @medication_course.destroy

    redirect_to medications_path,
                notice: "Medikamenta kurss veiksmīgi dzēsts!"
  end

  private

  def set_medication_course
    @medication_course = MedicationCourse
                           .joins(:pet)
                           .where(pets: { user_id: current_user.id })
                           .find(params[:id])
  end

  def load_form_data
    @pets = current_user.pets.order(:name)
    @medications = Medication.order(:name)
  end

  def find_vet_visit(pet)
    visit_id = params[:medication_course][:vet_visit_id]
    return nil if visit_id.blank?

    pet.vet_visits.find_by(id: visit_id)
  end

  def medication_course_params
    params.require(:medication_course).permit(
      :pet_id,
      :medication_id,
      :dose,
      :frequency,
      :start_date,
      :end_date,
      :notes,
      :vet_visit_id
    )
  end
end