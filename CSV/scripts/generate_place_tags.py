import csv
import random
from datetime import datetime

def generate_place_tags(num_tags, num_places, num_tags_available):
    place_tags = []
    # Keep track of tag assignments to avoid duplicates
    assigned_tags = set()
    
    # Try to generate the requested number of combinations, but don't get stuck in an infinite loop
    attempts = 0
    max_attempts = num_tags * 10
    
    while len(place_tags) < num_tags and attempts < max_attempts:
        attempts += 1
        pl_id = random.randint(1, num_places)
        tag_id = random.randint(1, num_tags_available)
        
        # Skip if this combination already exists
        if (pl_id, tag_id) in assigned_tags:
            continue
        
        assigned_tags.add((pl_id, tag_id))
        
        # Add current timestamp for pt_date
        pt_date = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        place_tags.append([pl_id, tag_id, pt_date])
    
    # Sort by pl_id and tag_id to make it easier to spot duplicates
    place_tags.sort(key=lambda x: (x[0], x[1]))
    return place_tags

def write_place_tags_to_csv(place_tags, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['pl_id', 'tag_id', 'pt_date'])  # Header
        writer.writerows(place_tags)

if __name__ == "__main__":
    num_tags = 50  # Number of place-tag assignments
    num_places = 100  # Number of places
    num_tags_available = 20  # Number of available tags
    place_tags = generate_place_tags(num_tags, num_places, num_tags_available)
    write_place_tags_to_csv(place_tags, '../output/place_tags.csv')