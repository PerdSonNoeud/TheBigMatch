import csv
import random
from datetime import datetime

# Configuration
NUM_INTERESTS = 100  # Number of interests to generate
USER_IDS = range(1, 101)  # Assuming user IDs are from 1 to 100
EVENT_IDS = range(1, 101)  # Assuming event IDs are from 1 to 100

# Function to generate random interests
def generate_interests():
    interests = []
    for _ in range(NUM_INTERESTS):
        u_id = random.choice(USER_IDS)
        ev_id = random.choice(EVENT_IDS)
        int_date = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        
        interests.append([u_id, ev_id, int_date])
    
    return interests

# Write interests to CSV
def write_to_csv(interests):
    with open('../output/interests.csv', mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'ev_id', 'int_date'])  # Header
        writer.writerows(interests)

if __name__ == "__main__":
    interests = generate_interests()
    write_to_csv(interests)