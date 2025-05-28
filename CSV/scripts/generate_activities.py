import csv
import random
from datetime import datetime, timedelta

# Configuration
NUM_ACTIVITIES = 100  # Nombre de activités à générer
USER_IDS = range(1, 1001)  # IDs d'utilisateur de 1 à 100
ACTIVITY_TYPES = ['Running', 'Swimming', 'Cycling', 'Yoga', 'Hiking', 'Dancing', 'Cooking', 'Reading', 'Gaming',
                  'Traveling', 'Photography', 'Writing', 'Painting', 'Gardening', 'Fishing', 'Camping', 'Shopping',
                  'Volunteering']


# Fonction pour générer des activités aléatoires
def generate_activities():
    activities = []
    for _ in range(NUM_ACTIVITIES):
        u_id = random.choice(USER_IDS)
        act_type = random.choice(ACTIVITY_TYPES)
        act_date = datetime.now() - timedelta(days=random.randint(0, 30))  # Random date in the last 30 days
        act_content = f"{act_type} activity for user {u_id}."
        act_url = f"https://example.com/activities/{u_id}/{act_type.lower()}"
        rd = random.randint(1, 100)
        if rd <= 10:
            act_url = "NULL"  # 10% chance to set rec_date to NULL

        activities.append([u_id, act_type, act_date.strftime('%Y-%m-%d %H:%M:%S'), act_content, act_url])

    return activities


# Écrire les activités dans un fichier CSV
def write_to_csv(activities):
    with open('../output/activities.csv', mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'act_type', 'act_date', 'act_content', 'act_url'])  # Header
        writer.writerows(activities)


if __name__ == "__main__":
    activities = generate_activities()
    write_to_csv(activities)
