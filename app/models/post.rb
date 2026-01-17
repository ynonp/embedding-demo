class Post < ApplicationRecord
  has_many :chunks, dependent: :destroy
  has_neighbors :embedding

  def calc_embed!(model: 'nomic-embed-text:v1.5')
    chunks.where("embedding is null and chunk_text is not null").each do |chunk|
      chunk.calc_embed!(model:)
    end
    self.embedding = chunks.average(:embedding)
    save!
  end

  def clear_embed!
    chunks.update!(embedding: nil)
    self.embedding = nil
    save!
  end

  def create_chunks
    self.chunks.destroy_all

    token_counter = ->(text) { text.length }
    text_chunks = Semchunk.chunk(text, chunk_size: 1024, token_counter: token_counter)
    text_chunks.each_with_index do |chunk_text, chunk_number|
      Chunk.create!(chunk_text:, chunk_number:, post: self)
    end
  end
end
