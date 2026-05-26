class RankedGame < ApplicationRecord
  has_many :ranked_game_participants, dependent: :destroy
end
