/*****************************************************
 * 	   vue matérialisée permettant la consultation   *
 *     des listes de taxons par QGIS                 *
 *****************************************************/
CREATE MATERIALIZED VIEW qgis_plugin.vm_taxonomy
AS
(
  WITH
  taxa
  AS (
    SELECT DISTINCT
      atr.valeur_attribut AS groupe_taxo,
      t.regne,
      t.phylum,
      t.classe,
      t.ordre,
      t.famille,
      t.group1_inpn,
      t.group2_inpn,
      t.cd_nom,
      t.cd_ref,
      t.lb_nom AS nom_sci,
      CAST(split_part(CAST(t.nom_vern AS text), CAST(',' AS text), 1) AS varchar) AS nom_vern
    FROM
      gn_synthese.synthese AS s INNER JOIN taxonomie.taxref AS t ON s.cd_nom = t.cd_nom
      LEFT OUTER JOIN
        taxonomie.cor_taxon_attribut AS atr
      ON t.cd_ref = atr.cd_ref
  )
  SELECT
    CAST('groupe_taxo' AS text) AS rang,
    array_agg(DISTINCT taxa.groupe_taxo ORDER BY taxa.groupe_taxo) AS liste,
    CAST(NULL AS json[]) AS liste_object
  FROM
    taxa
  UNION ALL
  SELECT
    CAST('regne' AS text) AS rang,
    array_agg(DISTINCT taxa.regne ORDER BY taxa.regne) AS liste,
    CAST(NULL AS json[]) AS liste_object
  FROM
    taxa
  UNION ALL
  SELECT
    CAST('phylum' AS text) AS rang,
    array_agg(DISTINCT taxa.phylum ORDER BY taxa.phylum) AS liste,
    CAST(NULL AS json[]) AS liste_object
  FROM
    taxa
  UNION ALL
  SELECT
    CAST('classe' AS text) AS rang,
    array_agg(DISTINCT taxa.classe ORDER BY taxa.classe) AS liste,
    CAST(NULL AS json[]) AS liste_object
  FROM
    taxa
  UNION ALL
  SELECT
    CAST('ordre' AS text) AS rang,
    array_agg(DISTINCT taxa.ordre ORDER BY taxa.ordre) AS liste,
    CAST(NULL AS json[]) AS liste_object
  FROM
    taxa
  UNION ALL
  SELECT
    CAST('famille' AS text) AS rang,
    array_agg(DISTINCT taxa.famille ORDER BY taxa.famille) AS liste,
    CAST(NULL AS json[]) AS liste_object
  FROM
    taxa
  UNION ALL
  SELECT
    CAST('group1_inpn' AS text) AS rang,
    array_agg(DISTINCT taxa.group1_inpn ORDER BY taxa.group1_inpn) AS liste,
    CAST(NULL AS json[]) AS liste_object
  FROM
    taxa
  UNION ALL
  SELECT
    CAST('group2_inpn' AS text) AS rang,
    array_agg(DISTINCT taxa.group2_inpn ORDER BY taxa.group2_inpn) AS liste,
    CAST(NULL AS json[]) AS liste_object
  FROM
    taxa
  UNION ALL
  SELECT
    CAST('species' AS text) AS rang,
    CAST(NULL AS text[]) AS liste,
    array_agg(
      json_build_object('cd_ref', taxa.cd_ref, 'nom_vern', taxa.nom_vern, 'nom_sci', taxa.nom_sci)
    )
    AS liste_object
  FROM
    taxa
WITH DATA);
