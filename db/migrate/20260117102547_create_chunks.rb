class CreateChunks < ActiveRecord::Migration[8.1]
  def change
    create_table :chunks do |t|
      t.references :post, null: false, foreign_key: true
      t.integer :chunk_number
      t.text :chunk_text
      t.vector :embedding, limit: 768

      t.timestamps
    end
  end
end
