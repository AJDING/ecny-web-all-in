# The Soul Check questions, areas and encouragement. Plain Ruby (no table).
#
# Every question is phrased so "Yes" is the life-giving answer, and nothing asks for details.
# A "No" is never scored or graded: it simply shows a gentle, practical next step.
#
# Drawn from: the Ignatian Examen (noticing God, gratitude, honesty about feelings), renewing the
# mind with truth (Rom 12:2; Bethel / Steve Backlund's lies-to-truth declarations, RTF's ungodly →
# godly beliefs and forgiveness), Bethel SOZO's focus on connection with the Father, Son and Spirit,
# everyday wellbeing basics used by counselors and health coaches (sleep, movement, connection,
# rest; Bryan Johnson's "basics first"), Tony Robbins' gratitude priming, Landmark's "honor your
# word", and church spiritual-health checks (Sabbath, community, mentoring, serving, generosity).
module SelfCheck
  # weight: 3 = a core support question (having and reaching for help, community, spiritual parents).
  #   These lead the person's feedback and count more in the anonymous group totals.
  # follow_up: a gentle question shown only when the answer is "No" (optional to answer).
  Question = Struct.new(:key, :area, :text, :nudge, :verse, :info, :weight, :follow_up, keyword_init: true) do
    def core? = weight.to_i >= 3
  end
  FollowUp = Struct.new(:key, :text, :hint, :topic, keyword_init: true)

  AREAS = {
    "spirit"  => { label: "Spirit",        blurb: "Your connection with God",
                   affirm: "God is getting room in your life. Keep showing up; that's how closeness with Him grows.",
                   church_idea: "Offer simple on-ramps to prayer and Scripture: a reading plan, a prayer night, or a short devotional series." },
    "mind"    => { label: "Mind",          blurb: "Renewing your mind with truth",
                   affirm: "You're filling your mind with truth. That's renewing your mind in action (Romans 12:2).",
                   church_idea: "Teach on renewing the mind: noticing lies and replacing them with God's truth, with declarations people can use daily." },
    "heart"   => { label: "Heart",         blurb: "How you're really doing inside",
                   affirm: "You're being honest and keeping your heart free. That's what emotional health looks like.",
                   church_idea: "Make prayer and pastoral care easy to ask for; consider teaching on emotional health and forgiveness." },
    "body"    => { label: "Body",          blurb: "Rest, movement and care",
                   affirm: "You're caring for the body God gave you. Rest and movement make everything else easier.",
                   church_idea: "Model and teach Sabbath rest and healthy rhythms, especially for volunteers and leaders." },
    "people"  => { label: "Relationships", blurb: "Community, mentors, and the people you sow into",
                   affirm: "You're connected and pouring into others. Community is where we grow.",
                   church_idea: "Strengthen connection: small groups, mentoring (spiritual fathers and mothers), and easy ways to invite others in." },
    "purpose" => { label: "Purpose",       blurb: "Your word, your gifts, your stewardship",
                   affirm: "You're living with integrity and using your gifts. That's faithful stewardship.",
                   church_idea: "Make next steps to serve clear and simple, and offer stewardship or budgeting help." }
  }.freeze

  SPIRITUAL_FATHER_INFO = "This isn't your biological dad. It's someone else in your life who can be a father figure to you in the faith. " \
    "In Scripture, a spiritual father is a mature believer who loves you like family: " \
    "he prays for you, models following Jesus, and speaks into your life with encouragement and loving correction, " \
    "the way Paul was a father to Timothy and the Corinthians (1 Corinthians 4:14–16; 1 Thessalonians 2:11–12; 2 Timothy 1:2). " \
    "It's a relationship, not a title, and it always points you to God, our true Father.".freeze

  SPIRITUAL_MOTHER_INFO = "This isn't your biological mom. It's someone else in your life who can be a mother figure to you in the faith. " \
    "In Scripture, a spiritual mother is a mature believer who nurtures you like family: " \
    "she prays for you, encourages you, and shows you how to walk with Jesus through everyday life " \
    "(Titus 2:3–5). Paul even honored one as \"a mother to me\" (Romans 16:13). " \
    "It's a relationship, not a title, and it always points you to God.".freeze

  MENTOR_INFO = "A spiritual mentor is a believer a few steps ahead of you who meets with you, prays for you and helps you grow, " \
    "like Paul with Timothy (2 Timothy 2:2). It can be a small-group leader, a pastor, or a mature friend.".freeze

  DAILY = [
    Question.new(key: "d_god", area: "spirit", text: "Did you spend a few moments with God today: prayer, worship, or Scripture?",
                 nudge: "Even two minutes counts. Tonight, try the Examen: ask the Holy Spirit to walk back through your day with you and show you where He was.",
                 verse: "Come near to God and He will come near to you. — James 4:8"),
    Question.new(key: "d_noticed", area: "spirit", text: "Did you notice God's goodness somewhere in your day?",
                 nudge: "Look back over today and name one small gift: a conversation, a meal, a moment of beauty. Noticing grows with practice.",
                 verse: "Every good and perfect gift is from above. — James 1:17"),
    Question.new(key: "d_grateful", area: "mind", text: "Did you thank God for at least one specific thing today?",
                 nudge: "Name three things you're grateful for right now, out loud if you can. Gratitude steadies the mind and crowds out worry.",
                 verse: "With thanksgiving, present your requests to God. And the peace of God… will guard your hearts and your minds. — Philippians 4:6–7"),
    Question.new(key: "d_truth", area: "mind", text: "Did you think or speak something true and hopeful over your life today?",
                 nudge: "Choose one truth to say tomorrow morning, like \"I am deeply loved by God\" (1 John 3:1). Renewing your mind is trading a lie for the truth, one thought at a time.",
                 verse: "Be transformed by the renewing of your mind. — Romans 12:2"),
    Question.new(key: "d_honest", area: "heart", text: "Were you honest with yourself and God about how you're really feeling?",
                 nudge: "Feelings aren't good or bad; they're information. Tell God plainly how you feel. The Psalms are full of honest prayers.",
                 verse: "Pour out your hearts to Him, for God is our refuge. — Psalm 62:8"),
    Question.new(key: "d_rest", area: "body", text: "Did you get the rest you needed last night?",
                 nudge: "Protect tonight: a steady bedtime and a calm wind-down (screens away, a book, a short walk) make the biggest difference.",
                 verse: "He grants sleep to those He loves. — Psalm 127:2"),
    Question.new(key: "d_move", area: "body", text: "Did you move your body or step outside today?",
                 nudge: "A 10-minute walk counts. Movement and daylight lift energy and mood.",
                 verse: "Your body is a temple of the Holy Spirit. — 1 Corinthians 6:19"),
    Question.new(key: "d_connect", area: "people", text: "Did you have a real conversation with someone today?",
                 nudge: "Send one message to someone you care about, or call a friend tomorrow. We're made for connection.",
                 verse: "Two are better than one… if either of them falls down, one can help the other up. — Ecclesiastes 4:9–10"),
    Question.new(key: "d_helper", area: "people", weight: 3, info: MENTOR_INFO,
                 text: "Is there someone you can go to for help (a mentor, coach or friend) who loves you and is ready to sow into you when you need it?",
                 nudge: "Ask God to show you one person who could be that for you, and take a first small step toward them. Our pastors would love to help you find a mentor.",
                 verse: "Plans fail for lack of counsel, but with many advisers they succeed. — Proverbs 15:22"),
    Question.new(key: "d_willing", area: "people", weight: 3,
                 text: "Are you willing to reach out to a mentor, coach or someone who loves you when you need help?",
                 nudge: "Asking for help is strength, not weakness. Next time something feels heavy, try sending one honest text: \"Could we talk this week?\"",
                 verse: "Carry each other's burdens, and in this way you will fulfill the law of Christ. — Galatians 6:2"),
    Question.new(key: "d_kind", area: "purpose", text: "Did you do something kind or helpful for someone today?",
                 nudge: "Tomorrow, look for one small way to bless someone: a word of encouragement, a hand, a prayer. Sowing into others brings life back to us too.",
                 verse: "Whoever refreshes others will be refreshed. — Proverbs 11:25"),
    Question.new(key: "d_word", area: "purpose", text: "Did you keep your word today, or let people know when plans changed?",
                 nudge: "If something slipped, simply let the person know and choose a new time. Honoring your word builds trust, with others and with yourself.",
                 verse: "All you need to say is simply 'Yes' or 'No.' — Matthew 5:37")
  ].freeze

  WEEKLY = [
    Question.new(key: "w_church", area: "spirit", text: "Did you gather with your church family this week (in person or online)?",
                 nudge: "Plan your next Sunday now. You belong here, even if you slip in late and sit in the back.",
                 verse: "Let us not give up meeting together, but encourage one another. — Hebrews 10:25"),
    Question.new(key: "w_rhythm", area: "spirit", text: "Are you supporting yourself spiritually, making room for God in your weekly rhythm?",
                 nudge: "Pick one rhythm for this week: a set prayer time, a Bible reading plan, or worship on your commute.",
                 verse: "Come to me, all you who are weary and burdened, and I will give you rest. — Matthew 11:28"),
    Question.new(key: "w_supported", area: "spirit", text: "Do you feel spiritually supported right now?",
                 nudge: "You don't have to walk alone. Join a small group, come to the All In Gathering, or ask our team to pray with you.",
                 verse: "Carry each other's burdens. — Galatians 6:2"),
    Question.new(key: "w_feed", area: "mind", text: "Did you feed your mind with things that build you up (Scripture, worship, good messages or books)?",
                 nudge: "Swap one scrolling session this week for a sermon, a worship playlist, or a few chapters of Scripture. What you feed grows.",
                 verse: "Whatever is true, whatever is noble… think about such things. — Philippians 4:8"),
    Question.new(key: "w_lies", area: "mind", text: "Did you trade a discouraging thought for God's truth this week?",
                 nudge: "Write down one thought that keeps discouraging you, then what God says instead, and read it each morning. Ask the Holy Spirit: \"What's the truth You want me to know?\"",
                 verse: "You will know the truth, and the truth will set you free. — John 8:32"),
    Question.new(key: "w_talk", area: "heart", text: "Do you have someone you can talk to openly when life feels heavy?",
                 nudge: "Think of one safe person, or reach out to our pastoral team. You never have to carry heavy things alone.",
                 verse: "God sets the lonely in families. — Psalm 68:6"),
    Question.new(key: "w_forgive", area: "heart", text: "Are you choosing to forgive and release offenses as they come up?",
                 nudge: "Forgiveness is a choice and often a process. Try praying: \"Lord, I choose to forgive and release them to You. Heal my heart.\"",
                 verse: "Forgive as the Lord forgave you. — Colossians 3:13"),
    Question.new(key: "w_sabbath", area: "body", text: "Did you take real time to rest this week, a Sabbath?",
                 nudge: "Put a few hours of rest on your calendar this week: no work, just things that refill you and time with God.",
                 verse: "The Sabbath was made for man. — Mark 2:27"),
    Question.new(key: "w_care", area: "body", text: "Are you caring for your body this week: sleep, movement, and nourishing food?",
                 nudge: "Pick just one: a steady bedtime, a daily walk, or one more vegetable a day. The basics do the heavy lifting.",
                 verse: "I pray that you may enjoy good health, even as your soul is getting along well. — 3 John 1:2"),
    Question.new(key: "w_community", area: "people", weight: 3,
                 text: "Are you surrounded by a community of friends or family who love you and are ready to sow into you?",
                 follow_up: FollowUp.new(key: "f_community", topic: "community", text: "Would you like to find a community to do life with, like a small group?", hint: "No pressure. It just helps us know."),
                 nudge: "Community usually starts small: one group, one table, one conversation. Try an Encounter Group or stay for coffee after service this Sunday.",
                 verse: "God sets the lonely in families. — Psalm 68:6"),
    Question.new(key: "w_father", area: "people", weight: 3, info: SPIRITUAL_FATHER_INFO,
                 text: "Do you have a spiritual father in your life?",
                 follow_up: FollowUp.new(key: "f_father", topic: "spiritual father", text: "If the right person came along, would you be open to having a spiritual father?", hint: "Totally your call, now or later."),
                 nudge: "Spiritual fathers are a gift God brings over time. Stay planted, serve alongside mature believers, and ask God to connect you.",
                 verse: "You do not have many fathers, for in Christ Jesus I became your father through the gospel. — 1 Corinthians 4:15"),
    Question.new(key: "w_mother", area: "people", weight: 3, info: SPIRITUAL_MOTHER_INFO,
                 text: "Do you have a spiritual mother in your life?",
                 follow_up: FollowUp.new(key: "f_mother", topic: "spiritual mother", text: "If the right person came along, would you be open to having a spiritual mother?", hint: "Totally your call, now or later."),
                 nudge: "Spiritual mothers are a gift God brings over time. Stay planted, serve alongside mature believers, and ask God to connect you.",
                 verse: "Greet Rufus… and his mother, who has been a mother to me, too. — Romans 16:13"),
    Question.new(key: "w_family", area: "people", text: "Did you spend quality time with family or friends this week?",
                 nudge: "Schedule one unhurried meal or call this week with someone you love.",
                 verse: "They broke bread in their homes and ate together with glad and sincere hearts. — Acts 2:46"),
    Question.new(key: "w_sowing", area: "people", text: "Is there someone you're actively sowing into: encouraging, mentoring, or praying for?",
                 nudge: "Ask God who He's placed in your path. A weekly text of encouragement or a regular prayer for them is a beautiful start.",
                 verse: "Let us not become weary in doing good, for at the proper time we will reap a harvest. — Galatians 6:9"),
    Question.new(key: "w_finances", area: "purpose", text: "Do you feel at peace about how you're stewarding your finances?",
                 nudge: "Peace often starts with clarity: write down what comes in and goes out, and invite God into your plan. Our team can point you to budgeting help.",
                 verse: "Seek first His kingdom and His righteousness, and all these things will be given to you as well. — Matthew 6:33"),
    Question.new(key: "w_serve", area: "purpose", text: "Did you use your gifts to serve or bless others this week?",
                 nudge: "Look for one place to serve this week, at church or in your neighborhood. Your Design: Gifted to Serve can show you where you shine.",
                 verse: "Each of you should use whatever gift you have received to serve others. — 1 Peter 4:10"),
    Question.new(key: "w_dream", area: "purpose", text: "Are you taking steps toward something God has put on your heart?",
                 nudge: "Write down one dream or calling and one small step you can take this week. Small, faithful steps move you forward.",
                 verse: "We are God's handiwork, created in Christ Jesus to do good works, which God prepared in advance for us to do. — Ephesians 2:10")
  ].freeze

  # A truth to carry, rotated by day. Declarations in the spirit of Bethel's renewing-the-mind teaching.
  TRUTHS = [
    ["I am deeply loved by my Father.", "1 John 3:1"],
    ["God is with me, and He is for me.", "Romans 8:31"],
    ["I have the mind of Christ.", "1 Corinthians 2:16"],
    ["God's mercies are new for me this morning.", "Lamentations 3:22–23"],
    ["I am not alone; I belong to God's family.", "Ephesians 2:19"],
    ["God has not given me a spirit of fear, but of power, love and a sound mind.", "2 Timothy 1:7"],
    ["I can do all things through Christ who strengthens me.", "Philippians 4:13"],
    ["Nothing can separate me from the love of God.", "Romans 8:38–39"],
    ["God is renewing me day by day.", "2 Corinthians 4:16"],
    ["I am God's handiwork, made on purpose for a purpose.", "Ephesians 2:10"]
  ].freeze

  # Written reflections: short, optional, private to the person (no one at the church sees them).
  Prompt = Struct.new(:key, :label, :hint, :placeholder, keyword_init: true)
  WRITTEN = {
    "daily" => [
      Prompt.new(key: "r_thankful", label: "What are you most thankful to God for today?",
                 hint: "The good moments, big or small.", placeholder: "A conversation, an answered prayer, a quiet moment…"),
      Prompt.new(key: "r_trusting", label: "Where would you like to grow, or what are you still trusting God for?",
                 hint: "Be honest. This is between you and God, and He hears every prayer (1 John 5:14).", placeholder: "Something I'd like to change, or something I'm waiting on God for…"),
      Prompt.new(key: "r_looking", label: "What are you looking forward to seeing God do?",
                 hint: nil, placeholder: "Tomorrow, this week, in my family…")
    ],
    "weekly" => [
      Prompt.new(key: "r_thankful", label: "What were the highlights of your week that you're most thankful to God for?",
                 hint: "Look back and name the good.", placeholder: "Moments, people, answered prayers…"),
      Prompt.new(key: "r_trusting", label: "Where would you like to grow, or what are you still trusting God for?",
                 hint: "Be honest. This is between you and God, and He hears every prayer (1 John 5:14).", placeholder: "Something I'd like to change, or something I'm waiting on God for…"),
      Prompt.new(key: "r_looking", label: "What are you looking forward to seeing God do this coming week?",
                 hint: nil, placeholder: "At home, at work, in my heart…"),
      Prompt.new(key: "r_truth", label: "Is there a discouraging thought you'd like to trade for God's truth? What's the truth?",
                 hint: "Renewing your mind is replacing a lie with the truth (Romans 12:2).", placeholder: "Thought: ___. Truth: ___."),
      Prompt.new(key: "r_bless", label: "Who would you like to encourage or bless this week?",
                 hint: nil, placeholder: "A name, and maybe one way to bless them…")
    ]
  }.freeze
  PRAYER_HINT = "Only if you check the box below will our pastors and prayer team see this request (with your name) so they can pray for you. Otherwise it stays private, just between you and God.".freeze
  MAX_TEXT = 2000

  def self.written(kind) = WRITTEN.fetch(kind.to_s, WRITTEN["daily"])

  KINDS = %w[daily weekly].freeze

  def self.questions(kind) = kind.to_s == "weekly" ? WEEKLY : DAILY
  def self.question(key)   = (DAILY + WEEKLY).find { |q| q.key == key }
  def self.truth_for(date) = TRUTHS[date.yday % TRUTHS.size]
  def self.minutes(kind)   = kind.to_s == "weekly" ? 4 : 2
  def self.follow_ups(kind) = questions(kind).filter_map(&:follow_up)
  def self.follow_up(key)   = (DAILY + WEEKLY).filter_map(&:follow_up).find { |f| f.key == key }

  # Weekly check-ins belong to the week starting Monday.
  def self.period_for(kind, date = Date.current) = kind.to_s == "weekly" ? date.beginning_of_week(:monday) : date
end
