# The inactivity-reminder schedule, editable in Admin → Settings. Shared by both reminder tracks
# (account and course). Stored as JSON in SiteSetting "reminder_schedule": [{"amount":7,"unit":"day"}, …]
class ReminderSchedule
  UNITS = %w[second minute hour day week month year].freeze
  DEFAULT = [
    [7, "day"], [2, "week"], [1, "month"], [2, "month"], [4, "month"],
    [6, "month"], [9, "month"], [11, "month"], [12, "month"]
  ].map { |a, u| { "amount" => a, "unit" => u } }.freeze
  MAX_ROWS = 30

  Stage = Struct.new(:key, :duration, :label, :amount, :unit, keyword_init: true)

  def self.rows
    raw = JSON.parse(SiteSetting.fetch("reminder_schedule", "null")) rescue nil
    clean(raw.presence || DEFAULT)
  end

  def self.save!(rows) = SiteSetting.put("reminder_schedule", clean(rows).to_json)
  def self.reset!     = SiteSetting.put("reminder_schedule", DEFAULT.to_json)

  # Valid, de-duplicated rows, shortest wait first.
  def self.clean(rows)
    Array(rows).filter_map do |r|
      r = r.to_h.stringify_keys
      amount, unit = r["amount"].to_i, r["unit"].to_s
      { "amount" => amount, "unit" => unit } if amount.positive? && amount <= 1000 && UNITS.include?(unit)
    end.uniq { |r| duration(r).to_i }.sort_by { |r| duration(r).to_i }.first(MAX_ROWS)
  end

  def self.stages = rows.map { |r| Stage.new(key: key_for(r), duration: duration(r), label: label(r), amount: r["amount"], unit: r["unit"]) }

  def self.duration(r) = r["amount"].to_i.public_send(r["unit"].pluralize)
  def self.label(r)    = "#{r['amount']} #{r['amount'].to_i == 1 ? r['unit'] : r['unit'].pluralize}"

  # Stable keys. Days and weeks are expressed in days so "2 weeks" stays "14d" (matches emails already sent).
  def self.key_for(r)
    a = r["amount"].to_i
    case r["unit"]
    when "day"    then "#{a}d"
    when "week"   then "#{a * 7}d"
    when "month"  then "#{a}m"
    when "year"   then "#{a}y"
    when "hour"   then "#{a}h"
    when "minute" then "#{a}min"
    else "#{a}s"
    end
  end

  def self.find(key) = stages.find { |s| s.key == key }
end
