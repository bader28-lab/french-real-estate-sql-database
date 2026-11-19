"""Turn the three source files into the five CSV tables of the relational model.

Usage:
    python scripts/prepare_tables.py

Inputs (data/raw/):
    valeurs_foncieres_s1_2020.xlsx   DVF extract, first half of 2020 (not published, see README)
    referentiel_geographique.xlsx    regions, departments and communes
    donnees_communes_insee.xlsx      municipal population (INSEE)

Outputs (data/): region.csv, departement.csv, commune.csv, bien.csv, vente.csv

The buyer name column of the DVF extract is never read.
"""

from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
OUT = ROOT / "data"

DVF_COLUMNS = [
    "Date mutation", "Nature mutation", "Valeur fonciere", "No voie", "B/T/Q", "Type de voie",
    "Voie", "Code postal", "Code departement", "Code commune", "Type local",
    "Surface reelle bati", "Nombre pieces principales", "Surface terrain",
]


def commune_key(dep_code, com_code):
    """Department code followed by the commune code on 3 digits, as in the reference file."""
    return dep_code.astype(str) + com_code.astype(str).str.zfill(3)


def main():
    dvf = pd.read_excel(RAW / "valeurs_foncieres_s1_2020.xlsx", usecols=DVF_COLUMNS, dtype={"Code departement": str})
    geo = pd.read_excel(RAW / "referentiel_geographique.xlsx", dtype={"com_code": str, "dep_code": str})
    insee = pd.read_excel(RAW / "donnees_communes_insee.xlsx", dtype={"CODDEP": str})

    dvf = dvf[dvf["Date mutation"].between("2020-01-01", "2020-06-30")].reset_index(drop=True)
    dvf["id_codedep_codecommune"] = commune_key(dvf["Code departement"], dvf["Code commune"])

    region = geo[["reg_code", "reg_nom"]].drop_duplicates()
    region["reg_code"] = region["reg_code"].astype(str).str.zfill(2)

    departement = geo[["dep_code", "dep_nom", "reg_code"]].drop_duplicates()
    departement["dep_code"] = departement["dep_code"].str.zfill(2)
    departement["reg_code"] = departement["reg_code"].astype(str).str.zfill(2)

    population = insee.assign(id_codedep_codecommune=commune_key(insee["CODDEP"], insee["CODCOM"]))
    population = population[["id_codedep_codecommune", "PMUN", "PTOT"]].rename(columns={"PMUN": "pmun", "PTOT": "ptot"})

    # The reference file has no usable postal code: take the first one seen in DVF for each commune
    postal = (
        dvf[["id_codedep_codecommune", "Code postal"]]
        .drop_duplicates(subset="id_codedep_codecommune")
        .assign(code_postal=lambda d: d["Code postal"].astype(int).astype(str).str.zfill(5))
        .drop(columns="Code postal")
    )

    commune = (
        geo[["com_code", "dep_code", "com_nom"]]
        .rename(columns={"com_code": "id_codedep_codecommune", "com_nom": "nom_commune"})
        .merge(population, on="id_codedep_codecommune", how="left")
        .merge(postal, on="id_codedep_codecommune", how="left")
    )
    commune["dep_code"] = commune["dep_code"].str.zfill(2)
    commune[["pmun", "ptot"]] = commune[["pmun", "ptot"]].astype("Int64")
    commune = commune[["id_codedep_codecommune", "dep_code", "code_postal", "nom_commune", "pmun", "ptot"]]

    bien = dvf.rename(columns={
        "No voie": "no_voie", "B/T/Q": "btq", "Type de voie": "type_voie", "Voie": "voie",
        "Type local": "type_local", "Surface reelle bati": "surface_reelle_bati",
        "Nombre pieces principales": "nb_pieces_principales", "Surface terrain": "surface_terrain",
    })
    bien.insert(0, "id_bien", bien.index + 1)
    int_columns = ["no_voie", "surface_reelle_bati", "nb_pieces_principales", "surface_terrain"]
    bien[int_columns] = bien[int_columns].astype("Int64")
    bien = bien[["id_bien", "no_voie", "btq", "type_voie", "voie", "type_local", "surface_reelle_bati",
                 "nb_pieces_principales", "surface_terrain", "id_codedep_codecommune"]]

    # One sale per property in this extract: the sale and the property share the row number
    vente = dvf.rename(columns={
        "Date mutation": "date_mutation", "Nature mutation": "nature_mutation", "Valeur fonciere": "valeur_fonciere",
    })[["date_mutation", "nature_mutation", "valeur_fonciere"]]
    vente["date_mutation"] = vente["date_mutation"].dt.strftime("%Y-%m-%d")
    vente.insert(0, "id_bien", bien["id_bien"])
    vente.insert(0, "id_vente", range(1, len(vente) + 1))

    tables = {"region": region, "departement": departement, "commune": commune, "bien": bien, "vente": vente}
    for name, table in tables.items():
        table.to_csv(OUT / f"{name}.csv", index=False)
        print(f"data/{name}.csv: {len(table):,} rows")


if __name__ == "__main__":
    main()
