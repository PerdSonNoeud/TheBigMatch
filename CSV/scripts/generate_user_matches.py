import csv
import random
from datetime import datetime

import pandas as pd


def generate_user_matches(num_matches, num_users):
    matches = []
    # Keep track of matches to avoid duplicates
    assigned_matches = set()

    try:
        user_file = pd.read_csv('CSV/output/users.csv')
        if user_file.empty:
            raise ValueError("User file is empty. Please generate users first.")

        for _ in range(num_matches):
            u_id1 = random.randint(1, num_users)

            user1 = user_file[user_file['id'] == u_id1]
            if user1.empty:
                continue  # Skip si pas trouvé

            genre1 = user1.iloc[0]['gender']
            orientation1 = user1.iloc[0]['orientation']

            match orientation1:
                case 'straight':
                    target_genre = 'female' if genre1 == 'male' else 'male'
                    potential_matches = user_file[(user_file['gender'] == target_genre) & (user_file['id'] != u_id1)]
                case 'gay':
                    potential_matches = user_file[(user_file['gender'] == genre1) & (user_file['id'] != u_id1)]
                case 'bi':
                    potential_matches = user_file[user_file['id'] != u_id1]

            potential_matches = potential_matches[
                ~potential_matches['id'].isin([uid2 for (uid1, uid2) in assigned_matches] + [uid1 for (uid1, uid2) in assigned_matches])
            ]

            if potential_matches.empty:
                continue

            u_id2 = potential_matches.sample(1).iloc[0]['id']
            assigned_matches.add((u_id1, u_id2))
            match_date = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
            matches.append([u_id1, u_id2, match_date])
            matches.append([u_id2, u_id1, match_date])

    except Exception:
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
    num_matches = 500  # Number of matches
    num_users = 1000  # Number of users
    matches = generate_user_matches(num_matches, num_users)
    write_user_matches_to_csv(matches, '../output/user_matches.csv')
