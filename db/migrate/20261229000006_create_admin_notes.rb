# Private notes admins keep about a person (pastoral follow-up, conversations, prayer needs).
# Only visible in Admin → People; never shown to the person.
class CreateAdminNotes < ActiveRecord::Migration[7.2]
  def change
    create_table :admin_notes do |t|
      t.references :user,   null: false, foreign_key: true                      # who the note is about
      t.references :author, foreign_key: { to_table: :users }                    # which admin wrote it (kept if that admin is removed)
      t.text :body, null: false
      t.timestamps
    end
  end
end
