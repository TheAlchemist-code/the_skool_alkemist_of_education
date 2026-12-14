
--Tabel. 3
CREATE
OR REPLACE TABLE tabell_3 AS (
    SELECT
        *
    FROM
        read_xlsx (
            'data/resultat_2025.xlsx',
            sheet = 'Tabell 3',
            range = 'A7:AB',
            stop_at_empty = True 
        )
);