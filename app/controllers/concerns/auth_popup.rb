# Sign-in / register screens live in a popup over Home (app/views/shared/_auth_modal.html.erb).
# A full-page visit to one of them (a bookmarked link, a redirect after "please log in", a link in an
# email) shows Home with the popup already open on that screen.
module AuthPopup
  extend ActiveSupport::Concern

  included do
    before_action :open_in_popup, if: -> { request.get? && !turbo_frame_request? && !user_signed_in? }
  end

  private

  def open_in_popup
    flash[:auth] = request.fullpath
    redirect_to root_path
  end
end
