import csv
import random


def generate_tags(num_tags):
    tags = [
        {"tag_name": "Adventure", "category": "Activity", "subcategory": "Outdoor"},
        {"tag_name": "Romance", "category": "Theme", "subcategory": "Love"},
        {"tag_name": "Music", "category": "Theme", "subcategory": "Entertainment"},
        {"tag_name": "Food", "category": "Interest", "subcategory": "Gastronomy"},
        {"tag_name": "Sports", "category": "Activity", "subcategory": "Physical"},
        {"tag_name": "Technology", "category": "Interest", "subcategory": "Innovation"},
        {"tag_name": "Art", "category": "Interest", "subcategory": "Culture"},
        {"tag_name": "Travel", "category": "Activity", "subcategory": "Exploration"},
        {"tag_name": "Fitness", "category": "Interest", "subcategory": "Health"},
        {"tag_name": "Networking", "category": "Activity", "subcategory": "Social"},
        {"tag_name": "Education", "category": "Interest", "subcategory": "Learning"},
        {"tag_name": "Photography", "category": "Hobby", "subcategory": "Art"},
        {"tag_name": "Gaming", "category": "Interest", "subcategory": "Entertainment"},
        {"tag_name": "Wellness", "category": "Interest", "subcategory": "Health"},
        {"tag_name": "Nature", "category": "Theme", "subcategory": "Environment"},
        {"tag_name": "Fashion", "category": "Interest", "subcategory": "Style"},
        {"tag_name": "History", "category": "Interest", "subcategory": "Culture"},
        {"tag_name": "Finance", "category": "Interest", "subcategory": "Economics"},
        {"tag_name": "Lifestyle", "category": "Theme", "subcategory": "Living"},
        {"tag_name": "Community", "category": "Activity", "subcategory": "Social"},
    ]

    # Use all tags rather than sampling
    return tags[:num_tags]


def write_tags_to_csv(tags, filename):
    with open(filename, mode="w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(
            ["tag_name", "tag_category", "tag_subcategory"]
        )  # Match database column names
        for tag in tags:
            rd = random.randint(1, 100)
            if rd <= 20:  # 20% chance to set subcategory to NULL
                writer.writerow([tag["tag_name"], tag["category"], "NULL"])
            else:
                writer.writerow([tag["tag_name"], tag["category"], tag["subcategory"]])


if __name__ == "__main__":
    num_tags = 20  # Increase to 20 tags to match references in other tables
    tags = generate_tags(num_tags)
    write_tags_to_csv(tags, "../output/tags.csv")
