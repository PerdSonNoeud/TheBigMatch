import csv
import random


def generate_random_places(num_places):
    place_names = [
        "Central Park", "Eiffel Tower", "Louvre Museum", "Sydney Opera House",
        "Tokyo Tower", "Colosseum", "Burj Khalifa", "Statue of Liberty",
        "Great Wall of China", "Santorini", "Acropolis of Athens",
        "Machu Picchu", "Grand Canyon", "Niagara Falls", "Stonehenge",
        "Taj Mahal", "Christ the Redeemer", "Big Ben", "Pyramids of Giza",
        "Mount Fuji", "Sagrada Familia", "Golden Gate Bridge", "Times Square"
    ]

    addresses = [
        "59th St to 110th St", "Champ de Mars, 5 Avenue Anatole France",
        "Rue de Rivoli", "Bennelong Point", "4 Chome-2-8 Shibakoen",
        "Piazza del Colosseo, 1", "1 Sheikh Mohammed bin Rashid Blvd",
        "Liberty Island", "Huairou District", "Thira", "Akrotiri",
        "Dionysiou Areopagitou 1", "Calle Sinchi Roca", "3325 W Rim Dr",
        "Niagara Parkway", "Amesbury Down", "Agra Fort", "Parque Nacional da Tijuca",
        "Westminster", "Giza Plateau", "Fuji Five Lakes", "Carrer de Mallorca, 401",
        "Golden Gate Bridge", "Manhattan"
    ]

    cities = [
        "New York", "Paris", "Sydney", "Tokyo", "Rome",
        "Dubai", "Beijing", "Santorini", "Athens", "Lima",
        "Phoenix", "Niagara Falls", "London", "Cairo",
        "Tokyo", "Barcelona", "San Francisco", "New York"
    ]

    countries = [
        "USA", "France", "Australia", "Japan", "Italy",
        "UAE", "China", "Greece", "Peru", "Canada",
        "UK", "Egypt", "Brazil", "Spain", "Mexico",
        "India", "Argentina", "South Africa", "Russia",
        "Germany", "Netherlands", "Sweden", "Norway", "Finland",
        "Denmark", "Belgium", "Switzerland", "Austria",
        "Portugal", "Ireland", "Poland", "Czech Republic"
    ]

    types = [
        "Park", "Landmark", "Museum", "Theater",
        "Historical Site", "Skyscraper", "Monument", "Island",
        "Waterfall", "Canyon", "Bridge", "Square",
        "Temple", "Palace", "Fortress", "Gallery",
    ]

    places = []
    for _ in range(num_places):
        # Randomly select an index for each attribute
        index = random.randint(0, len(place_names) - 1)

        name = place_names[index]
        address = addresses[index]
        city = cities[index]
        country = countries[index]
        place_type = types[index]

        capacity = random.randint(100, 10000)  # Random capacity between 100 and 10,000
        availability = random.choice([True, False])  # Random availability

        places.append(
            [name, address, city, country, place_type, capacity, availability]
        )

    return places


def write_places_to_csv(places, filename):
    with open(filename, mode="w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(
            ["name", "address", "city", "country", "type", "capacity", "disponibility"]
        )  # Header
        writer.writerows(places)


if __name__ == "__main__":
    num_places = 100  # Specify the number of places to generate
    places = generate_random_places(num_places)
    write_places_to_csv(places, "../output/places.csv")  # Output to places.csv

