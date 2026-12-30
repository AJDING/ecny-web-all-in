Rails.application.routes.draw do
  devise_for :users, controllers: { sessions: "users/sessions", registrations: "users/registrations", passwords: "users/passwords", confirmations: "users/confirmations" }
  devise_scope :user do
    get "users/check-email", to: "users/confirmations#sent", as: :users_check_email
  end
  post "account/password_link", to: "account#password_link", as: :account_password_link  # emails a change-password link

  root "home#show"

  # Soul Check (daily & weekly check-ins; answers private to the person)
  get  "soul-check",             to: "self_checks#show",   as: :self_check
  get  "soul-check/entries/:id", to: "self_checks#result", as: :self_check_result
  get  "soul-check/entries/:id/edit", to: "self_checks#edit", as: :edit_self_check_entry
  patch "soul-check/entries/:id", to: "self_checks#update", as: :self_check_entry
  get  "soul-check/:kind",       to: "self_checks#new",    as: :new_self_check, constraints: { kind: /daily|weekly/ }
  post "soul-check/:kind",       to: "self_checks#create", as: :self_check_entries, constraints: { kind: /daily|weekly/ }                           # Home dashboard: purpose, courses, your activity
  get  "next_step",   to: "dashboard#show"   # the single "My Next Step" card (Intro)
  resources :courses, only: [:index, :show] do  # all courses; /courses/intro → My Progress
    resource :enrollment, only: :create          # "Register"
  end
  match "email/unsubscribe", to: "email_preferences#unsubscribe", via: %i[get post], as: :email_unsubscribe
  get  "my_progress", to: "progress#show"    # full pathway view
  get  "faq",         to: "pages#faq"
  get  "terms",       to: "pages#terms"
  get  "privacy",     to: "pages#privacy"
  get  "up",          to: "rails/health#show" # uptime probe (Cloudflare / Render)

  resources :lessons, only: :show do
    post :complete, on: :member
  end

  resources :assessments, only: [:index, :show, :create] do
    post :submit,    on: :member, to: "assessments#create"       # answers form posts here
    get  :results,   on: :member
    post :interests, on: :member, to: "growth_interests#update"  # "I'd like to learn more about…"
  end
  get "my_plan",    to: "assessments#plan"   # My Profile: strengths + growth areas (Personal Ministry Plan)
  get "my_profile", to: redirect("/my_plan")

  resource :appointment, only: [:show, :create]  # Step Three: RSVP for the All In Sunday Gathering
  get "gathering", to: redirect("/appointment")

  namespace :admin do
    root to: redirect("/admin/insights")         # Insights is the admin home
    resources :users, only: [:index, :show] do
      resources :notes, only: [:create, :destroy]   # private admin notes about a person
    end
    get "users/:user_id/courses/:id", to: "user_courses#show", as: :user_course   # one person in one course
    resources :courses, only: :show                  # course progress for everyone registered
    get "insights", to: "insights#index"
    get "insights/:id", to: "insights#show", as: :insight
    resource :settings, only: [:show, :update]   # site font and other admin-chosen options
    resources :lessons, only: [:index, :edit, :update]
    resources :assessments, only: [:index, :show]
    resources :appointments, only: [:index, :update]
  end
end
