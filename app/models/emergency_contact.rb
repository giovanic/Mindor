class EmergencyContact < ApplicationRecord
  belongs_to :patient

  validates :name, presence: true
  validates :phone, presence: true

  RELATIONSHIPS = %w[Cônjuge Pai Mãe Filho Filha Irmão Irmã Avó Avô Outro].freeze
end
