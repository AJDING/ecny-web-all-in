# Soul Check written reflections (private to the person) and an optional prayer request.
# A prayer request is visible to the pastoral team ONLY when share_prayer_request is checked.
class AddReflectionsToSelfCheckEntries < ActiveRecord::Migration[7.2]
  def change
    add_column :self_check_entries, :reflections, :jsonb, null: false, default: {}   # { prompt_key => text }
    add_column :self_check_entries, :prayer_request, :text
    add_column :self_check_entries, :share_prayer_request, :boolean, null: false, default: false
    add_index  :self_check_entries, :share_prayer_request, where: "share_prayer_request"
  end
end
