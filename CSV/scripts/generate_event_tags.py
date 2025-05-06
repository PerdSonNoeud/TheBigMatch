import csv
import random

def generate_event_tags(num_tags, num_events):
    event_tags = []
    for _ in range(num_tags):
        ev_id = random.randint(1, num_events)  # Randomly select an event ID
        tag_id = random.randint(1, 10)  # Assuming there are 10 tags available
        event_tags.append([ev_id, tag_id])
    return event_tags

def write_event_tags_to_csv(event_tags, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['ev_id', 'tag_id'])  # Header
        writer.writerows(event_tags)

if __name__ == "__main__":
    num_tags = 110  # Specify the number of event tags to generate
    num_events = 10  # Adjust this based on the number of events you have
    event_tags = generate_event_tags(num_tags, num_events)
    write_event_tags_to_csv(event_tags, '../output/event_tags.csv')  # Output to event_tags.csv