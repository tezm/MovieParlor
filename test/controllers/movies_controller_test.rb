require "test_helper"

class MoviesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @movie = movies(:one)
  end

  test "should get index" do
    get movies_url
    assert_response :success
  end

  test "should get new" do
    get new_movie_url
    assert_response :success
  end

  test "should create movie" do
    assert_difference("Movie.count") do
      post movies_url, params: { movie: { actors: @movie.actors, awards: @movie.awards, box_office: @movie.box_office, country: @movie.country, director: @movie.director, dvd: @movie.dvd, genre: @movie.genre, imdb_id: @movie.imdb_id, imdb_rating: @movie.imdb_rating, imdb_votes: @movie.imdb_votes, language: @movie.language, metascore: @movie.metascore, omdb_type: @movie.omdb_type, plot: @movie.plot, poster: @movie.poster, production: @movie.production, rated: @movie.rated, released: @movie.released, runtime: @movie.runtime, title: @movie.title, website: @movie.website, writer: @movie.writer, year: @movie.year } }
    end

    assert_redirected_to movie_url(Movie.last)
  end

  test "should show movie" do
    get movie_url(@movie)
    assert_response :success
  end

  test "should get edit" do
    get edit_movie_url(@movie)
    assert_response :success
  end

  test "should update movie" do
    patch movie_url(@movie), params: { movie: { actors: @movie.actors, awards: @movie.awards, box_office: @movie.box_office, country: @movie.country, director: @movie.director, dvd: @movie.dvd, genre: @movie.genre, imdb_id: @movie.imdb_id, imdb_rating: @movie.imdb_rating, imdb_votes: @movie.imdb_votes, language: @movie.language, metascore: @movie.metascore, omdb_type: @movie.omdb_type, plot: @movie.plot, poster: @movie.poster, production: @movie.production, rated: @movie.rated, released: @movie.released, runtime: @movie.runtime, title: @movie.title, website: @movie.website, writer: @movie.writer, year: @movie.year } }
    assert_redirected_to movie_url(@movie)
  end

  test "should destroy movie" do
    assert_difference("Movie.count", -1) do
      delete movie_url(@movie)
    end

    assert_redirected_to movies_url
  end
end
