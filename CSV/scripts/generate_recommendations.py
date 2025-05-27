import csv
import random
from datetime import datetime

# Configuration
NUM_RECOMMENDATIONS = 1000  # Number of recommendations to generate
USER_IDS = range(1, 1001)  # Assuming user IDs are from 1 to 100
EVENT_IDS = range(1, 101)  # Assuming event IDs are from 1 to 100
RECOMMENDATION_TYPES = ['user', 'event']


# Function to generate random recommendations
# TODO : No randomness
def generate_recommendations():
    recommendations = []
    for _ in range(NUM_RECOMMENDATIONS):
        u_id = random.choice(USER_IDS)
        rec_target_type = random.choice(RECOMMENDATION_TYPES)
        rec_target_id = random.choice(USER_IDS if rec_target_type == 'user' else EVENT_IDS)
        rec_type = random.choice(['like', 'dislike', 'interested'])
        rec_score = round(random.uniform(0, 10), 2)
        rec_date = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
        rec_reason = random.choice([
            "Based on your interests",
            "Recommended by friends",
            "Trending now",
            "Highly rated"
        ])

        rd = random.randint(1, 100)
        if rd <= 10:
            rec_date = "NULL"  # 10% chance to set rec_date to NULL

        recommendations.append([u_id, rec_target_type, rec_target_id, rec_type, rec_score, rec_date, rec_reason])

    return recommendations


# Write recommendations to CSV
def write_to_csv(recommendations):
    with open('../output/recommendations.csv', mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'rec_target_type', 'rec_target_id', 'rec_type', 'rec_score', 'rec_date', 'rec_reason'])  # Header
        writer.writerows(recommendations)


if __name__ == "__main__":
    recommendations = generate_recommendations()
    write_to_csv(recommendations)
