# Soul Check: "Have someone from our team reach out to help me connect" (community / spiritual father /
# spiritual mother). Like a shared prayer request, it's visible to admins ONLY when the person ticks it.
class AddConnectRequestToSelfCheckEntries < ActiveRecord::Migration[7.2]
  def change
    add_column :self_check_entries, :connect_request, :boolean, null: false, default: false
  end
end
