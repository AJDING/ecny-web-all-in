class UserVisit < ApplicationRecord
  NEW_SESSION_AFTER = 30.minutes

  belongs_to :user

  # Called once per signed-in page view (cheap: one indexed upsert-style write).
  def self.record!(user, at: Time.current)
    day   = at.in_time_zone.to_date
    visit = find_or_initialize_by(user: user, visited_on: day)
    if visit.new_record?
      visit.assign_attributes(sessions: 1, page_views: 1, last_seen_at: at)
    else
      visit.sessions   += 1 if visit.last_seen_at < at - NEW_SESSION_AFTER
      visit.page_views += 1
      visit.last_seen_at = at
    end
    visit.save!
  rescue ActiveRecord::RecordNotUnique
    retry
  end
end
