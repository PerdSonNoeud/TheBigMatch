import csv
import random

def generate_place_tags(num_tags, num_places):
    place_tags = []
    for _ in range(num_tags):
        pl_id = random.randint(1, num_places)  # Assuming place IDs are from 1 to num_places
        tag_id = random.randint(1, 10)  # Assuming tag IDs are from 1 to 10
        place_tags.append([pl_id, tag_id])
    
    return place_tags

def write_place_tags_to_csv(place_tags, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['pl_id', 'tag_id'])  # Header
        writer.writerows(place_tags)

if __name__ == "__main__":
    num_tags = 100  # Specify the number of place tags to generate
    num_places = 10  # Assuming there are 10 places
    place_tags = generate_place_tags(num_tags, num_places)
    write_place_tags_to_csv(place_tags, '../output/place_tags.csv')  # Output to place_tags.csv