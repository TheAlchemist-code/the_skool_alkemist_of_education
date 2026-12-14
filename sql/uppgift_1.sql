-- Checking if i have got all the rows
SELECT
    COUNT(*)
FROM
    tabell_3
    
--1a, Searching for the amount of application for each field of study  
SELECT
    "Utbildningsområde",
    COUNT(*) AS antal_ansökningar
FROM
    tabell_3
GROUP BY
    "Utbildningsområde"
ORDER BY
    antal_ansökningar DESC;

--1b Searching for Number of APPROVED applications by field of education
--Start checking with what the kolumn of Beslut contains 
SELECT DISTINCT
    "Beslut"
FROM
    tabell_3;

--Number of APPROVED applications by field of educatio
SELECT
    "Utbildningsområde",
    COUNT(*) AS beviljad
FROM
    tabell_3
WHERE
    Beslut = 'Beviljad'
GROUP BY
    "Utbildningsområde"
ORDER BY
    beviljad DESC

--1C, Number of REJECTED applications by field of education
SELECT
    "Utbildningsområde",
    COUNT(*) AS avslag
FROM
    tabell_3
WHERE
    Beslut = 'Avslag'
GROUP BY
    "Utbildningsområde"
ORDER BY
    avslag DESC

--1d, Number of APPROVED applications by program name within Data/IT
SELECT
    Utbildningsnamn,
    COUNT(*) AS antal_beviljad
FROM
    tabell_3
WHERE
    "Utbildningsområde" = 'Data/IT'
    AND Beslut = 'Beviljad'
GROUP BY
    Utbildningsnamn
ORDER BY
    antal_beviljad DESC,
    Utbildningsnamn;

--1e, Number of REJECTED applications by program name within Data/IT
SELECT
    Utbildningsnamn,
    COUNT(*) AS antal_avslag
FROM
    tabell_3
WHERE
    "Utbildningsområde" = 'Data/IT'
    AND Beslut = 'Avslag'
GROUP BY
    Utbildningsnamn
ORDER BY
    antal_avslag DESC,
    Utbildningsnamn;

--1f Number of APPROVED applications by education provider, administrative unit & program name, within Data/IT
SELECT
    "Utbildningsanordnare administrativ enhet",
    Utbildningsnamn,
    COUNT(*) AS antal_beviljad
FROM
    tabell_3
WHERE
    "Utbildningsområde" = 'Data/IT'
    AND Beslut = 'Beviljad'
GROUP BY
    "Utbildningsanordnare administrativ enhet",
    Utbildningsnamn
ORDER BY
    antal_beviljad DESC,
    "Utbildningsanordnare administrativ enhet",
    Utbildningsnamn;

-- Top 5 counties by number of approved applications
SELECT
    "Län",
    COUNT(*) AS antal_beviljad
FROM
    tabell_3
WHERE
    Beslut = 'Beviljad'
    AND "Län" <> 'Flera kommuner'
GROUP BY
    "Län"
ORDER BY
    antal_beviljad DESC,
    "Län"
LIMIT
    5;

--1h site-based programs
SELECT
    "Utbildningsområde",
    ROUND(
        COUNT(*) FILTER (
            WHERE
                Studieform = 'Bunden'
        ) / COUNT(*),
        2
    ) AS andel_bunden,
    ROUND(
        COUNT(*) FILTER (
            WHERE
                Studieform = 'Distans'
        ) / COUNT(*),
        2
    ) AS andel_distans
FROM
    tabell_3
GROUP BY
    "Utbildningsområde"
ORDER BY
    andel_bunden DESC,
    "Utbildningsområde";

-- 1i) Interpretation: unique program names (not applications).
-- Regex instead of ILIKE: ILIKE gives false positives (Sustainable, Chain, Maintenance).
-- TRIM required: the same name appears both with and without trailing whitespace.
SELECT
    COUNT(DISTINCT TRIM(Utbildningsnamn)) AS ai_utbildningar
FROM
    tabell_3
WHERE
    regexp_matches (Utbildningsnamn, '\bAI\b');