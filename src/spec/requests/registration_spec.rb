require "rails_helper"

RSpec.describe "Lietotāja reģistrācija", type: :request do
  let(:valid_params) do
    {
      user: {
        first_name: "Anna",
        last_name: "Bērziņa",
        email: "anna@example.com",
        password: "Password123!",
        password_confirmation: "Password123!"
      }
    }
  end

  describe "GET /users/sign_up" do
    it "attēlo reģistrācijas formu" do
      get new_user_registration_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Izveido kontu!")
      expect(response.body).to include("Vārds")
      expect(response.body).to include("Uzvārds")
      expect(response.body).to include("E-pasta adrese")
      expect(response.body).to include("Parole")
    end
  end

  describe "POST /users" do
    it "veiksmīgi reģistrē jaunu lietotāju" do
      expect {
        post user_registration_path, params: valid_params
      }.to change(User, :count).by(1)

      user = User.last

      expect(response).to redirect_to(root_path)
      expect(user.first_name).to eq("Anna")
      expect(user.last_name).to eq("Bērziņa")
      expect(user.role).to eq("owner")
      expect(user).to be_valid
    end

    it "neļauj reģistrēties bez vārda" do
      params = valid_params.deep_dup
      params[:user][:first_name] = ""

      expect {
        post user_registration_path, params: params
      }.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj reģistrēties bez uzvārda" do
      params = valid_params.deep_dup
      params[:user][:last_name] = ""

      expect {
        post user_registration_path, params: params
      }.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj izmantot jau reģistrētu e-pasta adresi" do
      create(:user, email: "anna@example.com")

      expect {
        post user_registration_path, params: valid_params
      }.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj izmantot neatbilstošu paroli" do
      params = valid_params.deep_dup
      params[:user][:password] = "password"
      params[:user][:password_confirmation] = "password"

      expect {
        post user_registration_path, params: params
      }.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    it "neļauj reģistrēties, ja paroles nesakrīt" do
      params = valid_params.deep_dup
      params[:user][:password_confirmation] = "Different123!"

      expect {
        post user_registration_path, params: params
      }.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end