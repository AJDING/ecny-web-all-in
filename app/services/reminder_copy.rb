# Wording for every reminder stage. Edit here to change what people receive.
# Each entry: subject (lambda), opener (lambda) — the first line of the email.
module ReminderCopy
  ACCOUNT = {
    "7d"  => { subject: ->(u) { "#{u.first_name}, your next step is waiting" },
               opener:  ->(u) { "It's been about a week since you joined All In, and we've been thinking about you." } },
    "14d" => { subject: ->(u) { "Still saving you a seat, #{u.first_name}" },
               opener:  ->(u) { "Two weeks ago you said yes to All In. That yes matters — and your place is still here." } },
    "1m"  => { subject: ->(u) { "A month in — there's still a place for you" },
               opener:  ->(u) { "It's been a month since we've seen you on All In. Life gets full; we understand." } },
    "2m"  => { subject: ->(u) { "We'd love to see you back, #{u.first_name}" },
               opener:  ->(u) { "It's been a couple of months, and we didn't want you to think we'd forgotten you." } },
    "4m"  => { subject: ->(u) { "Still here, still for you" },
               opener:  ->(u) { "Four months have gone by. Wherever this season has taken you, you're still part of this family." } },
    "6m"  => { subject: ->(u) { "Six months later — the door is still open" },
               opener:  ->(u) { "It's been half a year since you were last on All In. The door hasn't closed." } },
    "9m"  => { subject: ->(u) { "Checking in from Encounter" },
               opener:  ->(u) { "It's been nine months, and we're still praying for you by name." } },
    "11m" => { subject: ->(u) { "It's almost been a year, #{u.first_name}" },
               opener:  ->(u) { "It's almost been a year since you were last on All In. Before it does, we wanted you to hear this: you're still welcome here." } },
    "12m" => { subject: ->(u) { "It's been a year — and you're still welcome" },
               opener:  ->(u) { "It's been exactly a year since you were last on All In. This is our last reminder — but not our last prayer for you." } }
  }.freeze

  COURSE = {
    "7d"  => { subject: ->(u, c) { "Pick up where you left off: #{c.title}" },
               opener:  ->(u, c) { "It's been about a week since your last step in #{c.title}. You're closer than you think." } },
    "14d" => { subject: ->(u, c) { "Your next step in #{c.title}" },
               opener:  ->(u, c) { "Two weeks ago you were moving through #{c.title}. Your progress is saved right where you left it." } },
    "1m"  => { subject: ->(u, c) { "A month since your last step in #{c.title}" },
               opener:  ->(u, c) { "It's been a month since you worked on #{c.title}. Here's where you are and what's next." } },
    "2m"  => { subject: ->(u, c) { "#{c.title} is still waiting for you" },
               opener:  ->(u, c) { "It's been a couple of months since your last step in #{c.title}." } },
    "4m"  => { subject: ->(u, c) { "Come back to #{c.title}" },
               opener:  ->(u, c) { "Four months ago you started #{c.title}. Everything you've done is still saved." } },
    "6m"  => { subject: ->(u, c) { "Six months — #{c.title} is still open to you" },
               opener:  ->(u, c) { "It's been half a year since your last step in #{c.title}. You can pick up exactly where you stopped." } },
    "9m"  => { subject: ->(u, c) { "Still here for you: #{c.title}" },
               opener:  ->(u, c) { "It's been nine months since you worked on #{c.title}, and your place in it hasn't gone anywhere." } },
    "11m" => { subject: ->(u, c) { "Almost a year since your last step in #{c.title}" },
               opener:  ->(u, c) { "It's almost been a year since you last worked on #{c.title}. Finishing is still within reach." } },
    "12m" => { subject: ->(u, c) { "One year since your last step in #{c.title}" },
               opener:  ->(u, c) { "It's been exactly a year since your last step in #{c.title}. This is the last reminder we'll send about it — the course stays open whenever you're ready." } }
  }.freeze

  # Stages added in Admin → Settings that have no hand-written wording get a warm generic version.
  def self.account(stage)
    ACCOUNT.fetch(stage) do
      label = ReminderSchedule.find(stage)&.label || "a while"
      { subject: ->(u) { "#{u.first_name}, it's been #{label} — your place is still here" },
        opener:  ->(u) { "It's been #{label} since you were last on All In, and we wanted you to know you're still on our hearts." } }
    end
  end

  def self.course(stage)
    COURSE.fetch(stage) do
      label = ReminderSchedule.find(stage)&.label || "a while"
      { subject: ->(u, c) { "It's been #{label} — continue #{c.title}" },
        opener:  ->(u, c) { "It's been #{label} since your last step in #{c.title}. Your progress is saved right where you left it." } }
    end
  end
end
