# One-click "stop reminder emails" from the link in every reminder. Works without signing in.
class EmailPreferencesController < ApplicationController
  skip_before_action :authenticate_user!

  def unsubscribe
    @user = User.find_signed(params[:token], purpose: :unsubscribe)
    return render plain: "This link isn't valid anymore.", status: :not_found unless @user
    @soul_check = params[:kind] == "soul_check"
    return unless request.post?
    @soul_check ? @user.update_column(:self_check_reminders, "off") : @user.update_column(:email_reminders, false)
  end
end
