class Users::RegistrationsController < Devise::RegistrationsController
  include AuthPopup
  skip_before_action :open_in_popup, except: :new   # only the Register form is a popup; Account Settings stays a page

  protected

  # New accounts confirm their email first; the popup then shows "Check your email".
  def after_inactive_sign_up_path_for(resource)
    session[:pending_confirmation_email] = resource.email
    users_check_email_path
  end

  # Account Settings never changes the password directly (that goes through an emailed link).
  # Name/phone save freely; changing the email requires the current password.
  def update_resource(resource, params)
    params = params.except(:password, :password_confirmation)
    if params[:email].blank? || params[:email] == resource.email
      params.delete(:current_password)
      resource.update_without_password(params)
    else
      resource.update_with_password(params)
    end
  end

  def after_update_path_for(resource)
    if resource.pending_reconfirmation?
      flash[:notice] = "Check #{resource.unconfirmed_email} for a confirmation link. Your email stays #{resource.email} until you click it."
    end
    edit_user_registration_path
  end
end
