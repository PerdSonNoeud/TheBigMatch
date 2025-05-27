import csv
import random
from faker import Faker

fake = Faker()


def generate_users(num_users):
    users = []
    # Map long orientation names to shorter ones that fit the 10-char limit
    orientation_map = {
        'heterosexual': 'straight',
        'homosexual': 'gay',
        'bisexual': 'bi',
        'asexual': 'ace',
        'pansexual': 'pan'
    }

    cities = [
        "New York", "Paris", "Sydney", "Tokyo", "Rome",
        "Dubai", "Beijing", "Santorini", "Athens", "Cusco Region",
        "Arizona", "Niagara Falls", "Wiltshire", "Agra", "Rio de Janeiro",
        "London", "Giza", "Shizuoka", "Barcelona", "San Francisco"
    ]

    for i in range(1, num_users + 1):  # Ensure IDs start from 1
        username = fake.user_name() + f"{i}"
        birthdate = fake.date_of_birth(minimum_age=18, maximum_age=80).isoformat()
        gender = random.choice(['male', 'female', 'non-binary'])
        # Use shorter orientation values
        long_orientation = random.choice(['heterosexual', 'homosexual', 'bisexual', 'asexual', 'pansexual'])
        orientation = orientation_map[long_orientation]
        city = random.choice(cities)
        country = fake.country()
        email = username + '@example.com'

        users.append([username, birthdate, gender, orientation, city, country, email])

    return users


def write_users_to_csv(users, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['username', 'birthdate', 'gender', 'orientation', 'city', 'country', 'email'])
        writer.writerows(users)


if __name__ == "__main__":
    num_users = 1000  # Reduced to match other scripts' assumptions
    users = generate_users(num_users)
    write_users_to_csv(users, '../output/users.csv')
