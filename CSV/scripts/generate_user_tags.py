import csv
import random
from datetime import datetime

def generate_user_tags(num_tags, user_ids, tag_ids):
    user_tags = []
    for _ in range(num_tags):
        u_id = random.choice(user_ids)
        tag_id = random.choice(tag_ids)
        user_tags.append([u_id, tag_id, datetime.now().strftime('%Y-%m-%d %H:%M:%S')])
    return user_tags

def write_user_tags_to_csv(user_tags, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'tag_id', 'ut_date'])  # Header
        writer.writerows(user_tags)

if __name__ == "__main__":
    num_tags = 200  # Specify the number of user tags to generate
    user_ids = range(1, 101)  # Assuming user IDs from 1 to 100
    tag_ids = range(1, 11)  # Assuming tag IDs from 1 to 10 (based on tags.csv)
    user_tags = generate_user_tags(num_tags, user_ids, tag_ids)
    write_user_tags_to_csv(user_tags, '../output/user_tags.csv')  # Output to user_tags.csv