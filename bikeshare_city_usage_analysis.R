library(ggplot2)
ny = read.csv('new_york_city.csv')
wash = read.csv('washington.csv')
chi = read.csv('chicago.csv')

# ---

head(ny)

# ---

head(wash)

# ---

head(chi)

# ---

# Parse Start.Time and bucket each ride into Overnight/Morning/Afternoon/Evening
bucket_hours = function(df, city_name) {
  df = data.frame(Start.Time = df$Start.Time)
  df$hour = as.integer(format(as.POSIXct(as.character(df$Start.Time), format = "%Y-%m-%d %H:%M:%S"), "%H"))
  df$time_of_day = ifelse(df$hour <= 5, "Overnight",
                   ifelse(df$hour <= 11, "Morning",
                   ifelse(df$hour <= 17, "Afternoon", "Evening")))
  df$time_of_day = factor(df$time_of_day, levels = c("Overnight", "Morning", "Afternoon", "Evening"))
  df$city = city_name
  df
}

# Combine all three cities into one frame
all_data = rbind(
  bucket_hours(ny,   "New York City"),
  bucket_hours(chi,  "Chicago"),
  bucket_hours(wash, "Washington")
)

# Count rides per individual hour, then average those hourly counts within each time bucket
hourly = aggregate(Start.Time ~ city + time_of_day + hour, data = all_data, FUN = length)
colnames(hourly) = c("city", "time_of_day", "hour", "rides")
avg_riders$avg_rides = round(avg_riders$avg_rides, 2)
colnames(avg_riders) = c("city", "time_of_day", "avg_rides")

# Display summary stats
avg_riders

# Plot
ggplot(avg_riders, aes(x = time_of_day, y = avg_rides, fill = city)) +
  geom_col() +
  labs(
    title = "Average Riders by Time of Day and City",
    x = "Time of Day",
    y = "Average Number of Riders",
    fill = "City"
  ) +
  theme_minimal()

# ---

# Wrap long station names so they fit on the y-axis
wrap_label = function(x, width = 15) {
  sapply(strwrap(x, width = width, simplify = FALSE), paste, collapse = "\n")
}

# Get top N stations by ride count for a single city
top_stations = function(df, city_name, n = 3) {
  counts = sort(table(df$Start.Station), decreasing = TRUE)
  result = as.data.frame(counts[1:n])
  colnames(result) = c("station", "count")
  result$station = wrap_label(as.character(result$station))
  result$city = city_name
  result
}

# Combine top 3 from each city
all_stations = rbind(
  top_stations(ny,   "New York City"),
  top_stations(chi,  "Chicago"),
  top_stations(wash, "Washington")
)

# Display summary stats
all_stations

# Plot
ggplot(all_stations, aes(x = reorder(station, count), y = count, fill = city)) +
  geom_col() +
  coord_flip() +
  facet_wrap(~ city, scales = "free_y", ncol = 1) +
  labs(
    title = "Top 3 Most Common Start Stations by City",
    x = "Station",
    y = "Number of Rides",
    fill = "City"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

# ---

# Build a slim frame per city with just duration, user type, and city label
ny_sub   = data.frame(duration = ny$Trip.Duration,   user_type = ny$User.Type,   city = "New York City")
chi_sub  = data.frame(duration = chi$Trip.Duration,  user_type = chi$User.Type,  city = "Chicago")
wash_sub = data.frame(duration = wash$Trip.Duration, user_type = wash$User.Type, city = "Washington")

# Combine, rename Customer → On-Demand, convert seconds to minutes
all_trips = rbind(ny_sub, chi_sub, wash_sub)
all_trips$user_type = ifelse(all_trips$user_type == "Customer", "On-Demand", "Subscriber")
all_trips$duration = all_trips$duration / 60

# Cap at 60 minutes for readability and drop NAs
all_trips = all_trips[all_trips$duration <= 60, ]
all_trips = all_trips[!is.na(all_trips$user_type) & !is.na(all_trips$duration), ]

# Summary stats: mean and median duration per city + user type
mean_duration   = aggregate(duration ~ city + user_type, data = all_trips, FUN = mean)
median_duration = aggregate(duration ~ city + user_type, data = all_trips, FUN = median)
summary_stats   = merge(mean_duration, median_duration, by = c("city", "user_type"))
colnames(summary_stats) = c("city", "user_type", "mean_minutes", "median_minutes")
summary_stats$mean_minutes   = round(summary_stats$mean_minutes,   2)
summary_stats$median_minutes = round(summary_stats$median_minutes, 2)
summary_stats

# Plot
ggplot(all_trips, aes(x = city, y = duration, fill = user_type)) +
  geom_boxplot() +
  labs(
    title = "Trip Duration by User Type and City",
    x = "City",
    y = "Trip Duration (Minutes)",
    fill = "User Type"
  ) +
  theme_minimal()
