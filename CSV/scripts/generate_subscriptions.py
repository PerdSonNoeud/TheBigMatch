import csv
import random
from datetime import datetime, timedelta

# Configuration
NUM_SUBSCRIPTIONS = 100  # Number of subscriptions to generate
USER_IDS = range(1, 101)  # Assuming user IDs are from 1 to 100
SUBSCRIPTION_TYPES = ['Basic', 'Premium', 'VIP']
ADVANTAGES = [
    "Access to exclusive content",
    "Priority support",
    "Discounts on events",
    "Early access to new features",
    "Monthly newsletters",
    "Free merchandise",
    "Access to community events",
    "Personalized recommendations"
]

# Function to generate random subscriptions
def generate_subscriptions():
    subscriptions = []
    for _ in range(NUM_SUBSCRIPTIONS):
        u_id = random.choice(USER_IDS)
        sub_type = random.choice(SUBSCRIPTION_TYPES)
        sub_start = datetime.now() - timedelta(days=random.randint(0, 30))  # Random start date in the last 30 days
        sub_end = sub_start + timedelta(days=random.randint(30, 365))  # Random end date between 30 and 365 days later
        sub_price = round(random.uniform(5, 100), 2)  # Random price between 5 and 100
        sub_advantages = random.sample(ADVANTAGES, k=random.randint(1, 4))  # Randomly select 1 to 4 advantages
        
        subscriptions.append([u_id, sub_type, sub_start.strftime('%Y-%m-%d %H:%M:%S'), 
                              sub_end.strftime('%Y-%m-%d %H:%M:%S'), sub_price, sub_advantages])
    
    return subscriptions

# Write subscriptions to CSV
def write_to_csv(subscriptions):
    with open('../output/subscriptions.csv', mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'sub_type', 'sub_start', 'sub_end', 'sub_price', 'sub_advantages'])  # Header
        for sub in subscriptions:
            writer.writerow([sub[0], sub[1], sub[2], sub[3], sub[4], ', '.join(sub[5])])  # Join advantages into a single string

if __name__ == "__main__":
    subscriptions = generate_subscriptions()
    write_to_csv(subscriptions)