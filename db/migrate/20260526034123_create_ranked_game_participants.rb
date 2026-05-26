class CreateRankedGameParticipants < ActiveRecord::Migration[8.1]
  def change
    create_table :ranked_game_participants do |t|
      t.references :ranked_game, null: false, foreign_key: true
      t.string :puuid
      t.integer :team_id
      t.integer :champion_id
      t.integer :spell1_id
      t.integer :spell2_id
      t.string :riot_id
      t.string :nickname

      t.timestamps
    end
  end
end
