class CheckLiveGamesJob < ApplicationJob
  queue_as :default

  REQUESTS_PER_SECOND = 20
  PAUSE_AFTER         = 100
  PAUSE_DURATION      = 120 # seconds (2 minutes)

  def perform(api_key:)
    all_players = load_players

    Rails.logger.info "[CheckLiveGames] #{all_players.size} total players loaded"

    request_count = 0
    fetch_batch(all_players, api_key, request_count) { |count| request_count = count }

    Rails.logger.info "[CheckLiveGames] Done — #{request_count} requests total"
  end

  private

  def fetch_batch(players, api_key, request_count)
    players.each do |player|
      puuid = player["puuid"]
      next if puuid.blank?

      result = fetch_live_game(puuid, api_key)
      handle_result(player, result)

      request_count += 1

      if (request_count % PAUSE_AFTER).zero?
        Rails.logger.info "[CheckLiveGames] #{request_count} requests made — pausing #{PAUSE_DURATION}s"
        sleep PAUSE_DURATION
      else
        sleep(1.0 / REQUESTS_PER_SECOND)
      end
    end

    yield request_count
  end

  def load_players
    path = Rails.root.join("..", "pro-player-scrape", "pro-players-user-name.json")
    JSON.parse(File.read(path))
  end

  def load_pro_lookup
    path = Rails.root.join("..", "pro-player-scrape", "pro-players-user-name.json")
    players = JSON.parse(File.read(path))
    # Build a hash keyed by puuid => { nickname: "HLE Zeka" }
    players.each_with_object({}) do |p, hash|
      next if p["puuid"].blank?
      label = p["team"].present? ? "#{p["team"]} #{p["displayName"]}" : p["displayName"]
      hash[p["puuid"]] = label
    end
  end

  def save_ranked_game(game, pro_nickname)
    return if RankedGame.exists?(game_id: game["gameId"])
    return unless game["mapId"] == 11 && game["gameMode"] == "CLASSIC" && game["gameType"] == "MATCHED"

    pro_lookup = load_pro_lookup

    ranked_game = RankedGame.create!(
      game_id:         game["gameId"],
      game_start_time: game["gameStartTime"],
      game_length:     game["gameLength"]
    )

    game["participants"].each do |p|
      ranked_game.ranked_game_participants.create!(
        puuid:       p["puuid"],
        team_id:     p["teamId"],
        champion_id: p["championId"],
        spell1_id:   p["spell1Id"],
        spell2_id:   p["spell2Id"],
        riot_id:     p["riotId"],
        nickname:    pro_lookup[p["puuid"]]
      )
    end

    Rails.logger.info <<~LOG
      [CheckLiveGames] #{pro_nickname} is LIVE — saved RankedGame ##{ranked_game.id}
        gameId:        #{game["gameId"]}
        gameStartTime: #{game["gameStartTime"]}
        gameLength:    #{game["gameLength"]}s
        participants:  #{game["participants"].size}
    LOG
  rescue => e
    Rails.logger.error "[CheckLiveGames] Failed to save game #{game["gameId"]}: #{e.message}"
  end

  def fetch_live_game(puuid, api_key)
    url = "https://kr.api.riotgames.com/lol/spectator/v5/active-games/by-summoner/#{puuid}"
    HTTParty.get(url, query: { api_key: api_key }, timeout: 10)
  rescue StandardError => e
    Rails.logger.error "[CheckLiveGames] Request error for #{puuid}: #{e.message}"
    nil
  end

  def handle_result(player, response)
    name = player["displayName"] || player["gameName"]

    if response.nil? || response.body.nil? || response.body.empty?
      Rails.logger.warn  "[CheckLiveGames] #{name} — request failed"
    elsif response.code == 200
      game = response.parsed_response
      save_ranked_game(game, name)
    else
      Rails.logger.debug "[CheckLiveGames] #{name} — not in game"
    end
  end
end
