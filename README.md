# 🎵 Spotify Advanced SQL & BI Pipeline

## 📌 Project Context
This project is a guided implementation of an Advanced SQL pipeline, utilized to rapidly master complex database querying techniques and end-to-end data visualization. 

*Note: An independent, end-to-end SQL architectural project using a custom commercial dataset is currently in active development to replace this exercise. This repository serves as a live demonstration of my current technical stack.*

## 🛠️ Technical Arsenal
* **Database:** PostgreSQL
* **Querying:** Advanced SQL (CTEs, Window Functions, Subqueries, Aggregations)
* **Visualization:** Power BI
* **Optimization:** `EXPLAIN ANALYZE`, Database Indexing

## 📊 Executive Dashboard
To make backend SQL insights accessible to non-technical stakeholders, I engineered a Power BI dashboard connecting directly to the aggregated data views. 

![Spotify Power BI Dashboard](spotify_dashboard.png)

* **Platform Dominance:** Visualized the extreme variance between YouTube views and actual Spotify audio streams.
* **Global Leaderboards:** Dynamic Top 10 filtering by total views utilizing calculated metrics.
* **Audio Feature Correlation:** A scatter matrix with a linear regression trendline mapping track `energy` against `danceability` to identify structural trends in viral songs.

## 💻 Key SQL Implementations
This project answers 15 specific business questions. Below are highlighted examples of the advanced logic utilized:

### 1. Window Functions (`DENSE_RANK`, `PARTITION BY`)
*Identified the top 3 most-viewed tracks for every single artist in the dataset.*
```sql
with ranking_artist as
(
	select 
		artist, 
		track, 
		sum(views) as total_views, 
		dense_rank() over(partition by artist order by sum(views) desc) as rank
	from spotify
	group by 1,2
	order by 1,3 desc
)
select * from ranking_artist where rank <= 3;
```

### 2. Common Table Expressions (CTEs)
* Calculated the energy variance between the highest and lowest energy tracks within specific albums.*
```sql
with energy_difference_table as
(
	select
		album,
		max(energy) as highest_energy,
		min(energy) as lowest_energy
	from spotify
	group by 1
)
select
	album,
	highest_energy - lowest_energy as energy_diff from energy_difference_table
	order by 2 desc;
```

### 3. Case Statements & Filtered Aggregations
* Determined which tracks performed mathematically better on Spotify versus YouTube by dynamically pivoting row values into columns.*
```sql
select * from
(
	select
		track,
		coalesce(sum(case when most_played_on = 'Youtube' then stream end),0) as streamed_on_youtube,
		coalesce(sum(case when most_played_on = 'Spotify' then stream end),0) as streamed_on_spotify
	from spotify
	group by 1
) as temp_1
where streamed_on_spotify > streamed_on_youtube and streamed_on_youtube != 0;
```  


