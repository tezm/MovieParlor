# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_12_03_021512) do
  create_table "movies", force: :cascade do |t|
    t.string "actors"
    t.string "awards"
    t.string "box_office"
    t.string "country"
    t.datetime "created_at", null: false
    t.string "director"
    t.date "dvd"
    t.string "genre"
    t.string "imdb_id", null: false
    t.decimal "imdb_rating", precision: 4, scale: 1
    t.integer "imdb_votes"
    t.string "language"
    t.integer "metascore"
    t.string "omdb_type"
    t.text "plot"
    t.string "poster"
    t.string "production"
    t.string "rated"
    t.date "released"
    t.string "runtime"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.string "website"
    t.string "writer"
    t.string "year"
    t.index ["imdb_id"], name: "index_movies_on_imdb_id", unique: true
  end

  create_table "ratings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "movie_id", null: false
    t.decimal "normalized_value", precision: 5, scale: 2
    t.string "source", null: false
    t.datetime "updated_at", null: false
    t.string "value", null: false
    t.index ["movie_id", "source"], name: "index_ratings_on_movie_id_and_source", unique: true
    t.index ["movie_id"], name: "index_ratings_on_movie_id"
  end

  add_foreign_key "ratings", "movies"
end
