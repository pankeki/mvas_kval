class MedicationController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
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
    @pets = current_user.pets.order(:name)
  end

  def edit
    @medication_course = MedicationCourse
                           .joins(:pet)
                           .where(pets: { user_id: current_user.id })
                           .find(params[:id])

    @pets = current_user.pets.order(:name)
  end

  def update
    @medication_course = MedicationCourse
                           .joins(:pet)
                           .where(pets: { user_id: current_user.id })
                           .find(params[:id])

    @pets = current_user.pets.order(:name)

    pet = current_user.pets.find_by(id: params[:medication_course][:pet_id])

    unless pet
      @medication_course.errors.add(:pet, "Mājdzīvnieks netika atrasts.")
      return render :edit, status: :unprocessable_entity
    end

    medication_name = params[:medication_course][:medication_name].to_s.strip

    if medication_name.blank?
      @medication_course.errors.add(:base, "Norādi medikamenta nosaukumu.")
      return render :edit, status: :unprocessable_entity
    end

    vet_visit_id = params[:medication_course][:vet_visit_id]

    if vet_visit_id.present?
      vet_visit = pet.vet_visits.find_by(id: vet_visit_id)

      unless vet_visit
        @medication_course.errors.add(
          :vet_visit,
          "Izvēlētais veterinārārsta apmeklējums neatbilst izvēlētajam mājdzīvniekam."
        )
        return render :edit, status: :unprocessable_entity
      end

      @medication_course.vet_visit = vet_visit
    else
      @medication_course.vet_visit = nil
    end

    @medication_course.pet = pet

    begin
      Medication.transaction do
        medication = Medication.find_or_create_by!(name: medication_name)
        @medication_course.medication = medication
        @medication_course.update!(medication_course_params)
      end

      redirect_to medications_path, notice: "Medikaments veiksmīgi atjaunināts!"
    rescue ActiveRecord::RecordInvalid
      render :edit, status: :unprocessable_entity
    end
  end

  def create
    @medication_course = MedicationCourse.new(medication_course_params)
    @pets = current_user.pets.order(:name)

    pet = current_user.pets.find_by(id: params[:medication_course][:pet_id])

    unless pet
      @medication_course.errors.add(:pet, "Mājdzīvnieks netika atrasts.")
      return render :new, status: :unprocessable_entity
    end

    medication_name = params[:medication_course][:medication_name].to_s.strip

    if medication_name.blank?
      @medication_course.errors.add(:base, "Norādi medikamenta nosaukumu.")
      return render :new, status: :unprocessable_entity
    end

    vet_visit_id = params[:medication_course][:vet_visit_id]

    if vet_visit_id.present?
      vet_visit = pet.vet_visits.find_by(id: vet_visit_id)

      unless vet_visit
        @medication_course.errors.add(
          :vet_visit,
          "Izvēlētais veterinārārsta apmeklējums neatbilst izvēlētajam mājdzīvniekam."
        )
        return render :new, status: :unprocessable_entity
      end

      @medication_course.vet_visit = vet_visit
    else
      @medication_course.vet_visit = nil
    end

    @medication_course.pet = pet

    begin
      Medication.transaction do
        medication = Medication.find_or_create_by!(name: medication_name)
        @medication_course.medication = medication
        @medication_course.save!
      end

      redirect_to medications_path, notice: "Medikaments veiksmīgi saglabāts!"
    rescue ActiveRecord::RecordInvalid
      render :new, status: :unprocessable_entity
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

  def medication_course_params
    params.require(:medication_course).permit(
      :pet_id,
      :dose,
      :frequency,
      :start_date,
      :end_date,
      :notes,
      :vet_visit_id
    )
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end