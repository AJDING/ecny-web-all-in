module InsightsHelper
  # 12 → "12", 12.0 → "12", 3.25 → "3.3", nil → "—"
  def num(value, unit = "")
    return "—" if value.nil?
    value = value.round(1) if value.is_a?(Float)
    value = value.to_i if value.is_a?(Float) && (value % 1).zero?
    "#{value}#{unit}"
  end

  # "Church avg 54% · ▲ 12%" — how a number compares with the average on the level above it.
  def versus(value, average, unit: "", label: "Church avg")
    return "#{label} —" if average.nil?
    base = "#{label} #{num(average, unit)}"
    return base if value.nil?
    diff = (value - average).to_f.round(1)
    return "#{base} · even" if diff.zero?
    "#{base} · #{diff.positive? ? '▲' : '▼'} #{num(diff.abs, unit)}"
  end

  def status_label(status) = { completed: "Completed", in_progress: "In progress", registered: "Not started" }[status]
end
