import csv
import random
from faker import Faker

fake = Faker()

def generate_social_profiles(num_profiles):
    profiles = []
    
    # Generate 100 profiles
    for _ in range(num_profiles):
        u_id = random.randint(1, 100)  # User ID between 1 and 100
        sm_id = random.randint(1, 12)  # Social media ID between 1 and 12
        username = fake.user_name()
        profile_url = f"https://socialmedia.example.com/{username}"
        
        profiles.append([u_id, sm_id, username, profile_url])
    
    return profiles

def write_social_profiles_to_csv(profiles, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'sm_id', 'sp_username', 'sp_url'])  # Header
        writer.writerows(profiles)

if __name__ == "__main__":
    num_profiles = 100
    profiles = generate_social_profiles(num_profiles)
    write_social_profiles_to_csv(profiles, '../output/social_profiles.csv')