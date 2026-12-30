# The admin-only sign-in on the lock screen. Only admin accounts get in; anyone else is told so.
# If someone is already signed in as a regular person, this switches the browser to the admin account.
class Admin::SessionsController < ApplicationController
  skip_before_action :authenticate_user!
  rate_limit to: 10, within: 5.minutes, only: :create,
             with: -> { redirect_to(session[:admin_return_to] || admin_root_path, alert: "Too many sign-in attempts. Please wait a few minutes and try again.") }

  def create
    return_to = safe_return_to
    user = User.find_for_authentication(email: params[:email].to_s.strip.downcase)
    if user&.valid_password?(params[:password].to_s) && user.admin? && user.active_for_authentication?
      sign_out(current_user) if current_user && current_user != user
      sign_in(:user, user)
      session.delete(:admin_return_to)
      redirect_to return_to, notice: "Signed in as an admin."
    else
      flash[:admin_gate_alert] = "That email and password don't match an admin account."
      flash[:admin_gate_email] = params[:email].to_s.strip.first(120)
      redirect_to return_to
    end
  end

  private

  # Only ever send people back to an admin page on this site.
  def safe_return_to
    path = session[:admin_return_to].to_s
    path.start_with?("/admin") && !path.start_with?("//") ? path : admin_root_path
  end
end
