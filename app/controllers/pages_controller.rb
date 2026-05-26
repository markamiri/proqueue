class PagesController < ApplicationController
  def home
    @ranked_games = RankedGame.includes(:ranked_game_participants).order(created_at: :desc)
  end
end
