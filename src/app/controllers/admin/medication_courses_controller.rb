class Admin::MedicationCoursesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin
  before_action :set_medication_course, only: [:show, :destroy]

  def index
    @medication_courses = MedicationCourse
                            .includes(:pet, :medication, :vet_visit, pet: :user)
                            .order(start_date: :desc)
  end

  def show
  end

  def destroy
    if @medication_course.destroy
      redirect_to admin_medication_courses_path,
                  notice: "Medikamenta kurss veiksmīgi dzēsts!"
    else
      redirect_to admin_medication_course_path(@medication_course),
                  alert: "Medikamenta kursu neizdevās dzēst."
    end
  end

  private

  def set_medication_course
    @medication_course = MedicationCourse.find(params[:id])
  end

  def require_admin
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end