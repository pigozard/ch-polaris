# T7 : objets autorisés et interdits en jsonb (une vraie liste en base) au lieu de texte JSON.
# Les données existantes sont converties sur place, y compris celles encodées deux fois par les seeds
# ("\"[\\\"livres…\\\"]\"" : une chaîne JSON qui contient une liste JSON).
class ConvertUnitRegulationItemsToJsonb < ActiveRecord::Migration[7.1]
  COLUMNS = %i[allowed_items forbidden_items].freeze

  def up
    COLUMNS.each do |column|
      change_column :unit_regulations, column, :jsonb, using: <<~SQL.squish
        CASE
          WHEN #{column} IS NULL OR #{column} = '' THEN '[]'::jsonb
          WHEN jsonb_typeof(#{column}::jsonb) = 'string' THEN (#{column}::jsonb #>> '{}')::jsonb
          ELSE #{column}::jsonb
        END
      SQL
      change_column_default :unit_regulations, column, from: nil, to: []
      change_column_null :unit_regulations, column, false
    end
  end

  def down
    COLUMNS.each do |column|
      change_column_null :unit_regulations, column, true
      change_column_default :unit_regulations, column, from: [], to: nil
      change_column :unit_regulations, column, :text, using: "#{column}::text"
    end
  end
end
