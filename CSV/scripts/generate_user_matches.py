import csv
import random

def generate_user_matches(num_matches, user_ids):
    matches = []
    for _ in range(num_matches):
        u_id1 = random.choice(user_ids)
        u_id2 = random.choice(user_ids)
        
        # Ensure that a user does not match with themselves
        while u_id1 == u_id2:
            u_id2 = random.choice(user_ids)
        
        matches.append([u_id1, u_id2])
    
    return matches

def write_user_matches_to_csv(matches, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id1', 'u_id2'])  # Header
        writer.writerows(matches)

if __name__ == "__main__":
    num_matches = 100  # Specify the number of matches to generate
    user_ids = range(1, 101)  # Assuming user IDs are from 1 to 100
    matches = generate_user_matches(num_matches, user_ids)
    write_user_matches_to_csv(matches, '../output/user_matches.csv')  # Output to user_matches.csv