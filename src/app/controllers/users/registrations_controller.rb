class Users::RegistrationsController < Devise::RegistrationsController
  def destroy
    if current_user&.admin?
      redirect_to edit_user_registration_path,
                  alert: "Administrators nedrīkst izdzēst savu kontu!"
      return
    end

    super
  end
end