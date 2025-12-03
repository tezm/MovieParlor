class CreateMovies < ActiveRecord::Migration[8.1]
  def change
    create_table :movies do |t|
      t.string :title, null: false
      t.string :year
      t.string :rated
      t.date :released
      t.string :runtime
      t.string :genre
      t.string :director
      t.string :writer
      t.string :actors
      t.text :plot
      t.string :language
      t.string :country
      t.string :awards
      t.string :poster
      t.integer :metascore
      t.decimal :imdb_rating, precision: 4, scale: 1
      t.integer :imdb_votes
      t.string :imdb_id, null: false
      t.string :omdb_type
      t.date :dvd
      t.string :box_office
      t.string :production
      t.string :website

      t.timestamps
    end
    add_index :movies, :imdb_id, unique: true
  end
end
