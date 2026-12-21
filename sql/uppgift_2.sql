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