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

-- Q2.3: Do applications with "AI" in the program name get approved more or less often?
-- Compared per education area against the area's overall approval rate.
--
-- Why this matters for The Skool:
-- AI is a popular word right now and many providers put it in their program names.
-- The Skool needs to know if that actually helps an application, or if it hurts.
--
-- Result: in every area, AI applications were approved less often than the area average.
-- Data/IT: 1 of 30 AI applications approved (3.3%), compared to 14.1% for all Data/IT.
-- So adding "AI" to the name does not seem to increase the chance of approval.
-- One possible reason is that MYH already sees too many AI programs, or that the
-- applications fail to show a real need from employers. This is an interpretation, not a proof.
--
-- How it works:
-- The CTE counts four numbers per area: all applied, all approved, AI applied, AI approved.
-- The regex \bAI\b is used inside FILTER (not WHERE) so the baseline stays in the same query.
-- The outer query calculates the two percentages and removes areas with no AI applications
-- (otherwise division by zero).
--
-- Limitations: only one application round (2025), so this is not a trend over time.
-- The AI numbers are small in most areas.
--
-- Query and comment written with help from an LLM, reviewed by me.
WITH
    ai_per_omrade AS (
        SELECT
            "Utbildningsområde",
            COUNT(*) AS alla_sokta,
            COUNT(*) FILTER (
                WHERE
                    Beslut = 'Beviljad'
            ) AS alla_beviljade,
            COUNT(*) FILTER (
                WHERE
                    regexp_matches (Utbildningsnamn, '\bAI\b')
            ) AS ai_sokta,
            COUNT(*) FILTER (
                WHERE
                    regexp_matches (Utbildningsnamn, '\bAI\b')
                    AND Beslut = 'Beviljad'
            ) AS ai_beviljade
        FROM
            tabell_3
        GROUP BY
            "Utbildningsområde"
    )
SELECT
    "Utbildningsområde",
    ai_sokta,
    ai_beviljade,
    ROUND(ai_beviljade / ai_sokta * 100, 1) AS procent_beviljade_ai,
    ROUND(alla_beviljade / alla_sokta * 100, 1) AS procent_beviljade_alla
FROM
    ai_per_omrade
WHERE
    ai_sokta > 0
ORDER BY
    ai_sokta DESC;