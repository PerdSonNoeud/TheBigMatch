import csv
import random
from faker import Faker

fake = Faker()

def generate_users(num_users):
    users = []
    for _ in range(num_users):
        username = fake.user_name()
        birthdate = fake.date_of_birth(minimum_age=18, maximum_age=80).isoformat()
        gender = random.choice(['male', 'female', 'non-binary'])
        orientation = random.choice(['heterosexual', 'homosexual', 'bisexual', 'asexual', 'pansexual'])
        city = fake.city()
        country = fake.country()
        email = fake.email()
        
        users.append([username, birthdate, gender, orientation, city, country, email])
    
    return users

def write_users_to_csv(users, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['username', 'birthdate', 'gender', 'orientation', 'city', 'country', 'email'])  # Header
        writer.writerows(users)

if __name__ == "__main__":
    num_users = 200  # Specify the number of users to generate
    users = generate_users(num_users)
    write_users_to_csv(users, '../output/users.csv')  # Output to users.csv