# U.S. Bikeshare City Usage Analysis

Exploratory analysis of 2017 bikeshare ride data from New York City, Chicago, and Washington D.C. The analysis addresses three questions: which time of day sees the most rides (and whether the pattern differs by city), which start stations are most popular in each city, and whether trip duration varies between subscriber and on-demand user types. Written in R using ggplot2.

## Data Sources

The three data files are not included in this repository. Download the pre-processed CSV files from the original source programs and place them in the project root alongside the notebook.

| File | Source |
|------|--------|
| `chicago.csv` | [Divvy Bikes system data](https://divvy-tripdata.s3.amazonaws.com/index.html) |
| `new_york_city.csv` | [Citi Bike system data](https://s3.amazonaws.com/tripdata/index.html) |
| `washington.csv` | [Capital Bikeshare system data](https://capitalbikeshare.com/system-data) |

The files used here are cleaned January–June 2017 excerpts. Column names (`Start.Time`, `Trip.Duration`, `Start.Station`, `User.Type`, `Gender`, `Birth.Year`) must match exactly.

## Dependencies

- R (>= 3.5)
- ggplot2
- jupyter (for notebook rendering)
- nbconvert (for HTML export)
