class Admin::NotesController < Admin::BaseController
  def create
    user = User.find(params[:user_id])
    note = user.admin_notes.build(author: current_user, body: params.dig(:admin_note, :body))
    if note.save
      redirect_to admin_user_path(user, anchor: "notes"), notice: "Note saved."
    else
      redirect_to admin_user_path(user, anchor: "notes"), alert: "Write something before saving."
    end
  end

  def destroy
    note = AdminNote.find(params[:id])
    return redirect_to(admin_user_path(note.user, anchor: "notes"), alert: "Only the admin who wrote a note can delete it.") unless note.author_id == current_user.id
    note.destroy!
    redirect_to admin_user_path(note.user, anchor: "notes"), notice: "Note deleted."
  end
end
