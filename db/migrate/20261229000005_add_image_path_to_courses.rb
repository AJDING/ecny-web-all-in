# Cover photo for a course (a file under app/assets/images, e.g. "courses/intro.jpg").
class AddImagePathToCourses < ActiveRecord::Migration[7.2]
  def change
    add_column :courses, :image_path, :string
  end
end
