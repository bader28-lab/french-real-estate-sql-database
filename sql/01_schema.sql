/* DATAImmo database: schema
   REGION 1..n DEPARTEMENT 1..n COMMUNE 1..n BIEN 1..n VENTE
   Geographic codes are text: "01", "2A" and "972" are not numbers.
   The commune key is the department code followed by the commune code on 3 digits
   ("01001", "2A004", "972209"), as in the reference file. */

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS VENTE;
DROP TABLE IF EXISTS BIEN;
DROP TABLE IF EXISTS COMMUNE;
DROP TABLE IF EXISTS DEPARTEMENT;
DROP TABLE IF EXISTS REGION;
DROP TABLE IF EXISTS LIGNE_REJETEE;

CREATE TABLE REGION (
    reg_code TEXT PRIMARY KEY CHECK (length(reg_code) = 2),
    reg_nom  TEXT NOT NULL
);

CREATE TABLE DEPARTEMENT (
    dep_code TEXT PRIMARY KEY CHECK (length(dep_code) BETWEEN 2 AND 3),
    dep_nom  TEXT NOT NULL,
    reg_code TEXT NOT NULL REFERENCES REGION (reg_code)
);

CREATE TABLE COMMUNE (
    id_codedep_codecommune TEXT PRIMARY KEY CHECK (length(id_codedep_codecommune) BETWEEN 5 AND 6),
    dep_code               TEXT NOT NULL REFERENCES DEPARTEMENT (dep_code),
    code_postal            TEXT CHECK (length(code_postal) = 5),
    nom_commune            TEXT NOT NULL,
    pmun                   INTEGER CHECK (pmun >= 0),
    ptot                   INTEGER CHECK (ptot >= pmun)
);

CREATE TABLE BIEN (
    id_bien                INTEGER PRIMARY KEY,
    no_voie                INTEGER,
    btq                    TEXT,
    type_voie              TEXT,
    voie                   TEXT,
    type_local             TEXT NOT NULL CHECK (type_local IN ('Appartement', 'Maison')),
    surface_reelle_bati    INTEGER NOT NULL CHECK (surface_reelle_bati > 0),
    nb_pieces_principales  INTEGER CHECK (nb_pieces_principales >= 0),
    surface_terrain        INTEGER CHECK (surface_terrain >= 0),
    id_codedep_codecommune TEXT NOT NULL REFERENCES COMMUNE (id_codedep_codecommune)
);

/* One sale per property in the first half of 2020, but the model allows resales */
CREATE TABLE VENTE (
    id_vente        INTEGER PRIMARY KEY,
    id_bien         INTEGER NOT NULL REFERENCES BIEN (id_bien),
    date_mutation   TEXT NOT NULL CHECK (date_mutation = date(date_mutation)),
    nature_mutation TEXT NOT NULL,
    valeur_fonciere REAL CHECK (valeur_fonciere > 0)
);

/* Rows refused by a constraint are kept here with the reason, instead of being lost */
CREATE TABLE LIGNE_REJETEE (
    table_cible TEXT NOT NULL,
    cle         TEXT NOT NULL,
    motif       TEXT NOT NULL
);

CREATE INDEX idx_departement_region ON DEPARTEMENT (reg_code);
CREATE INDEX idx_commune_departement ON COMMUNE (dep_code);
CREATE INDEX idx_bien_commune ON BIEN (id_codedep_codecommune);
CREATE INDEX idx_vente_bien ON VENTE (id_bien);
CREATE INDEX idx_vente_date ON VENTE (date_mutation);
