class Admin::MedicationCoursesController < ApplicationController
  # Pārbauda, vai lietotājs ir pierakstījies sistēmā.
  before_action :authenticate_user!

  # Pārbauda, vai lietotājam ir administratora tiesības.
  before_action :require_admin

  # Pirms norādītajām darbībām atrod izvēlēto medikamenta kursu.
  before_action :set_medication_course, only: [:show, :destroy]

  def index
    # Iegūst visus medikamentu lietošanas kursus kopā ar saistītajiem datiem:
    # mājdzīvnieku, medikamentu, veterinārārsta apmeklējumu un mājdzīvnieka īpašnieku.
    @medication_courses = MedicationCourse
                            .includes(:pet, :medication, :vet_visit, pet: :user)
                            .order(start_date: :desc)
  end

  def show
    # Parāda izvēlētā medikamenta kursa informāciju.
  end

  def destroy
    # Mēģina dzēst izvēlēto medikamenta kursu.
    if @medication_course.destroy
      # Ja dzēšana ir veiksmīga, atgriež administratoru kursu sarakstā.
      redirect_to admin_medication_courses_path,
                  notice: "Medikamenta kurss veiksmīgi dzēsts!"
    else
      # Ja dzēšana neizdodas, atgriež administratoru konkrētā kursa lapā un parāda kļūdas paziņojumu.
      redirect_to admin_medication_course_path(@medication_course),
                  alert: "Medikamenta kursu neizdevās dzēst."
    end
  end

  private

  def set_medication_course
    # Atrod medikamenta kursu pēc ID, kas norādīts pieprasījumā.
    @medication_course = MedicationCourse.find(params[:id])
  end

  def require_admin
    # Pārbauda administratora tiesības un, ja lietotājam to nav, novirza viņu uz sākumlapu ar piekļuves kļūdas paziņojumu.
    unless current_user&.admin?
      redirect_to root_path,
                  alert: "Tev nav piekļuves administratora sadaļai!"
    end
  end
end