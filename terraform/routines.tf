# Procédure stockée : calcule le top des stations le plus souvent vides
resource "google_bigquery_routine" "top_stations_vides" {
  dataset_id   = google_bigquery_dataset.couches["gold"].dataset_id
  routine_id   = "calculer_top_stations_vides"
  routine_type = "PROCEDURE"
  language     = "SQL"

  # Paramètre : combien de stations garder dans le top
  arguments {
    name      = "nb_stations"
    data_type = jsonencode({ typeKind = "INT64" })
  }

  definition_body = <<-SQL
    BEGIN
      CREATE OR REPLACE TABLE `${var.project_id}.gold.top_stations_vides` AS
      WITH comptage AS (
        SELECT station_id, COUNTIF(est_vide) AS nb_fois_vide
        FROM `${var.project_id}.gold.fct_disponibilites`
        GROUP BY station_id
      )
      SELECT
        c.station_id,
        s.nom_station,
        s.zone,
        c.nb_fois_vide,
        ROW_NUMBER() OVER (ORDER BY c.nb_fois_vide DESC, c.station_id) AS rang
      FROM comptage c
      JOIN `${var.project_id}.gold.dim_station` s USING (station_id)
      QUALIFY rang <= nb_stations;
    END
  SQL
}