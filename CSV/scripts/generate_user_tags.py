import csv
import random
from datetime import datetime

def generate_user_tags(num_tags, num_users, num_tags_available):
    user_tags = []
    # Keep track of tag assignments to avoid duplicates
    assigned_tags = set()
    
    # Try to generate the requested number of combinations, but don't get stuck in an infinite loop
    attempts = 0
    max_attempts = num_tags * 10
    
    while len(user_tags) < num_tags and attempts < max_attempts:
        attempts += 1
        u_id = random.randint(1, num_users)
        tag_id = random.randint(1, num_tags_available)
        
        # Skip if this combination already exists
        if (u_id, tag_id) in assigned_tags:
            continue
        
        assigned_tags.add((u_id, tag_id))
        
        # Add current timestamp for ut_date
        ut_date = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        user_tags.append([u_id, tag_id, ut_date])
    
    # Sort by u_id and tag_id to make it easier to spot duplicates
    user_tags.sort(key=lambda x: (x[0], x[1]))
    return user_tags

def write_user_tags_to_csv(user_tags, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'tag_id', 'ut_date'])  # Header
        writer.writerows(user_tags)

if __name__ == "__main__":
    num_tags = 150  # Number of user-tag assignments
    num_users = 100  # Number of users
    num_tags_available = 20  # Number of available tags
    user_tags = generate_user_tags(num_tags, num_users, num_tags_available)
    write_user_tags_to_csv(user_tags, '../output/user_tags.csv')