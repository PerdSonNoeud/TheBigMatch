import csv
import random


def generate_random_places():
    place_infos = [
        ("Central Park", "59th St to 110th St", "New York", "USA", "Park", 100000),
        ("Eiffel Tower", "Champ de Mars, 5 Avenue Anatole France", "Paris", "France", "Landmark", 5000),
        ("Louvre Museum", "Rue de Rivoli", "Paris", "France", "Museum", 15000),
        ("Sydney Opera House", "Bennelong Point", "Sydney", "Australia", "Theater", 5700),
        ("Tokyo Tower", "4 Chome-2-8 Shibakoen", "Tokyo", "Japan", "Skyscraper", 4000),
        ("Colosseum", "Piazza del Colosseo", "Rome", "Italy", "Historical Site", 50000),
        ("Burj Khalifa", "1 Sheikh Mohammed bin Rashid Blvd", "Dubai", "UAE", "Skyscraper", 35000),
        ("Statue of Liberty", "Liberty Island", "New York", "USA", "Monument", 10000),
        ("Great Wall of China", "Huairou District", "Beijing", "China", "Historical Site", 500000),
        ("Santorini", "Thira", "Santorini", "Greece", "Island", 15000),
        ("Acropolis of Athens", "Acropolis Hill", "Athens", "Greece", "Historical Site", 20000),
        ("Machu Picchu", "Aguas Calientes", "Cusco Region", "Peru", "Historical Site", 2500),
        ("Grand Canyon", "Grand Canyon Village", "Arizona", "USA", "Canyon", 100000),
        ("Niagara Falls", "6650 Niagara Pkwy", "Niagara Falls", "Canada", "Waterfall", 50000),
        ("Stonehenge", "Amesbury", "Wiltshire", "UK", "Monument", 1000),
        ("Taj Mahal", "Dharmapuri, Forest Colony", "Agra", "India", "Palace", 25000),
        ("Christ the Redeemer", "Parque Nacional da Tijuca", "Rio de Janeiro", "Brazil", "Monument", 15000),
        ("Big Ben", "Westminster", "London", "UK", "Landmark", 3000),
        ("Pyramids of Giza", "Al Haram", "Giza", "Egypt", "Historical Site", 20000),
        ("Mount Fuji", "Fujinomiya", "Shizuoka", "Japan", "Landmark", 10000),
        ("Sagrada Familia", "Carrer de Mallorca, 401", "Barcelona", "Spain", "Temple", 9000),
        ("Golden Gate Bridge", "Golden Gate Bridge", "San Francisco", "USA", "Bridge", 100000),
        ("Times Square", "Manhattan", "New York", "USA", "Square", 250000)
    ]

    places = []
    for i in range(len(place_infos)):
        name, address, city, country, place_type, capacity = place_infos[i]
        availability = random.choice([True, False])  # Random availability

        rd = random.randint(1, 100)
        if rd <= 10:
            place_type = "NULL"  # 10% chance to set place_type to NULL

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
    places = generate_random_places()
    write_places_to_csv(places, "../output/places.csv")  # Output to places.csv
