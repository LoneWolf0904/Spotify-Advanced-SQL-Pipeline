# 🎵 Spotify Advanced SQL & BI Pipeline
 
## 📌 Project Overview
 
An end-to-end data engineering and analytics pipeline built to process and analyse **20,000+ global Spotify streaming records**. The goal was to extract meaningful business intelligence from raw streaming data — answering real commercial questions around platform dominance, artist performance, and audio feature trends — and surface those insights through an executive-facing BI dashboard.
 
---
 
## 🛠️ Tech Stack
 
| Layer | Tool |
|---|---|
| Database | PostgreSQL |
| Querying | Advanced SQL (CTEs, Window Functions, Subqueries) |
| Visualisation | Power BI |
 
---
 
## 📊 Executive Dashboard
 
[![Spotify Power BI Dashboard](https://github.com/LoneWolf0904/Spotify-Advanced-SQL-Pipeline/raw/main/spotify_dashboard.png)](https://github.com/LoneWolf0904/Spotify-Advanced-SQL-Pipeline/blob/main/spotify_dashboard.png)
 
The Power BI dashboard connects directly to aggregated SQL views and is designed for non-technical stakeholders. Key panels include:
 
- **Platform Dominance:** Visualises the variance between YouTube views and Spotify audio streams to identify where artists are actually being consumed
- **Global Leaderboards:** Dynamic Top 10 filtering by total views using calculated DAX metrics
- **Audio Feature Correlation:** Scatter matrix with a linear regression trendline mapping track `energy` against `danceability` to identify structural trends in high-performing tracks
---
 
## 💻 Key SQL Implementations
 
The pipeline answers **13 specific business questions**. Below are highlighted examples of the advanced query logic used.
 
### 1. Window Functions — Artist-Level Track Rankings
 
*Identifies the top 3 most-viewed tracks for every artist in the dataset using `DENSE_RANK` and `PARTITION BY`.*
 
```sql
WITH ranking_artist AS (
    SELECT 
        artist, 
        track, 
        SUM(views) AS total_views, 
        DENSE_RANK() OVER (PARTITION BY artist ORDER BY SUM(views) DESC) AS rank
    FROM spotify
    GROUP BY 1, 2
    ORDER BY 1, 3 DESC
)
SELECT * FROM ranking_artist WHERE rank <= 3;
```
 
### 2. CTEs — Album Energy Variance Analysis
 
*Calculates the energy range within each album to identify which albums have the most dynamic audio variation.*
 
```sql
WITH energy_difference_table AS (
    SELECT
        album,
        MAX(energy) AS highest_energy,
        MIN(energy) AS lowest_energy
    FROM spotify
    GROUP BY 1
)
SELECT
    album,
    highest_energy - lowest_energy AS energy_diff
FROM energy_difference_table
ORDER BY 2 DESC;
```
 
### 3. Conditional Aggregations — Platform Performance Comparison
 
*Pivots row-level platform data into columns to identify which tracks over-index on Spotify vs. YouTube.*
 
```sql
SELECT * FROM (
    SELECT
        track,
        COALESCE(SUM(CASE WHEN most_played_on = 'Youtube' THEN stream END), 0) AS streamed_on_youtube,
        COALESCE(SUM(CASE WHEN most_played_on = 'Spotify' THEN stream END), 0) AS streamed_on_spotify
    FROM spotify
    GROUP BY 1
) AS platform_pivot
WHERE streamed_on_spotify > streamed_on_youtube 
  AND streamed_on_youtube != 0;
```
 
---
