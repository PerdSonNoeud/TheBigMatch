import csv
import random
from datetime import datetime, timedelta


def generate_random_events(num_events, user_ids, place_ids):
    event_titles = [
        "Concert", "Art Exhibition", "Food Festival", "Tech Conference",
        "Networking Event", "Theater Play", "Comedy Show", "Sports Match",
        "Dance Performance", "Film Screening", "Book Launch", "Charity Gala",
        "Fashion Show", "Workshop", "Seminar", "Webinar", "Meetup",
        "Panel Discussion", "Game Night", "Trivia Night", "Outdoor Adventure",
        "Cooking Class", "Yoga Retreat", "Photography Walk", "Music Jam",
        "Craft Fair", "Science Fair", "Startup Pitch", "Hackathon"
    ]

    event_descriptions = [
        "Join us for an amazing experience!",
        "Don't miss out on this exciting event!",
        "A night to remember with great performances!",
        "Explore the latest trends and innovations!",
        "Connect with like-minded individuals!",
        "Enjoy delicious food and great company!",
        "Laugh out loud with our talented comedians!",
        "Witness an exciting match between top teams!"
        "Experience the beauty of art and culture!",
        "Learn new skills and meet new friends!",
        "A fun-filled day with activities for everyone!",
        "Get inspired by industry leaders and experts!",
        "Support a good cause while having fun!",
        "Discover new talents and hidden gems!",
        "A unique blend of fashion and creativity!",
        "Expand your knowledge and network!",
    ]

    events = []
    for _ in range(num_events):
        title = random.choice(event_titles)
        description = random.choice(event_descriptions)
        start_time = datetime.now() + timedelta(days=random.randint(1, 30))
        end_time = start_time + timedelta(hours=random.randint(1, 5))
        price = round(random.uniform(10, 100), 2)
        creator_id = random.choice(user_ids)
        place_id = random.choice(place_ids)
        source = random.choice(["Website", "Social Media", "Email"])

        rd = random.randint(1, 100)
        if rd <= 10:
            source = "NULL"  # 10% chance to set source to NULL

        events.append([
            title, description, start_time.strftime("%Y-%m-%d %H:%M:%S"),
            end_time.strftime("%Y-%m-%d %H:%M:%S"), price, creator_id, place_id, source
        ])

    return events


def write_events_to_csv(events, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(["Title", "Description", "Start Time", "End Time", "Price", "Creator ID", "Place ID", "Source"])
        writer.writerows(events)


if __name__ == "__main__":
    num_events = 100  # Generate 200 events
    user_ids = [i for i in range(1, 1001)]  # Assuming user IDs from 1 to 100
    place_ids = [i for i in range(1, 24)]  # Assuming place IDs from 1 to 23
    events = generate_random_events(num_events, user_ids, place_ids)
    write_events_to_csv(events, '../output/events.csv')  # Output to events.csv
