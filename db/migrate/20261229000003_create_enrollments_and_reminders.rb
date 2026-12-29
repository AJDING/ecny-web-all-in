# Course registration (free or paid), email-reminder preferences, and a log of reminders sent.
class CreateEnrollmentsAndReminders < ActiveRecord::Migration[7.2]
  def up
    add_column :courses, :price_cents, :integer, null: false, default: 0   # 0 = free
    add_column :courses, :currency,    :string,  null: false, default: "usd"

    create_table :enrollments do |t|
      t.references :user,   null: false, foreign_key: true
      t.references :course, null: false, foreign_key: true
      t.datetime :registered_at, null: false
      t.datetime :started_at       # set the first time they open the course after registering
      t.datetime :completed_at
      t.timestamps
    end
    add_index :enrollments, [:user_id, :course_id], unique: true

    add_column :users, :email_reminders, :boolean, null: false, default: true

    # One row per reminder email sent. anchor_at = the "last active" time the reminder was measured
    # from; when the person comes back, the anchor moves and the sequence starts over.
    create_table :reminder_deliveries do |t|
      t.references :user,   null: false, foreign_key: true
      t.references :course, foreign_key: true          # nil for account-level reminders
      t.string   :track,     null: false               # "account" | "course"
      t.string   :stage,     null: false               # "7d", "14d", "1m", … "12m"
      t.datetime :anchor_at, null: false
      t.datetime :sent_at,   null: false
      t.timestamps
    end
    add_index :reminder_deliveries, [:user_id, :track, :course_id, :anchor_at, :stage], unique: true, name: "idx_reminders_unique"

    # Anyone who already has Intro progress is treated as registered and started, so nobody is locked out.
    execute <<~SQL
      INSERT INTO enrollments (user_id, course_id, registered_at, started_at, created_at, updated_at)
      SELECT u.id, c.id, COALESCE(a.first_at, u.created_at), COALESCE(a.first_at, u.created_at), NOW(), NOW()
      FROM users u
      CROSS JOIN courses c
      JOIN (
        SELECT user_id, MIN(created_at) AS first_at FROM (
          SELECT user_id, created_at FROM lesson_completions
          UNION ALL SELECT user_id, created_at FROM assessment_results
        ) x GROUP BY user_id
      ) a ON a.user_id = u.id
      WHERE c.slug = 'intro'
      ON CONFLICT DO NOTHING
    SQL
  end

  def down
    drop_table :reminder_deliveries
    remove_column :users, :email_reminders
    drop_table :enrollments
    remove_column :courses, :currency
    remove_column :courses, :price_cents
  end
end
