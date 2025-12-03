class CreateRatings < ActiveRecord::Migration[8.1]
  def change
    create_table :ratings do |t|
      t.references :movie, null: false, foreign_key: true
      t.string :source, null: false
      t.string :value, null: false
      t.decimal :normalized_value, precision: 5, scale: 2

      t.timestamps
    end
    add_index :ratings, [:movie_id, :source], unique: true
  end
end
