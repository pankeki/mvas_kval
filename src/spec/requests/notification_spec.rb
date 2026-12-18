require "rails_helper"

RSpec.describe "Paziņojumu pārvaldība", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe "Paziņojumu apskate (PM-2)" do
    it "neļauj neautentificētam lietotājam apskatīt paziņojumus" do
      get "/notifications"

      expect(response).to redirect_to(new_user_session_path)
    end

    it "atļauj apskatīt savus paziņojumus" do
      sign_in user
      notification = create(
        :notification,
        user: user,
        title: "Vakcinācijas atgādinājums"
      )

      get "/notifications"

      expect(response).to have_http_status(:success)
      expect(response.body).to include(notification.title)
      expect(response.body).to include(notification.message)
    end

    it "nerāda cita lietotāja paziņojumus" do
      sign_in user
      create(
        :notification,
        user: other_user,
        title: "Cita lietotāja paziņojums"
      )

      get "/notifications"

      expect(response).to have_http_status(:success)
      expect(response.body).not_to include("Cita lietotāja paziņojums")
    end
  end

  describe "Paziņojuma atzīmēšana par izlasītu (PM-3)" do
    before { sign_in user }

    it "atzīmē savu paziņojumu par izlasītu" do
      notification = create(:notification, user: user, read: false)

      patch "/notifications/#{notification.id}/read"

      expect(response).to redirect_to(notifications_path)
      expect(notification.reload.read).to be(true)
    end

    it "neļauj atzīmēt cita lietotāja paziņojumu par izlasītu" do
      notification = create(:notification, user: other_user, read: false)

      patch "/notifications/#{notification.id}/read"

      expect(response).to have_http_status(:not_found)
      expect(notification.reload.read).to be(false)
    end

    it "atzīmē visus nelasītos paziņojumus par izlasītiem" do
      first = create(:notification, user: user, read: false)
      second = create(:notification, user: user, read: false)
      already_read = create(:notification, user: user, read: true)
      other_notification = create(
        :notification,
        user: other_user,
        read: false
      )

      patch "/notifications/read_all"

      expect(response).to redirect_to(notifications_path)
      expect(first.reload.read).to be(true)
      expect(second.reload.read).to be(true)
      expect(already_read.reload.read).to be(true)
      expect(other_notification.reload.read).to be(false)
    end
  end
end