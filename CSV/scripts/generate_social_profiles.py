import csv
import random
from faker import Faker

fake = Faker()

def generate_social_profiles(num_profiles, social_media_list):
    profiles = []
    for _ in range(num_profiles):
        sm_platform = random.choice(social_media_list)
        username = fake.user_name()
        profile_url = f"https://{sm_platform}/{username}"
        
        profiles.append([sm_platform, username, profile_url])
    
    return profiles

def write_social_profiles_to_csv(profiles, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['platform', 'username', 'profile_url'])  # Header
        writer.writerows(profiles)

if __name__ == "__main__":
    num_profiles = 100  # Specify the number of social media profiles to generate
    social_media_list = ['Facebook', 'Twitter', 'Instagram', 'LinkedIn', 'Snapchat', 'TikTok', 'Pinterest', 'Reddit', 'YouTube', 'WhatsApp']
    profiles = generate_social_profiles(num_profiles, social_media_list)
    write_social_profiles_to_csv(profiles, '../output/social_profiles.csv')  # Output to social_profiles.csv