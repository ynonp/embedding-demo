class Chunk < ApplicationRecord
  belongs_to :post
  has_neighbors :embedding

  def calc_embed!(model: 'nomic-embed-text:v1.5')
    return unless chunk_text.present?
    embed = RubyLLM.embed(chunk_text, provider: :ollama, model:)
    self.embedding = embed.vectors

    save!
  end
end
