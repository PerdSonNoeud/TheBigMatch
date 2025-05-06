import csv
import random
from datetime import datetime

def generate_participations(num_participations, user_ids, event_ids):
    participations = []
    for _ in range(num_participations):
        u_id = random.choice(user_ids)
        ev_id = random.choice(event_ids)
        part_date = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        
        participations.append([u_id, ev_id, part_date])
    
    return participations

def write_participations_to_csv(participations, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'ev_id', 'part_date'])  # Header
        writer.writerows(participations)

if __name__ == "__main__":
    num_participations = 100  # Specify the number of participations to generate
    user_ids = range(1, 101)  # Assuming user IDs are from 1 to 100
    event_ids = range(1, 101)  # Assuming event IDs are from 1 to 100
    participations = generate_participations(num_participations, user_ids, event_ids)
    write_participations_to_csv(participations, '../output/participations.csv')  # Output to participations.csv