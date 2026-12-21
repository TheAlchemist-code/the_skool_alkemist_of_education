-- Q2.1: Who are the top 3 competitors in each education area?
-- Counted by number of approved applications per provider (administrative unit).
--
-- Why this matters for The Skool:
-- If The Skool wants to apply in an area, it needs to know who already gets
-- programs approved there. These are the providers to compare against and learn from.
-- I also added Huvudmannatyp to see if the top players are private or municipal.
--
-- Why RANK and not ROW_NUMBER:
-- Many providers have the same number of approvals. ROW_NUMBER would cut some of them
-- out at random. RANK keeps everyone who is tied, so no competitor is hidden.
-- Downside: some areas get more than 3 rows. In Lantbruk 19 providers make the "top 3",
-- which shows that market is very spread out with no big player.
--
-- Note: the data is per administrative unit, not per company group.
-- For example IT-Högskolan Stockholm AB and IT-Högskolan Sverige AB count as two providers.
-- LLM reviwed the text so that the argument becomes more compelling. 
--- Window functioner
WITH
    beviljade_per_anodnare AS (
        SELECT
            "Utbildningsområde",
            "Utbildningsanordnare administrativ enhet",
            "Huvudmannatyp",
            COUNT(*) AS antal_beviljade_ansokningar
        FROM
            tabell_3
        WHERE
            Beslut = 'Beviljad'
        GROUP BY
            "Utbildningsområde",
            "Utbildningsanordnare administrativ enhet",
            "Huvudmannatyp"
    )
SELECT
    *,
    RANK() OVER (
        PARTITION BY
            "Utbildningsområde"
        ORDER BY
            antal_beviljade_ansokningar DESC
    ) AS placering
FROM
    beviljade_per_anodnare QUALIFY placering <= 3
ORDER BY
    "Utbildningsområde",
    placering,
    "Utbildningsanordnare administrativ enhet";

--Set operations 
-- Q2.2: In which counties (län) did providers apply for Data/IT programs
-- but did not get a single one approved?
--
-- Why this matters for The Skool:
-- These counties are either hard markets for Data/IT, or open markets where
-- nobody has succeeded yet. Both are useful to know before The Skool applies there.
-- If many different providers tried and all failed, it is probably hard to get approved.
-- If only one provider tried, the county may just be untested.
--
-- Result: 9 counties, 20 rejected applications in total.
-- Örebro had the most attempts: 5 applications from 3 different providers, all rejected.
-- In Norrbotten, 2 applications came from the same provider.
--
-- How it works:
-- EXCEPT takes counties where Data/IT was applied for and removes counties
-- where Data/IT was approved. What is left is counties with zero approvals.
-- Then I count applications and unique providers for those counties.
--
-- Limitations:
-- 'Flera kommuner' is not a real county and is excluded. Those applications
-- belong to real counties but are not counted here (see bonus task 3).
-- The numbers are small, so this shows a signal, not a proof.
--
-- Outer query correction was done with help from an LLM.
WITH
    lan_utan_beviljade AS (
        SELECT DISTINCT
            "Län"
        FROM
            tabell_3
        WHERE
            "Utbildningsområde" = 'Data/IT'
            AND "Län" <> 'Flera kommuner'
        EXCEPT
        SELECT DISTINCT
            "Län"
        FROM
            tabell_3
        WHERE
            "Utbildningsområde" = 'Data/IT'
            AND Beslut = 'Beviljad'
    )
SELECT
    "Län",
    COUNT(*) AS antal_sokta,
    COUNT(
        DISTINCT "Utbildningsanordnare administrativ enhet"
    ) AS antal_anordnare
FROM
    tabell_3
WHERE
    "Utbildningsområde" = 'Data/IT'
    AND "Län" IN (
        SELECT
            "Län"
        FROM
            lan_utan_beviljade
    )
GROUP BY
    "Län"
ORDER BY
    antal_sokta DESC,
    "Län";