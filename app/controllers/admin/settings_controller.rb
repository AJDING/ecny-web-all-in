class Admin::SettingsController < Admin::BaseController
  def show
    @font      = SiteSetting.font_key
    @reminders = ReminderSchedule.rows
  end

  def update
    case params[:section]
    when "reminders" then update_reminders
    else update_font
    end
  end

  private

  def update_font
    font = params.dig(:settings, :font).to_s
    if SiteSetting::FONTS.key?(font)
      SiteSetting.put("font", font)
      redirect_to admin_settings_path, notice: "Site font set to #{SiteSetting::FONTS[font][:label]}."
    else
      redirect_to admin_settings_path, alert: "Unknown font choice."
    end
  end

  def update_reminders
    if params[:reset].present?
      ReminderSchedule.reset!
      return redirect_to admin_settings_path(anchor: "reminders"), notice: "Reminder schedule reset to the original 9 emails."
    end
    rows = params.fetch(:reminders, {}).to_unsafe_h.values
    ReminderSchedule.save!(rows)
    n = ReminderSchedule.rows.size
    redirect_to admin_settings_path(anchor: "reminders"),
                notice: n.zero? ? "Reminder emails are off (no reminders in the schedule)." : "Reminder schedule saved: #{n} email#{'s' unless n == 1}."
  end
end
