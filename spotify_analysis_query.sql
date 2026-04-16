-- Advance SQL Project -- Spotify Dataset Analysis

drop table if exists spotify;
create table spotify
(
	artist varchar(255),
	track varchar(255),
	album varchar(255),
	album_type varchar(50),
	danceability float,
	energy float,
	loudness float,
	speechiness float,
	acousticness float,
	instrument float,
	liveness float,
	valence float,
	tempo float,
	duration_min float,
	title varchar(255),
	channel varchar(255),
	views float,
	likes bigint,
	comments bigint, 
	licensed boolean,
	official_video boolean,
	stream bigint,
	energy_liveness float,
	most_played_on varchar(50)	
);

-- ------------------------------------------
-- Exploratory Data Analysis
-- ------------------------------------------

select count(*) from spotify;

select count(distinct artist) from spotify;

select count(distinct album) from spotify;

select distinct album_type from spotify;

select max(duration_min) from spotify;

select min(duration_min) from spotify;

select * from spotify where duration_min = 0;

delete from spotify where duration_min = 0;

select distinct channel from spotify;

select distinct most_played_on from spotify;

-- -------------------------------------------
-- Data Analysis - Solving Business Questions
-- -------------------------------------------

-- Q1. Retrieve the names of all tracks that have more than 1 billion streams.
select track, stream from spotify where stream >= 1000000000;

-- Q2. List all albums along with their respective artists.
select distinct album, artist from spotify order by 1;

-- Q3. Get the total number of comments for tracks where licensed = True.
select sum(comments) as total_comments from spotify where licensed = 'true';

-- Q4. Find all tracks that belong to album type single.
select track, album_type from spotify where album_type = 'single';

-- Q5. Count the total number of tracks by each artist.
select artist, count(track) as total_songs from spotify group by artist
order by 2 desc;

-- Q6. Calculate the average danceability of tracks in each album.
select album, avg(danceability) as avg_danceability from spotify group by album
order by 2 desc;

-- Q7. Find the top 5 tracks with highest energy values.
select track, max(energy) from spotify 
group by 1 
order by 2 desc limit 5; 

-- Q8. List all tracks along with their views and likes where official_video = True.
select track, sum(views) as total_views, sum(likes) as total_likes from spotify
where official_video = 'true'
group by 1 order by 2 desc;

-- Q9. For each album calculate the total views of all associated tracks.
select album, track, sum(views) as total_views from spotify
group by 1,2 order by 3 desc;

-- Q10. Retrieve the track names that have been streamed on spotify more than youtube.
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
	
-- Q11. Find the top 3 most-viewed tracks for each artist using window functions. 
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

-- Q12. Write a query to find tracks where the liveness score is above average
select artist, track, liveness from spotify 
where liveness > (select avg(liveness) from spotify);

-- Q13. Use a with clause to calculate the difference between the highest and lowest energy values for tracks in each album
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

