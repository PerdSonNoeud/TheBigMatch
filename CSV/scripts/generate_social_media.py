import csv
import random
from faker import Faker

fake = Faker()

def generate_social_media_profiles(num_profiles, user_ids):
    social_media_platforms = [
        "Facebook", "Twitter", "Instagram", "LinkedIn", 
        "Snapchat", "TikTok", "Pinterest", "Reddit", 
        "YouTube", "WhatsApp", "Telegram", "Discord"
    ]
    
    profiles = []
    for _ in range(num_profiles):
        user_id = random.choice(user_ids)
        platform = random.choice(social_media_platforms)
        username = fake.user_name()
        
        profiles.append([user_id, platform, username])
    
    return profiles

def write_social_media_to_csv(profiles, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['user_id', 'platform', 'username'])  # Header
        writer.writerows(profiles)

if __name__ == "__main__":
    num_profiles = 100  # Specify the number of social media profiles to generate
    user_ids = range(1, 101)  # Assuming user IDs are from 1 to 100
    profiles = generate_social_media_profiles(num_profiles, user_ids)
    write_social_media_to_csv(profiles, '../output/social_media.csv')  # Output to social_media.csv