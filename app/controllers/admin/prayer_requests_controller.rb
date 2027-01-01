# Prayer requests people chose to share from Soul Check (the "share with our pastors" box).
# Nothing else from Soul Check is ever visible to admins.
class Admin::PrayerRequestsController < Admin::BaseController
  def index
    days   = params[:days].to_i
    @since = days.positive? ? days.clamp(7, 365) : 30
    @requests = SelfCheckEntry.shared_prayers.includes(:user).where("self_check_entries.updated_at >= ?", @since.days.ago)
                              .order(updated_at: :desc).limit(300)
    @connects = SelfCheckEntry.connect_requests.includes(:user).where("self_check_entries.updated_at >= ?", @since.days.ago)
                              .order(updated_at: :desc).limit(300).select(&:connect_shared?)
  end
end
