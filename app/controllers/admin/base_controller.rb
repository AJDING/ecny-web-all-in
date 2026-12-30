# Admin pages. Logged-out visitors are sent to Login first. A logged-in person who isn't an admin gets the lock screen: the normal
# top menu, the rest of the page blurred (placeholder shapes only, never real admin data), and an
# admin sign-in box in front. Signing in there switches to the admin account and opens the page.
class Admin::BaseController < ApplicationController
  skip_before_action :authenticate_user!
  before_action :require_admin
  layout "admin"

  private

  def require_admin
    return authenticate_user! unless user_signed_in?   # → /account/login, then back here after signing in
    return if current_user.admin?
    return head(:forbidden) unless request.get?
    session[:admin_return_to] = request.fullpath
    @page_name = request.path.delete_prefix("/admin").split("/").reject(&:blank?).first.to_s.tr("-", " ").presence || "insights"
    render "admin/gate", layout: "application", status: :forbidden
  end
end
