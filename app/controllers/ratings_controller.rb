class RatingsController < ApplicationController
  before_action :set_rating, only: %i[ show edit update destroy ]

  # GET /ratings or /ratings.json
  def index
    @ratings = Rating.all
  end

  # GET /ratings/1 or /ratings/1.json
  def show
  end

  # GET /ratings/new
  def new
    @rating = Rating.new
  end

  # GET /ratings/1/edit
  def edit
  end

  # POST /ratings or /ratings.json
  def create
    @rating = Rating.new(rating_params)
    # Default to a per-movie user rating unless an explicit source is provided
    @rating.source ||= 'user'

    respond_to do |format|
      if @rating.save
        # If coming from a movie page, redirect back to the movie
        if @rating.movie_id.present?
          format.html { redirect_to movie_path(@rating.movie_id), notice: "Your rating was saved." }
        else
          format.html { redirect_to @rating, notice: "Rating was successfully created." }
        end
        format.json { render :show, status: :created, location: @rating }
      else
        # When failing from a movie context, go back to the movie page
        if @rating.movie
          format.html { redirect_to movie_path(@rating.movie), alert: @rating.errors.full_messages.to_sentence }
        else
          format.html { render :new, status: :unprocessable_entity }
        end
        format.json { render json: @rating.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /ratings/1 or /ratings/1.json
  def update
    respond_to do |format|
      if @rating.update(rating_params)
        if @rating.movie_id.present?
          format.html { redirect_to movie_path(@rating.movie_id), notice: "Your rating was updated.", status: :see_other }
        else
          format.html { redirect_to @rating, notice: "Rating was successfully updated.", status: :see_other }
        end
        format.json { render :show, status: :ok, location: @rating }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @rating.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /ratings/1 or /ratings/1.json
  def destroy
    @rating.destroy!

    respond_to do |format|
      format.html { redirect_to ratings_path, notice: "Rating was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_rating
      @rating = Rating.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def rating_params
      params.require(:rating).permit(:movie_id, :source, :value, :normalized_value)
    end
end
