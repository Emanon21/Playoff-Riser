SELECT *
FROM playoff_stats_3yrs;

 -- Playoff stats staging
CREATE TABLE  playoff_stats_staging
LIKE playoff_stats_3yrs;

INSERT INTO playoff_stats_staging
SELECT *
FROM playoff_stats_3yrs;
 
SELECT *
FROM playoff_stats_staging;

SELECT player, ROUND(AVG(PTS), 2)
FROM playoff_stats_staging
GROUP BY player;

SELECT player, ROUND(AVG(MP), 2)
FROM playoff_stats_staging
GROUP BY player;

-- Clean names again
SELECT player
FROM playoff_stats_staging
WHERE player LIKE '%?%'
GROUP BY player;

UPDATE playoff_stats_staging
SET player = 'Alperen Sengün'
WHERE player LIKE '%Alperen ?engün%';




