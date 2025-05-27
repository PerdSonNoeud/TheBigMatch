import csv
import random
from datetime import datetime

# Configuration
NUM_INTERESTS = 1000  # Number of interests to generate
USER_IDS = range(1, 1001)  # Assuming user IDs are from 1 to 100
EVENT_IDS = range(1, 101)  # Assuming event IDs are from 1 to 100


# Function to generate random interests
def generate_interests():
    interests = []
    interest_pairs = set()  # Track unique user-event pairs

    count = 0
    max_attempts = NUM_INTERESTS * 10  # Avoid infinite loop
    attempts = 0

    while count < NUM_INTERESTS and attempts < max_attempts:
        attempts += 1
        u_id = random.choice(list(USER_IDS))
        ev_id = random.choice(list(EVENT_IDS))

        # Check if this combination already exists
        if (u_id, ev_id) not in interest_pairs:
            interest_pairs.add((u_id, ev_id))
            int_date = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

            rd = random.randint(1, 100)
            if rd <= 10:
                int_date = "NULL"  # 10% chance to set int_date to NULL

            interests.append([u_id, ev_id, int_date])
            count += 1

    return interests


# Write interests to CSV
def write_to_csv(interests):
    with open(
        "../output/interests.csv", mode="w", newline="", encoding="utf-8"
    ) as file:
        writer = csv.writer(file)
        writer.writerow(["u_id", "ev_id", "int_date"])  # Header
        writer.writerows(interests)


if __name__ == "__main__":
    interests = generate_interests()
    write_to_csv(interests)
