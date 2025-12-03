# frozen_string_literal: true

require "json"
require "faraday"

# A lightweight wrapper around the OMDb API (https://www.omdbapi.com)
# Usage:
#   client = OmdbClient.new(api_key: ENV["OMDB_API_KEY"])  # or configure globally
#   client.search("Batman", page: 2)
#   client.find_by_id("tt0372784", plot: :full)
#   client.find_by_title("Inception", year: 2010, plot: :short)
#
# Notes:
# - Set ENV["OMDB_API_KEY"] or pass api_key: directly.
# - See API docs for supported params: https://www.omdbapi.com
class OmdbClient
  class Error < StandardError; end

  DEFAULT_BASE_URL = "https://www.omdbapi.com/".freeze

  # plot: :short or :full
  def initialize(api_key: ENV["OMDB_API_KEY"], base_url: DEFAULT_BASE_URL, open_timeout: 3, read_timeout: 5)
    @api_key = api_key
    raise Error, "OMDB API key is missing. Provide api_key: or set ENV['OMDB_API_KEY']." if @api_key.to_s.strip.empty?

    @connection = Faraday.new(url: base_url) do |f|
      # Faraday v2 default adapter is fine; we manually parse JSON below to avoid extra middleware gems
      f.request :url_encoded
      f.options.open_timeout = open_timeout
      f.options.timeout = read_timeout
      f.adapter Faraday.default_adapter
    end
  end

  # Search by title terms
  # params: title (String), page (1..100), type (:movie|:series|:episode), year (Integer)
  def search(title, page: 1, type: nil, year: nil)
    params = { s: title, page: page }
    params[:type] = type.to_s if type
    params[:y] = year if year
    get_json(params)
  end

  # Find one item by IMDB id
  # plot: :short or :full
  def find_by_id(imdb_id, plot: :short)
    get_json(i: imdb_id, plot: plot.to_s)
  end

  # Find one item by exact title
  # type is optional: :movie, :series, :episode
  # plot: :short or :full
  def find_by_title(title, year: nil, type: nil, plot: :short)
    params = { t: title, plot: plot.to_s }
    params[:y] = year if year
    params[:type] = type.to_s if type
    get_json(params)
  end

  private

  def get_json(query_params)
    response = @connection.get("", query_params.merge(apikey: @api_key))

    unless response.success?
      raise Error, "OMDb request failed with status #{response.status}: #{response.body}"
    end

    json = parse_json(response.body)

    # OMDb signals logical errors via { "Response":"False", "Error":"..." }
    if json.is_a?(Hash) && json["Response"] == "False"
      raise Error, json["Error"] || "OMDb responded with an error"
    end

    json
  rescue Faraday::TimeoutError => e
    raise Error, "OMDb request timed out: #{e.message}"
  rescue Faraday::ConnectionFailed => e
    raise Error, "OMDb connection failed: #{e.message}"
  end

  def parse_json(body)
    JSON.parse(body)
  rescue JSON::ParserError => e
    raise Error, "Failed to parse OMDb response as JSON: #{e.message}"
  end
end
