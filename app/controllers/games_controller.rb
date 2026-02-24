require "json"
require "open-uri"

class GamesController < ApplicationController
  def new
    session[:score] ||= 0
    @letters = ("a".."z").to_a
    @game_letters = []
    10.times do
      @game_letters << @letters.sample
    end
  end

  def score
    end_time = Time.now
    @user_time = end_time - Time.parse(params[:start_time])
    user_word_verification = []
    url = "https://dictionary.lewagon.com/#{params[:word]}"
    user_word_serialized = URI.parse(url).read
    user_word_score = JSON.parse(user_word_serialized)
    params[:word].split("").each do |letter|
      if params[:game_letters].include?(letter)
        user_word_verification << letter
        params[:game_letters] = params[:game_letters].join.sub(letter, "").split("")
      end
    end

    if params[:word] == user_word_verification.join
      if user_word_score["found"] == true
        player_word_score = params[:word].length * params[:word].length * 2
        @player_score = player_word_score / (@user_time)
        session[:score] += @player_score.to_i
        @message = "Bravo! ton score est de #{@player_score.to_i + 1} pts dans cette manche"
      else
        @message = "Perdu! ton mot n'est pas anglais"
      end
    else
      @message = "Le mot que tu as écrit utilise des lettres qui ne sont pas données"
    end
  end
end
