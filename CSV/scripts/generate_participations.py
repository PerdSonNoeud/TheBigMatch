import csv
import random
from datetime import datetime


def generate_participations(num_participations, user_ids, event_ids):
    participations = []
    # Keep track of participations to avoid duplicates
    participation_pairs = set()

    count = 0
    # Avoid infinite loop if we can't generate enough unique pairs
    max_attempts = num_participations * 10
    attempts = 0

    while count < num_participations and attempts < max_attempts:
        attempts += 1
        u_id = random.choice(user_ids)
        ev_id = random.choice(event_ids)

        # Check if this combination already exists
        if (u_id, ev_id) not in participation_pairs:
            participation_pairs.add((u_id, ev_id))
            part_date = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

            rd = random.randint(1, 100)
            if rd <= 10:
                part_date = "NULL"  # 10% chance to set int_date to NULL

            participations.append([u_id, ev_id, part_date])
            count += 1

    return participations


def write_participations_to_csv(participations, filename):
    with open(filename, mode="w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(["u_id", "ev_id", "part_date"])  # Header
        writer.writerows(participations)


if __name__ == "__main__":
    num_participations = 1000  # Specify the number of participations to generate
    user_ids = list(range(1, 1001))  # Assuming user IDs are from 1 to 100
    event_ids = list(range(1, 101))  # Assuming event IDs are from 1 to 100
    participations = generate_participations(num_participations, user_ids, event_ids)
    write_participations_to_csv(participations, "../output/participations.csv")
