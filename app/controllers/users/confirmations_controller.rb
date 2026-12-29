# Confirmation links from email.
# - New account: confirms, signs them in, and the welcome email goes out (User#after_confirmation).
# - Email change: signs out whichever session is open in that browser, then opens Login, so the link
#   can't confirm one account while a different account stays logged in.
class Users::ConfirmationsController < Devise::ConfirmationsController
  include AuthPopup
  skip_before_action :open_in_popup, except: :new

  # The "Check your email" screen shown in the popup after registering (and after resending).
  def sent
    unless turbo_frame_request?   # opened directly: show Home with this screen in the popup
      flash[:auth] = request.fullpath
      return redirect_to(root_path)
    end
    @email = session[:pending_confirmation_email]
    flash.now[:notice] = nil      # this screen already says what Devise's notice would
  end

  def create
    session[:pending_confirmation_email] = params.dig(:user, :email).to_s.strip.downcase.presence
    super
  end

  protected

  def after_resending_confirmation_instructions_path_for(_resource_name)
    users_check_email_path
  end

  def after_confirmation_path_for(resource_name, resource)
    session.delete(:pending_confirmation_email)
    if resource.saved_change_to_email?
      sign_out_all_scopes
      flash[:notice] = "Your email is confirmed. Please login with your new email address."
      flash[:auth]   = new_session_path(resource_name)
    else
      sign_in(resource_name, resource)
      flash[:notice] = "Your email is confirmed. Welcome to All In, #{resource.first_name}!"
    end
    root_path
  end
end
