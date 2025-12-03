json.extract! movie, :id, :title, :year, :rated, :released, :runtime, :genre, :director, :writer, :actors, :plot, :language, :country, :awards, :poster, :metascore, :imdb_rating, :imdb_votes, :imdb_id, :omdb_type, :dvd, :box_office, :production, :website, :created_at, :updated_at
json.url movie_url(movie, format: :json)
