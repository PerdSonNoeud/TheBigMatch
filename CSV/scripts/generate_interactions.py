import csv
import random
from datetime import datetime, timedelta

# Configuration
NUM_INTERACTIONS = 200  # Increased number of interactions to generate
USER_IDS = range(1, 101)  # Assuming user IDs are from 1 to 100
INTERACTION_TYPES = ['like', 'dislike', 'comment']  # Added 'comment' as a new interaction type

# Function to generate random interactions
def generate_interactions():
    interactions = []
    for _ in range(NUM_INTERACTIONS):
        u_id_source = random.choice(USER_IDS)
        u_id_target = random.choice(USER_IDS)
        
        # Ensure source and target are not the same
        while u_id_source == u_id_target:
            u_id_target = random.choice(USER_IDS)
        
        interaction_type = random.choice(INTERACTION_TYPES)
        interaction_date = datetime.now() - timedelta(days=random.randint(0, 30))  # Random date in the last 30 days
        cancelled = random.choice([True, False])
        
        interactions.append([u_id_source, u_id_target, interaction_type, interaction_date.strftime('%Y-%m-%d %H:%M:%S'), cancelled])
    
    return interactions

# Write interactions to CSV
def write_to_csv(interactions):
    with open('../output/interactions.csv', mode='w', newline='') as file:
        writer = csv.writer(file)
        writer.writerow(['source_user_id', 'target_user_id', 'interaction_type', 'interaction_date', 'interaction_cancelled'])  # Header
        writer.writerows(interactions)

if __name__ == "__main__":
    interactions = generate_interactions()
    write_to_csv(interactions)