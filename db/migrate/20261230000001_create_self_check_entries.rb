# Soul Check: daily and weekly yes/no check-ins. Answers are private to the person:
# admins only ever see anonymous totals (see SelfCheckInsights).
class CreateSelfCheckEntries < ActiveRecord::Migration[7.2]
  def change
    create_table :self_check_entries do |t|
      t.references :user, null: false, foreign_key: true
      t.string :kind, null: false                  # "daily" | "weekly"
      t.date   :period_on, null: false             # the day (daily) or the Monday of the week (weekly)
      t.jsonb  :answers, null: false, default: {}  # { question_key => true/false }
      t.timestamps
    end
    add_index :self_check_entries, [:user_id, :kind, :period_on], unique: true

    add_column :users, :self_check_reminders, :string, null: false, default: "daily"   # daily | weekly | off
    add_column :users, :self_check_daily_reminded_on, :date
    add_column :users, :self_check_weekly_reminded_on, :date
  end
end
