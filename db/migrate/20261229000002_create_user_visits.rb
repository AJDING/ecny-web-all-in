# One row per person per day they used the site. `sessions` counts separate visits that day
# (a new visit = 30+ minutes since their last page view). Powers the home-page activity metrics.
class CreateUserVisits < ActiveRecord::Migration[7.2]
  def change
    create_table :user_visits do |t|
      t.references :user, null: false, foreign_key: true
      t.date     :visited_on,   null: false
      t.integer  :sessions,     null: false, default: 1
      t.integer  :page_views,   null: false, default: 1
      t.datetime :last_seen_at, null: false
      t.timestamps
    end
    add_index :user_visits, [:user_id, :visited_on], unique: true
  end
end
