import csv
import random
from faker import Faker

fake = Faker()

def generate_descriptions(num_descriptions):
    descriptions = []
    for _ in range(num_descriptions):
        weight = int(round(random.uniform(50, 100), 1) ) # Weight in kg
        height = int(round(random.uniform(150, 200), 1))  # Height in cm
        eyes_color = random.choice(['Blue', 'Green', 'Brown', 'Hazel', 'Gray'])
        hair_color = random.choice(['Black', 'Brown', 'Blonde', 'Red', 'Gray', 'Auburn'])
        hair_type = random.choice(['Straight', 'Wavy', 'Curly'])
        skin_type = random.choice(['Normal', 'Oily', 'Dry', 'Combination'])
        corpulence = random.choice(['Slim', 'Average', 'Muscular', 'Overweight', 'Obese'])
        hobbies = random.sample(['Reading', 'Traveling', 'Cooking', 'Dancing', 'Gaming', 
                                 'Photography', 'Music', 'Sports', 'Hiking', 'Yoga', 'Gaming'],
                                 k=random.randint(1, 5))  # Random number of hobbies

        descriptions.append([
            weight, height, eyes_color, hair_color, hair_type, skin_type, corpulence, hobbies
        ])

    return descriptions

def write_descriptions_to_csv(descriptions, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['weight', 'height', 'eyes_color', 'hair_color', 'hair_type', 
                         'skin_type', 'corpulence', 'hobbies'])  # Header
        for desc in descriptions:
            desc[7] = ', '.join(desc[7])  # Convert hobbies list to a string
            writer.writerow(desc)

if __name__ == "__main__":
    num_descriptions = 100  # Specify the number of descriptions to generate
    descriptions = generate_descriptions(num_descriptions)
    write_descriptions_to_csv(descriptions, '../output/descriptions.csv')  # Output to descriptions.csv