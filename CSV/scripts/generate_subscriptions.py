import csv
import random
from datetime import datetime, timedelta

# Configuration
NUM_SUBSCRIPTIONS = 50  # Number of subscriptions to generate
USER_IDS = range(1, 101)  # User IDs from 1 to 100
SUBSCRIPTION_TYPES = ['Basic', 'Premium', 'VIP']
ADVANTAGES = [
    "Access to exclusive content",
    "Priority support",
    "Discounts on events",
    "Early access to features",
    "Monthly newsletters",
    "Free merchandise",
    "Community events",
    "Personalized recommendations"
]

def generate_subscriptions():
    subscriptions = []
    for _ in range(NUM_SUBSCRIPTIONS):
        u_id = random.choice(USER_IDS)
        sub_type = random.choice(SUBSCRIPTION_TYPES)
        sub_start = datetime.now() - timedelta(days=random.randint(0, 30))
        sub_end = sub_start + timedelta(days=random.randint(30, 365))
        sub_price = round(random.uniform(5, 100), 2)
        
        # Format advantages as a PostgreSQL array
        selected_advantages = random.sample(ADVANTAGES, k=random.randint(1, 4))
        advantages_array = "{" + ",".join(f'"{adv}"' for adv in selected_advantages) + "}"
        
        subscriptions.append([
            u_id, sub_type, 
            sub_start.strftime('%Y-%m-%d %H:%M:%S'), 
            sub_end.strftime('%Y-%m-%d %H:%M:%S'), 
            sub_price, 
            advantages_array
        ])
    
    return subscriptions

def write_to_csv(subscriptions):
    with open('../output/subscriptions.csv', mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'sub_type', 'sub_start', 'sub_end', 'sub_price', 'sub_advantages'])
        writer.writerows(subscriptions)

if __name__ == "__main__":
    subscriptions = generate_subscriptions()
    write_to_csv(subscriptions)