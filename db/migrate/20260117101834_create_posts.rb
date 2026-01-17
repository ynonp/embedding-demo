class CreatePosts < ActiveRecord::Migration[8.1]
  def change
    create_table :posts do |t|
      t.string :slug
      t.text :text
      t.vector :embedding, limit: 768

      t.timestamps
    end
  end
end
