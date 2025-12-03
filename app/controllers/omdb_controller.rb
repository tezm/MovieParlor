# frozen_string_literal: true

class OmdbController < ApplicationController
  rescue_from OmdbClient::Error, with: :render_omdb_error
  rescue_from ActionController::ParameterMissing, with: :render_bad_request

  # GET /omdb/search?q=Batman[&page=1][&type=movie|series|episode][&year=2010]
  def search
    query = params[:q].to_s.strip

    if query.blank?
      @query = ""
      @results = []
      @total_results = 0
      return render :search
    end

    page = (params[:page].presence || 1).to_i
    year = params[:year].presence&.to_i
    type = params[:type].presence&.to_s

    data = omdb_client.search(query, page: page, type: type, year: year)

    @query = query
    @results = Array(data["Search"]) # OMDb returns { "Search": [ ... ], "totalResults": "N" }
    @total_results = (data["totalResults"] || @results.size).to_i
    render :search
  end

  # GET /omdb/id/:id[?plot=short|full]
  def by_id
    imdb_id = params.require(:id)
    plot = (params[:plot].presence || :short).to_s.downcase.to_sym

    data = omdb_client.find_by_id(imdb_id, plot: plot)
    @movie = data
    render :by_id
  end

  # GET /omdb/title?title=Inception[&year=2010][&type=movie|series|episode][&plot=short|full]
  def by_title
    title = params.require(:title)
    year = params[:year].presence&.to_i
    type = params[:type].presence&.to_s
    plot = (params[:plot].presence || :short).to_s.downcase.to_sym

    data = omdb_client.find_by_title(title, year: year, type: type, plot: plot)
    render json: data
  end

  # POST /omdb/id/:id/save
  def save_by_id
    imdb_id = params.require(:id)
    movie = OmdbImport.call(imdb_id: imdb_id)

    respond_to do |format|
      format.html { redirect_to movie_path(movie), notice: "Saved #{movie.title}" }
      format.json { render json: movie.as_json(include: :ratings), status: :created }
    end
  end

  private

  def omdb_client
    @omdb_client ||= OmdbClient.new
  end

  def render_bad_request(error)
    respond_to do |format|
      format.html do
        # For HTML (e.g., search page), show the form with an error message
        @query = params[:q].to_s
        @results = []
        @total_results = 0
        flash.now[:alert] = error.message
        render :search, status: :bad_request
      end
      format.json { render json: { error: error.message }, status: :bad_request }
    end
  end

  def render_omdb_error(error)
    respond_to do |format|
      format.html do
        # For HTML (search-only interface), render the search page with the error
        @query = params[:q].to_s
        @results = []
        @total_results = 0
        flash.now[:alert] = error.message
        render :search, status: :bad_gateway
      end
      format.json { render json: { error: error.message }, status: :bad_gateway }
    end
  end
end
