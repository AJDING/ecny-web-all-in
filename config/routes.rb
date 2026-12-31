Rails.application.routes.draw do
  # Every URL names its page. Old URLs (left in emails and bookmarks) redirect at the bottom of this file.

  # Account: /account/login, /account/register, /account/settings, /account/password/new …
  devise_for :users, path: "account",
             path_names: { sign_in: "login", sign_out: "logout", sign_up: "register", edit: "settings" },
             controllers: { sessions: "users/sessions", registrations: "users/registrations", passwords: "users/passwords", confirmations: "users/confirmations" }
  devise_scope :user do
    get "account/check-email", to: "users/confirmations#sent", as: :users_check_email
  end
  post "account/password_link", to: "account#password_link", as: :account_password_link  # emails a change-password link

  root "home#show"

  # Soul Check (daily & weekly check-ins; answers private to the person)
  get  "soul-check",             to: "self_checks#show",   as: :self_check
  get  "soul-check/reflections/:id", to: "self_checks#result", as: :self_check_result
  get  "soul-check/reflections/:id/edit", to: "self_checks#edit", as: :edit_self_check_entry
  patch "soul-check/reflections/:id", to: "self_checks#update", as: :self_check_entry
  get  "soul-check/:kind",       to: "self_checks#new",    as: :new_self_check, constraints: { kind: /daily|weekly/ }
  post "soul-check/:kind",       to: "self_checks#create", as: :self_check_entries, constraints: { kind: /daily|weekly/ }                           # Home dashboard: purpose, courses, your activity
  get  "my-next-step", to: "dashboard#show", as: :next_step   # the single "My Next Step" card (Intro)
  get  "courses", to: "courses#index", as: :courses             # all courses
  post "courses/:course_id/register", to: "enrollments#create", as: :course_enrollment   # paid courses (later)
  match "email/unsubscribe", to: "email_preferences#unsubscribe", via: %i[get post], as: :email_unsubscribe
  get  "faq",         to: "pages#faq"
  get  "terms",       to: "pages#terms"
  get  "privacy",     to: "pages#privacy"
  get  "up",          to: "rails/health#show" # uptime probe (Cloudflare / Render)

  resources :lessons, only: :show, path: "videos" do   # /videos/welcome-to-all-in
    post :complete, on: :member
  end

  resources :assessments, only: [:index, :show, :create] do
    post :submit,    on: :member, to: "assessments#create"       # answers form posts here
    get  :results,   on: :member
    post :interests, on: :member, to: "growth_interests#update"  # "I'd like to learn more about…"
  end
  get "my-profile", to: "assessments#plan", as: :my_plan   # My Profile: strengths + growth areas (Personal Ministry Plan)

  resource :appointment, only: [:show, :create], path: "all-in-sunday-gathering"   # RSVP for the gathering (Meet the Pastors)

  namespace :admin do
    root to: redirect("/admin/insights")         # Insights is the admin home
    post "login", to: "sessions#create", as: :session   # the admin-only sign-in on the lock screen
    resources :users, only: [:index, :show], path: "people" do   # /admin/people/42-jane-doe
      resources :notes, only: [:create, :destroy]   # private admin notes about a person
    end
    get "people/:user_id/courses/:id", to: "user_courses#show", as: :user_course   # one person in one course
    resources :courses, only: :show                  # course progress for everyone registered
    get "insights", to: "insights#index"
    get "insights/:id", to: "insights#show", as: :insight
    get "prayer-requests", to: "prayer_requests#index", as: :prayer_requests   # only requests people chose to share
    resource :settings, only: [:show, :update]   # site font and other admin-chosen options
    resources :lessons, only: [:index, :edit, :update], path: "videos"
    resources :assessments, only: [:index, :show]
    resources :appointments, only: [:index, :update], path: "rsvps"
  end

  # ---- Old URLs → their new names (GET only) ----
  keep_query = ->(path, req) { req.query_string.present? ? "#{path}?#{req.query_string}" : path }
  account_names = { "sign_in" => "login", "sign_up" => "register", "edit" => "settings", "sign_out" => "logout" }
  get "users/*rest", format: false, to: redirect { |p, req|
    rest = p[:rest].split("/").map { |seg| account_names.fetch(seg, seg) }.join("/")
    keep_query.call("/account/#{rest}", req)
  }
  get "my_progress", to: redirect { |_, _| "/#{Course.intro&.to_param || 'courses'}" }
  get "my_plan",     to: redirect("/my-profile")
  get "my_profile",  to: redirect("/my-profile")
  get "next_step",   to: redirect("/my-next-step")
  get "appointment", to: redirect("/all-in-sunday-gathering")
  get "gathering",   to: redirect("/all-in-sunday-gathering")
  get "lessons/:id", to: redirect("/videos/%{id}")
  get "soul-check/entries/*rest", format: false, to: redirect("/soul-check/reflections/%{rest}")
  get "courses/:id", to: "courses#show"                      # old /courses/slug → 301 to /<course-title>
  get "admin/users(/*rest)", format: false, to: redirect { |p, _| ["/admin/people", p[:rest]].compact.join("/") }
  get "admin/appointments",  to: redirect("/admin/rsvps")
  get "admin/lessons(/*rest)", format: false, to: redirect { |p, _| ["/admin/videos", p[:rest]].compact.join("/") }

  # A course's own page: /intro-all-in-first-steps, /your-design-gifted-to-serve (must stay last).
  get ":id", to: "courses#show", as: :course,
      constraints: ->(req) { Course.listed.any? { |c| c.to_param == req.path.delete_prefix("/") } }
end
