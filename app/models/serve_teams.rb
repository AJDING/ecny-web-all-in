# Encounter Church serve teams and how "Your Design: Gifted to Serve" results point to them.
#
# Each team lists the assessment categories that matter most for it, weighted 1–3
# (3 = core to the role). A person's fit for a team = the weighted average of their scores in those
# categories (0–100), using every assessment they've completed. No new questions: it reads the
# Connection with God, Spiritual Gifts and Personal Design results they already have.
module ServeTeams
  Team = Struct.new(:key, :name, :ages, :lead, :blurb, :weights, keyword_init: true)

  TEAMS = [
    Team.new(key: "youth", name: "Youth Ministry", ages: "Middle & High School", lead: "Mikey Cabrera & David Wechsler",
             blurb: "Walk with students: lead small groups, mentor, and help teens encounter Jesus for themselves.",
             weights: { "Shepherding" => 3, "Exhortation" => 3, "Teaching" => 2, "Leadership" => 2, "Connector" => 2,
                        "Evangelism" => 1, "Pioneer" => 1, "Community & Conversation" => 1 }),
    Team.new(key: "kids", name: "Kids Ministry", ages: "Newborn–5th Grade", lead: "David Wechsler, Kids Ministry Director",
             blurb: "Teach and care for kids so every child knows they are loved by God and safe at church.",
             weights: { "Teaching" => 3, "Shepherding" => 3, "Anchor" => 2, "Helps" => 1, "Creative Expression" => 1,
                        "Mercy" => 1, "The Word" => 1 }),
    Team.new(key: "nursery", name: "Nursery & Preschool", ages: nil, lead: "Kali Schneider",
             blurb: "Love on our littlest ones with patience and gentleness, so parents can worship with peace of mind.",
             weights: { "Mercy" => 3, "Anchor" => 3, "Helps" => 2, "Shepherding" => 2, "Hospitality" => 1, "Serving" => 1 }),
    Team.new(key: "hub", name: "Merchandise & The Hub", ages: nil, lead: "Donna Belliveau",
             blurb: "Run the Hub and merch table: organized, welcoming, and ready with answers and next steps.",
             weights: { "Administration" => 3, "Hospitality" => 2, "Helps" => 2, "Connector" => 2, "Giving" => 1, "Serving" => 1 }),
    Team.new(key: "greeters", name: "Greeters & Parking", ages: nil, lead: "Wally King",
             blurb: "Be the first smile people see, from the parking lot to the front door.",
             weights: { "Hospitality" => 3, "Connector" => 3, "Evangelism" => 2, "Helps" => 2, "Serving" => 2, "Exhortation" => 1 }),
    Team.new(key: "ushers", name: "Ushers & Hosts", ages: nil, lead: "Wayne & Lisa Cavuto",
             blurb: "Help people find a seat, keep services flowing smoothly, and serve during offering and response times.",
             weights: { "Hospitality" => 3, "Helps" => 3, "Serving" => 2, "Discernment" => 1, "Administration" => 1,
                        "Anchor" => 1, "Connector" => 1 }),
    Team.new(key: "cafe", name: "Café", ages: nil, lead: "Larris Slayton",
             blurb: "Serve coffee and conversation, and create a place where people want to stay and connect.",
             weights: { "Hospitality" => 3, "Serving" => 3, "Helps" => 2, "Connector" => 2, "Community & Conversation" => 1 }),
    Team.new(key: "facilities", name: "Church Beautification & Facilities", ages: nil, lead: "Mike Cabrera",
             blurb: "Care for our building and grounds so every space is clean, beautiful and ready for people to meet God.",
             weights: { "Helps" => 3, "Serving" => 3, "Creation" => 3, "Anchor" => 2, "Creative Expression" => 1, "Solitude & Stillness" => 1 }),
    Team.new(key: "production", name: "Production, Sound & Tech", ages: nil, lead: "Bryan Glotzbach",
             blurb: "Run sound, lights, slides and live stream so nothing distracts from worship and the Word.",
             weights: { "Architect" => 3, "Creative Expression" => 2, "Helps" => 2, "Administration" => 2, "Worship" => 1, "Anchor" => 1 }),
    Team.new(key: "community", name: "Community Support Team", ages: nil, lead: "Sheryl Hazekamp",
             blurb: "Show Jesus' compassion in practical ways: meals, visits, care and support for people in need.",
             weights: { "Mercy" => 3, "Justice & Compassion" => 3, "Giving" => 2, "Shepherding" => 2, "Prayer & Intercession" => 1,
                        "Healing" => 1, "Faith" => 1 }),
    Team.new(key: "content", name: "Photography & Content Creation", ages: nil, lead: "Larris Slayton",
             blurb: "Capture and tell the stories of what God is doing, through photos, video and social content.",
             weights: { "Creative Expression" => 3, "Architect" => 2, "Creation" => 1, "Evangelism" => 1, "Pioneer" => 1, "Worship" => 1 }),
    Team.new(key: "security", name: "Security", ages: nil, lead: "Dante Walters",
             blurb: "Keep our church family safe with a watchful, calm and welcoming presence.",
             weights: { "Discernment" => 3, "Anchor" => 2, "Helps" => 2, "Leadership" => 2, "Intercession" => 1, "Faith" => 1 })
  ].freeze

  HIGHLY_RECOMMENDED = 3   # top teams shown as "Highly recommended"
  ALSO_EXPLORE       = 3   # the next ones, "Also worth exploring"

  Fit = Struct.new(:team, :score, :why, :rank, keyword_init: true) do
    def tier = rank <= HIGHLY_RECOMMENDED ? :high : (rank <= HIGHLY_RECOMMENDED + ALSO_EXPLORE ? :explore : :other)
  end

  def self.find(key) = TEAMS.find { |t| t.key == key }

  # { category => score } from every completed result.
  def self.scores_from(results) = results.select(&:complete?).each_with_object({}) { |r, h| h.merge!(r.scores) }

  # Ranked fits, best first. why = the categories that drove the fit: [[category, score], ...]
  def self.fits(scores)
    return [] if scores.empty?
    TEAMS.filter_map do |t|
      used = t.weights.select { |cat, _| scores.key?(cat) }
      next if used.empty?
      fit = (used.sum { |cat, w| w * scores[cat].to_f } / used.values.sum).round
      why = used.sort_by { |cat, w| -(w * scores[cat].to_f) }.first(3).map { |cat, _| [cat, scores[cat]] }
      [t, fit, why]
    end.sort_by { |t, fit, _| [-fit, t.name] }.each_with_index.map { |(t, fit, why), i| Fit.new(team: t, score: fit, why: why, rank: i + 1) }
  end

  def self.fits_for(user) = fits(scores_from(user.assessment_results.includes(:assessment).to_a))

  # How much of the picture we have: completed Your Design assessments out of all of them.
  def self.coverage(user)
    total = (Course.second_steps&.assessments || Assessment.all).size
    [user.assessment_results.where.not(completed_at: nil).count, total]
  end
end
