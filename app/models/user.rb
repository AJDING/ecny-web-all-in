class User < ApplicationRecord
  # :confirmable is used ONLY for email changes (reconfirmable): new sign-ups are auto-confirmed
  # below so nobody is blocked from starting All In, but changing your email requires clicking a
  # link sent to the new address before it takes effect.
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable, :confirmable

  has_many :lesson_completions, dependent: :destroy
  has_many :completed_lessons, through: :lesson_completions, source: :lesson
  has_many :assessment_results, dependent: :destroy
  has_many :growth_interests, dependent: :destroy
  has_one  :appointment, dependent: :destroy
  has_many :user_visits, dependent: :delete_all
  has_many :enrollments, dependent: :destroy
  has_many :reminder_deliveries, dependent: :delete_all
  has_many :self_check_entries, dependent: :delete_all                                     # private to the person
  has_many :admin_notes, dependent: :delete_all                                            # notes about this person
  has_many :authored_admin_notes, class_name: "AdminNote", foreign_key: :author_id, dependent: :nullify


  SELF_CHECK_REMINDERS = { "daily" => "Daily and weekly", "weekly" => "Weekly only (Sundays)", "off" => "Off" }.freeze
  validates :self_check_reminders, inclusion: { in: SELF_CHECK_REMINDERS.keys }
  validates :first_name, :last_name, presence: true
  normalizes :first_name, :last_name, with: ->(v) { v.strip }
  validates :phone_country, inclusion: { in: CountryCodes::LIST.map { |_, iso, _| iso } }

  # Phone is stored as E.164 ("+15855550123"). Forms edit the national part separately.
  attr_writer :phone_number
  before_validation :compose_phone

  def phone_number
    @phone_number || (phone.present? ? phone.delete_prefix("+#{CountryCodes.dial(phone_country)}") : "")
  end

  def phone_display
    phone.present? ? "+#{CountryCodes.dial(phone_country)} #{phone_number}" : nil
  end

  def send_password_change_link
    send_reset_password_instructions
  end

  # New-account links last 3 days; email-change links keep the short window in config/initializers/devise.rb.
  def confirmation_period_expired?
    window = pending_reconfirmation? ? self.class.confirm_within : NEW_ACCOUNT_CONFIRM_WITHIN
    confirmation_sent_at.present? && Time.now.utc > confirmation_sent_at.utc + window
  end
  NEW_ACCOUNT_CONFIRM_WITHIN = 3.days

  # Devise hook. Welcome email goes out when a NEW account is confirmed (not on an email change).
  def after_confirmation
    send_welcome_email if confirmed_at_before_last_save.nil?
  end

  private

  def send_welcome_email
    AllInMailer.welcome(self).deliver_later
  end

  def compose_phone
    return if @phone_number.nil?
    digits = @phone_number.gsub(/\D/, "")
    self.phone = digits.present? ? "+#{CountryCodes.dial(phone_country)}#{digits}" : nil
  end

  public

  def full_name = "#{first_name} #{last_name}"
  # Admin URLs show the person's name: /admin/people/42-jane-doe (User.find still reads the id).
  def to_param  = persisted? ? [id, full_name.parameterize].reject(&:blank?).join("-") : nil
  def initials  = "#{first_name.first}#{last_name.first}".upcase

  def completed?(lesson) = completed_lesson_ids.include?(lesson.id)
  def completed_lesson_ids = @completed_lesson_ids ||= lesson_completions.pluck(:lesson_id)

  def result_for(assessment)
    assessment_results.find { |r| r.assessment_id == assessment.id }
  end

  def pathway = @pathway ||= Pathway.new(self)          # the Intro course
  def activity = @activity ||= UserActivity.new(self)  # home-page metrics

  def enrollment_for(course) = course && enrollments.find { |e| e.course_id == course.id }
  def enrolled?(course)      = enrollment_for(course).present?

  # Last time they were on the site at all (falls back to sign-up time).
  def last_active_at = [user_visits.maximum(:last_seen_at), created_at].compact.max

  # Signed, non-expiring token for the one-click "stop reminder emails" link.
  def unsubscribe_token = signed_id(purpose: :unsubscribe)

  # ---- Profile: what the assessments say about this person ----
  # Top categories across every completed assessment: [[assessment, [[category, score], ...]], ...]
  def strengths
    assessment_results.includes(:assessment).select(&:complete?).sort_by { |r| r.assessment.position }
      .map { |r| [r.assessment, r.top] }
  end

  # Categories the person asked to learn more about, grouped by assessment.
  def growth_areas
    growth_interests.includes(:assessment).group_by(&:assessment).sort_by { |a, _| a.position }
      .map { |a, list| [a, list.map(&:category)] }
  end

  def growth_interest?(assessment, category)
    growth_interests.any? { |g| g.assessment_id == assessment.id && g.category == category }
  end
end
