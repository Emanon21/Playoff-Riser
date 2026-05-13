SELECT *
FROM regular_season_3yrs;

SHOW COLUMNS FROM regular_season_3yrs;

-- Create a table to clean and not mess with the original data

-- Regular Season staging table
CREATE TABLE regular_season_average
LIKE regular_season_3yrs;

RENAME TABLE regular_season_average TO regular_season_staging;

INSERT INTO regular_season_staging
SELECT *
FROM regular_season_3yrs;

SELECT *
FROM regular_season_staging;


SELECT 
    player,
    ROUND(AVG(PTS), 2) AS avg_pts
FROM regular_season_staging
GROUP BY player
HAVING AVG(PTS) > 30;



SELECT player, ROUND(AVG(MP), 2)
FROM regular_season_staging
GROUP BY player;

-- Found out some european names are wrong like Nikola Jokic
SELECT player
FROM regular_season_staging
WHERE player LIKE '%?%'
GROUP BY player;

-- clean name one by one
UPDATE regular_season_staging
SET player = 'Karlo Matkovic'
WHERE player LIKE '%Karlo Matkovi?%';


-- We will create a CTE with the columns we need to average
WITH regular_season_per100_average AS
(
SELECT
    player,
    ROUND(AVG(`eFG%`), 2) AS avg_efg_pct,
    ROUND(AVG(TRB), 2) AS avg_TRB,
    ROUND(AVG(AST), 2) AS avg_AST,
    ROUND(AVG(BLK), 2) AS avg_BLK,
    ROUND(AVG(TOV), 2) AS avg_TOV,
    ROUND(AVG(PTS), 2) AS avg_PTS,
    ROUND(AVG(ORtg), 2) AS avg_ORtg,
    ROUND(AVG(DRtg), 2) AS avg_DRtg,
    ROUND(AVG(MP), 2) AS avg_MP,
    COUNT(DISTINCT Year) AS regular_years
FROM regular_season_staging
GROUP BY player
),

playoff_stats_per100_average AS
(
SELECT
	player,
    ROUND(AVG(`eFG%`), 2) AS avg_efg_pct,
    ROUND(AVG(TRB), 2) AS avg_TRB,
    ROUND(AVG(AST), 2) AS avg_AST,
    ROUND(AVG(BLK), 2) AS avg_BLK,
    ROUND(AVG(TOV), 2) AS avg_TOV,
    ROUND(AVG(PTS), 2) AS avg_PTS,
    ROUND(AVG(ORtg), 2) AS avg_ORtg,
    ROUND(AVG(DRtg), 2) AS avg_DRtg,
    ROUND(AVG(MP), 2) AS avg_MP,
    COUNT(DISTINCT Year) AS playoff_years
FROM playoff_stats_staging
GROUP BY player
)
SELECT 
	r.player,
    ROUND((p.avg_PTS - r.avg_PTS), 2) AS pts_diff,
    ROUND((p.avg_AST - r.avg_AST), 2) AS ast_diff,
    ROUND((p.avg_efg_pct - r.avg_efg_pct), 2) AS efg_diff,
    ROUND((r.avg_TOV - p.avg_TOV), 2) AS tov_improvement,
    ROUND(r.avg_MP, 2) AS avg_MP,
    r.regular_years,
    p.playoff_years
FROM regular_season_per100_average AS r
JOIN playoff_stats_per100_average AS p
	ON r.player = p.player
WHERE r.avg_PTS > 30
AND r.regular_years >= 3
AND p.playoff_years >= 2
ORDER BY pts_diff DESC;





