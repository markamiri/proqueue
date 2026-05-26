class CreateRankedGames < ActiveRecord::Migration[8.1]
  def change
    create_table :ranked_games do |t|
      t.bigint :game_id
      t.bigint :game_start_time
      t.integer :game_length

      t.timestamps
    end
  end
end
