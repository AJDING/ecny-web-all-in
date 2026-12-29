# The Vimeo thumbnail image for a video lesson. Used for the lesson tile on My Progress / Home
# when no thumbnail has been uploaded in Admin. Seeded from the church's Vimeo library.
class AddPosterUrlToLessons < ActiveRecord::Migration[7.2]
  def change
    add_column :lessons, :poster_url, :string
  end
end
