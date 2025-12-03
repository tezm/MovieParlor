# frozen_string_literal: true
class OmdbImport
  def self.call(imdb_id: nil, data: nil, client: OmdbClient.new)
    data ||= client.find_by_id(imdb_id, plot: :full)
    raise ArgumentError, "Missing OMDb data" unless data
    raise OmdbClient::Error, (data["Error"] || "OMDb returned Response: False") if data["Response"] == "False"

    movie = Movie.find_or_initialize_by(imdb_id: data["imdbID"])   # unique key

    movie.assign_attributes(
      title:      na_to_nil(data["Title"]),
      year:       na_to_nil(data["Year"]),
      rated:      na_to_nil(data["Rated"]),
      released:   parse_date(data["Released"]),
      runtime:    na_to_nil(data["Runtime"]),
      genre:      na_to_nil(data["Genre"]),
      director:   na_to_nil(data["Director"]),
      writer:     na_to_nil(data["Writer"]),
      actors:     na_to_nil(data["Actors"]),
      plot:       na_to_nil(data["Plot"]),
      language:   na_to_nil(data["Language"]),
      country:    na_to_nil(data["Country"]),
      awards:     na_to_nil(data["Awards"]),
      poster:     na_to_nil(data["Poster"]),
      metascore:  to_int(data["Metascore"]),
      imdb_rating: to_decimal(data["imdbRating"]),
      imdb_votes: to_int(data["imdbVotes"]),
      omdb_type:  na_to_nil(data["Type"]),
      dvd:        parse_date(data["DVD"]),
      box_office: na_to_nil(data["BoxOffice"]),
      production: na_to_nil(data["Production"]),
      website:    na_to_nil(data["Website"])
    )

    movie.save!

    Array(data["Ratings"]).each do |r|
      source = r["Source"]
      value  = r["Value"]
      next if source.blank? || value.blank?

      rating = movie.ratings.find_or_initialize_by(source: source)
      rating.value = value
      rating.normalized_value = normalize_rating(source, value)
      rating.save!
    end

    movie
  end

  # --- helpers ---
  def self.na_to_nil(v)
    v.is_a?(String) && v.strip.casecmp("N/A").zero? ? nil : (v.presence)
  end

  def self.parse_date(v)
    s = na_to_nil(v)
    return nil if s.blank?
    Date.parse(s) rescue nil
  end

  def self.to_int(v)
    s = na_to_nil(v)
    return nil if s.blank?
    s.to_s.delete(',').to_i rescue nil
  end

  def self.to_decimal(v)
    s = na_to_nil(v)
    return nil if s.blank?
    BigDecimal(s.to_s) rescue nil
  end

  # Normalizes several common OMDb rating formats to a numeric scale:
  # - "6.9/10" => 6.9
  # - "83%"    => 83.0
  # - "61/100" => 61.0
  def self.normalize_rating(source, value)
    s = value.to_s.strip
    case s
    when /\A(\d+(?:\.\d+)?)\s*\/\s*10\z/ then BigDecimal($1)                  # e.g., IMDb 6.9/10
    when /\A(\d+(?:\.\d+)?)\s*%\z/       then BigDecimal($1)                  # e.g., Rotten Tomatoes 83%
    when /\A(\d+(?:\.\d+)?)\s*\/\s*100\z/ then BigDecimal($1)                # e.g., Metacritic 61/100
    else
      nil
    end
  end
end