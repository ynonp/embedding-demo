class CreateEmbeds < ActiveRecord::Migration[8.1]
  def change
    create_table :embeds do |t|
      t.string :slug
      t.integer :chunk_number
      t.vector :embedding, limit: 768

      t.timestamps
    end
    add_index :embeds, :embedding, using: :ivfflat
  end
end
