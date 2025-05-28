import csv
import random


def generate_descriptions(num_descriptions):
    descriptions = []
    for i in range(1, num_descriptions + 1):  # ID starts at 1
        weight = round(random.uniform(50, 100), 1)  # Weight in kg
        height = round(random.uniform(150, 200), 1)  # Height in cm
        eyes_color = random.choice(['Blue', 'Green', 'Brown', 'Hazel', 'Gray'])
        hair_color = random.choice(['Black', 'Brown', 'Blonde', 'Red', 'Gray', 'Auburn'])
        hair_type = random.choice(['Straight', 'Wavy', 'Curly'])
        skin_type = random.choice(['Normal', 'Oily', 'Dry', 'Combination'])
        bmi = weight / ((height / 100) ** 2)
        if bmi < 18.5:
            corpulence = "Slim"
        elif bmi < 25:
            corpulence = "Average"
        elif bmi < 30:
            corpulence = "Muscular"
        elif bmi < 35:
            corpulence = "Overweight"
        else:
            corpulence = "Obese"
        hobbies = random.sample(['Reading', 'Traveling', 'Cooking', 'Dancing', 'Gaming',
                                 'Photography', 'Music', 'Sports', 'Hiking', 'Yoga', 'Gaming'],
                                k=random.randint(1, 5))  # Random number of hobbies

        # Convert hobbies to PostgreSQL array format
        hobbies_str = "{" + ",".join(f'"{hobby}"' for hobby in hobbies) + "}"
        rd = random.randint(1, 100)
        if rd <= 10:
            hobbies_str = "NULL"  # 10% chance to set hobbies to NULL

        descriptions.append([
            i,  # Use user ID
            weight, height, eyes_color, hair_color, hair_type,
            skin_type, corpulence, hobbies_str
        ])

    return descriptions


def write_descriptions_to_csv(descriptions, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['u_id', 'weight', 'height', 'eyes_color', 'hair_color', 'hair_type',
                         'skin_type', 'corpulence', 'hobbies'])  # Header
        writer.writerows(descriptions)


if __name__ == "__main__":
    num_descriptions = 1000  # Match number of users
    descriptions = generate_descriptions(num_descriptions)
    write_descriptions_to_csv(descriptions, '../output/descriptions.csv')
