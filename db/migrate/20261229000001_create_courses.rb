# Turns All In into a home for many courses. The existing three steps become the first
# course, "Intro: Encounter Church First Steps". Step slugs/positions become unique per course.
class CreateCourses < ActiveRecord::Migration[7.2]
  def up
    create_table :courses do |t|
      t.string  :slug,      null: false
      t.string  :title,     null: false
      t.string  :subtitle                       # one line under the title on cards
      t.text    :summary                        # a short paragraph on the course page / card
      t.integer :position,  null: false, default: 0
      t.string  :status,    null: false, default: "open"   # open | coming_soon | hidden
      t.timestamps
    end
    add_index :courses, :slug, unique: true

    add_reference :steps, :course, foreign_key: true

    intro_id = execute(<<~SQL).first["id"]
      INSERT INTO courses (slug, title, subtitle, summary, position, status, created_at, updated_at)
      VALUES ('intro', 'Intro: Encounter Church First Steps',
              'Five videos, three assessments, one Sunday gathering',
              'Hear our story, discover how God designed you, and take your first steps into the Encounter family.',
              1, 'open', NOW(), NOW())
      RETURNING id
    SQL
    execute "UPDATE steps SET course_id = #{intro_id.to_i}"
    change_column_null :steps, :course_id, false

    remove_index :steps, name: "index_steps_on_position"
    remove_index :steps, name: "index_steps_on_slug"
    add_index :steps, [:course_id, :position], unique: true
    add_index :steps, [:course_id, :slug], unique: true
  end

  def down
    remove_index :steps, [:course_id, :slug]
    remove_index :steps, [:course_id, :position]
    add_index :steps, :slug, unique: true
    add_index :steps, :position, unique: true
    remove_reference :steps, :course, foreign_key: true
    drop_table :courses
  end
end
