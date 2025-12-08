class MoviesController < ApplicationController
  before_action :set_movie, only: %i[ show edit update destroy ]

  # GET /movies or /movies.json
  def index
    # Sorting
    sort = permitted_sort(params[:sort])
    direction = permitted_direction(params[:direction])

    @sort = sort
    @direction = direction

    # Filtering
    @filters = filter_params
    scope = Movie.all

    if @filters[:q].present?
      term = "%#{@filters[:q].to_s.downcase.strip}%"
      scope = scope.where("LOWER(title) LIKE ?", term)
    end

    if @filters[:year].present?
      scope = scope.where(year: @filters[:year].to_s.strip)
    end

    if @filters[:rated].present?
      scope = scope.where(rated: @filters[:rated].to_s.strip)
    end

    if @filters[:genre].present?
      gterm = "%#{@filters[:genre].to_s.downcase.strip}%"
      scope = scope.where("LOWER(genre) LIKE ?", gterm)
    end

    if @filters[:imdb_rating_min].present?
      min = @filters[:imdb_rating_min].to_f
      scope = scope.where("imdb_rating >= ?", min)
    end

    if @filters[:imdb_rating_max].present?
      max = @filters[:imdb_rating_max].to_f
      scope = scope.where("imdb_rating <= ?", max)
    end

    if @filters[:released_from].present?
      begin
        from_date = Date.parse(@filters[:released_from])
        scope = scope.where("released >= ?", from_date)
      rescue ArgumentError
        # ignore bad date
      end
    end

    if @filters[:released_to].present?
      begin
        to_date = Date.parse(@filters[:released_to])
        scope = scope.where("released <= ?", to_date)
      rescue ArgumentError
        # ignore bad date
      end
    end

    @movies = scope.order(sort => direction)
  end

  # GET /movies/1 or /movies/1.json
  def show
    @user_rating = @movie.ratings.find_or_initialize_by(source: 'user')
  end

  # GET /movies/new
  def new
    @movie = Movie.new
  end

  # GET /movies/1/edit
  def edit
  end

  # POST /movies or /movies.json
  def create
    @movie = Movie.new(movie_params)

    respond_to do |format|
      if @movie.save
        format.html { redirect_to @movie, notice: "Movie was successfully created." }
        format.json { render :show, status: :created, location: @movie }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /movies/1 or /movies/1.json
  def update
    respond_to do |format|
      if @movie.update(movie_params)
        format.html { redirect_to @movie, notice: "Movie was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @movie }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /movies/1 or /movies/1.json
  def destroy
    @movie.destroy!

    respond_to do |format|
      format.html { redirect_to movies_path, notice: "Movie was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_movie
      @movie = Movie.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def movie_params
      params.require(:movie).permit(:title, :year, :rated, :released, :runtime, :genre, :director, :writer, :actors, :plot, :language, :country, :awards, :poster, :metascore, :imdb_rating, :imdb_votes, :imdb_id, :omdb_type, :dvd, :box_office, :production, :website)
    end

    # Whitelist sort column to avoid SQL injection and invalid fields
    def permitted_sort(candidate)
      allowed = %w[title year released imdb_rating imdb_votes created_at]
      allowed.include?(candidate) ? candidate : 'title'
    end

    # Whitelist direction
    def permitted_direction(candidate)
      %w[asc desc].include?(candidate) ? candidate : 'asc'
    end

    # Filtering params whitelist
    def filter_params
      params.permit(:q, :year, :rated, :genre, :imdb_rating_min, :imdb_rating_max, :released_from, :released_to)
    end
end
