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