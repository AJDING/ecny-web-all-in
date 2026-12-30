class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
  after_action  :track_visit

  helper_method :pathway, :settings, :intro_course_path

  def pathway  = current_user.pathway
  def settings = AllIn::SETTINGS

  # "My Progress" lives on the Intro course page: /intro-all-in-first-steps
  def intro_course_path = (c = Course.intro) ? course_path(c) : courses_path

  protected

  # One row per person per day; counts separate sessions and page views for the home metrics.
  # Only real page loads by signed-in people (not JSON pings, redirects, or failed requests).
  def track_visit
    return unless user_signed_in? && request.get? && request.format.html? && response.successful?
    UserVisit.record!(current_user)
  rescue => e
    Rails.logger.warn("[track_visit] #{e.class}: #{e.message}")
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up,        keys: %i[first_name last_name phone_country phone_number])
    devise_parameter_sanitizer.permit(:account_update, keys: %i[first_name last_name phone_country phone_number email_reminders self_check_reminders])
  end

  def after_sign_in_path_for(resource) = stored_location_for(resource) || root_path
  def after_sign_up_path_for(_resource) = root_path
end
