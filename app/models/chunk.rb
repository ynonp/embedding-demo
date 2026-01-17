class Chunk < ApplicationRecord
  belongs_to :post

  def calc_embed!
    return unless chunk_text.present?
    embed = RubyLLM.embed(chunk_text, provider: :ollama, model: 'nomic-embed-text:v1.5')
    self.embedding = embed.vectors

    save!
  end
end
