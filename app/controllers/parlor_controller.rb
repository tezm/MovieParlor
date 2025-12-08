class ParlorController < ApplicationController
  before_action :ensure_state

  MAX_ROUNDS = 10

  def show
    rounds = session[:parlor_rounds]
    champion_id = session[:parlor_champion_id]

    if rounds >= MAX_ROUNDS && champion_id.present?
      @winner = Movie.find_by(id: champion_id)
      return
    end

    # Select pair
    if champion_id.present?
      @left = Movie.find_by(id: champion_id)
      @right = pick_challenger(excluding_ids: [champion_id])
      # Fallbacks if pool is too small
      if @right.nil?
        @right = random_movie(excluding_ids: [champion_id])
      end
    else
      pair = pick_two_unrated
      if pair.size < 2
        pair = pick_two_random
      end
      @left, @right = pair
    end
  end

  def pick
    selected_id = params[:selected_id].to_i
    return redirect_to movie_parlor_path, alert: 'Invalid selection' if selected_id.zero?

    session[:parlor_champion_id] = selected_id
    session[:parlor_rounds] = session[:parlor_rounds].to_i + 1

    redirect_to movie_parlor_path
  end

  def reset
    session.delete(:parlor_champion_id)
    session.delete(:parlor_rounds)
    redirect_to movie_parlor_path
  end

  private

  def ensure_state
    session[:parlor_rounds] ||= 0
  end

  def unrated_scope
    rated_ids = Rating.where(source: 'user').select(:movie_id)
    Movie.where.not(id: rated_ids)
  end

  def pick_two_unrated
    unrated_scope.order(Arel.sql(random_function)).limit(2).to_a
  end

  def pick_two_random
    Movie.order(Arel.sql(random_function)).limit(2).to_a
  end

  def pick_challenger(excluding_ids: [])
    scope = unrated_scope
    scope = scope.where.not(id: excluding_ids) if excluding_ids.present?
    scope.order(Arel.sql(random_function)).first
  end

  def random_movie(excluding_ids: [])
    scope = Movie.all
    scope = scope.where.not(id: excluding_ids) if excluding_ids.present?
    scope.order(Arel.sql(random_function)).first
  end

  def random_function
    # Works for SQLite and PostgreSQL
    'RANDOM()'
  end
end
