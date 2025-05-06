import csv
import random
from datetime import datetime

def generate_event_tags(num_tags, num_events, num_tags_available):
    event_tags = []
    # Keep track of tag assignments to avoid duplicates
    assigned_tags = set()
    
    # Try to generate the requested number of combinations, but don't get stuck in an infinite loop
    attempts = 0
    max_attempts = num_tags * 10
    
    while len(event_tags) < num_tags and attempts < max_attempts:
        attempts += 1
        ev_id = random.randint(1, num_events)
        tag_id = random.randint(1, num_tags_available)
        
        # Skip if this combination already exists
        if (ev_id, tag_id) in assigned_tags:
            continue
        
        assigned_tags.add((ev_id, tag_id))
        
        # Add current timestamp for et_date
        et_date = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        event_tags.append([ev_id, tag_id, et_date])
    
    # Sort by ev_id and tag_id to make it easier to spot duplicates
    event_tags.sort(key=lambda x: (x[0], x[1]))
    return event_tags

def write_event_tags_to_csv(event_tags, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['ev_id', 'tag_id', 'et_date'])  # Header
        writer.writerows(event_tags)

if __name__ == "__main__":
    num_tags = 50  # Number of event-tag assignments
    num_events = 100  # Number of events
    num_tags_available = 20  # Number of available tags
    event_tags = generate_event_tags(num_tags, num_events, num_tags_available)
    write_event_tags_to_csv(event_tags, '../output/event_tags.csv')