import csv
import random
from datetime import datetime

def generate_user_matches(num_matches, num_users):
    matches = []
    # Keep track of matches to avoid duplicates
    assigned_matches = set()
    
    for _ in range(num_matches):
        u_id1 = random.randint(1, num_users)
        u_id2 = random.randint(1, num_users)
        
        # Ensure that users don't match with themselves and avoid duplicates
        while u_id1 == u_id2 or (u_id1, u_id2) in assigned_matches or (u_id2, u_id1) in assigned_matches:
            u_id1 = random.randint(1, num_users)
            u_id2 = random.randint(1, num_users)
        
        assigned_matches.add((u_id1, u_id2))
        
        # Add current timestamp for match_date
        match_date = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        matches.append([u_id1, u_id2, match_date])
    
    return matches

def write_user_matches_to_csv(matches, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id1', 'u_id2', 'match_date'])  # Header
        writer.writerows(matches)

if __name__ == "__main__":
    num_matches = 50  # Number of matches
    num_users = 100  # Number of users
    matches = generate_user_matches(num_matches, num_users)
    write_user_matches_to_csv(matches, '../output/user_matches.csv')