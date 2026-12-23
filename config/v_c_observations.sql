BEGIN;
DROP VIEW IF EXISTS qgis_plugin.v_c_observations;
CREATE VIEW qgis_plugin.v_c_observations
AS SELECT
  sd.id_synthese,
  sd.unique_id_sinp AS sd_uuid,
  s.name_source AS source,
  s.desc_source,
  ds.dataset_name AS jdd,
  ds.unique_dataset_id AS jdd_uuid,
  sd.entity_source_pk_value AS source_id_data,
  sd.cd_nom,
  t.cd_ref,
  atr.valeur_attribut AS groupe_taxo,
  CAST(t.group1_inpn AS varchar(255)) AS group1_inpn,
  CAST(t.group2_inpn AS varchar(255)) AS group2_inpn,
  CAST(t.id_rang AS varchar(10)) AS id_rang,
  nom_valid.label_default AS statut_validation,
  sd.observers AS observateur,
  sd.count_max AS nombre_total,
  sd.date_min AS date,
  CAST(sd.date_min AS date) AS date_jour,
  CAST(sd.date_min AS time) AS heure,
  sd.altitude_max AS altitude,
  sd.the_geom_local AS geom,
  sd.comment_description AS comment,
  sd.meta_update_date AS derniere_maj,
  sd.reference_biblio,
  split_part(t.nom_vern, ', ', 1) AS nom_fr,
  t.nom_valide AS nom_sci,
  CAST(EXTRACT(YEAR FROM sd.date_min) AS int) AS date_an,
  public.st_geometrytype(sd.the_geom_4326) AS type_geom,
  sd.id_nomenclature_valid_status = ANY (ARRAY[ref_nomenclatures.get_id_nomenclature(
    CAST('STATUT_VALID' AS varchar),
    CAST('2' AS varchar)
  ),
  ref_nomenclatures.get_id_nomenclature(CAST('STATUT_VALID' AS varchar), CAST('1' AS varchar))])
  AS is_valid,
  sd.id_nomenclature_observation_status =
  ref_nomenclatures.get_id_nomenclature(CAST('STATUT_OBS' AS varchar), CAST('Pr' AS varchar))
  AS is_present,
  public.st_asewkt(sd.the_geom_local) AS geom_ekt
FROM
  gn_synthese.synthese AS sd INNER JOIN gn_synthese.t_sources AS s ON sd.id_source = s.id_source
  LEFT OUTER JOIN
    taxonomie.taxref AS t
  USING (cd_nom)
  LEFT OUTER JOIN
    taxonomie.cor_taxon_attribut AS atr
  ON t.cd_ref = atr.cd_ref
  LEFT OUTER JOIN
    gn_meta.t_datasets AS ds
  USING (id_dataset)
  LEFT OUTER JOIN
    ref_nomenclatures.t_nomenclatures AS nom_valid
  ON sd.id_nomenclature_valid_status = nom_valid.id_nomenclature AND
    nom_valid.id_type = ref_nomenclatures.get_id_nomenclature_type(CAST('STATUT_VALID' AS varchar));
COMMIT;
