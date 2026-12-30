module Admin
  class MedicationsController < ApplicationController
    # Pārbauda, vai lietotājs ir pierakstījies sistēmā.
    before_action :authenticate_user!

    # Pārbauda, vai lietotājam ir administratora tiesības.
    before_action :require_admin

    # Pirms norādītajām darbībām atrod izvēlēto medikamentu.
    before_action :set_medication, only: [:show, :edit, :update, :destroy]

    def index
      # Iegūst visus medikamentus un sakārto tos pēc nosaukuma.
      @medications = Medication.order(:name)
    end

    def show
      # Parāda izvēlētā medikamenta informāciju.
    end

    def new
      # Izveido jaunu medikamenta objektu pievienošanas formai.
      @medication = Medication.new
    end

    def create
      # Izveido jaunu medikamentu, izmantojot formas iesniegtos datus.
      @medication = Medication.new(medication_params)

      # Mēģina saglabāt jauno medikamentu datu bāzē.
      if @medication.save
        # Ja saglabāšana ir veiksmīga, atver pievienotā medikamenta informācijas lapu.
        redirect_to admin_medication_path(@medication),
                    notice: "Medikaments veiksmīgi pievienots."
      else
        # Ja saglabāšana neizdodas, atkārtoti parāda pievienošanas formu ar kļūdu paziņojumiem.
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      # Parāda izvēlētā medikamenta rediģēšanas formu.
    end

    def update
      # Mēģina atjaunināt medikamenta datus ar formas iesniegtajām vērtībām.
      if @medication.update(medication_params)
        # Ja atjaunināšana ir veiksmīga, atver medikamenta informācijas lapu.
        redirect_to admin_medication_path(@medication),
                    notice: "Medikaments veiksmīgi atjaunināts."
      else
        # Ja atjaunināšana neizdodas, atkārtoti parāda rediģēšanas formu ar kļūdu paziņojumiem.
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      # Mēģina dzēst izvēlēto medikamentu.
      if @medication.destroy
        # Ja dzēšana ir veiksmīga, atgriež administratoru medikamentu sarakstā.
        redirect_to admin_medications_path,
                    notice: "Medikaments veiksmīgi dzēsts."
      else
        # Ja medikamentu nevar dzēst, atgriež tā informācijas lapā un parāda kļūdas paziņojumu.
        redirect_to admin_medication_path(@medication),
                    alert: "Medikamentu nevar dzēst, jo tas tiek izmantots medikamentu kursos."
      end
    end

    private

    def set_medication
      # Atrod medikamentu pēc ID, kas norādīts pieprasījumā.
      @medication = Medication.find(params[:id])
    end

    def medication_params
      # Atļauj saņemt tikai medikamenta nosaukumu un aprakstu no formas.
      params.require(:medication).permit(:name, :description)
    end

    def require_admin
      # Pārbauda administratora tiesības un, ja lietotājam to nav, novirza viņu uz sākumlapu ar piekļuves kļūdas paziņojumu.
      unless current_user&.admin?
        redirect_to root_path,
                    alert: "Tev nav piekļuves administratora sadaļai!"
      end
    end
  end
end