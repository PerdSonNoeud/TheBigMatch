import csv


def generate_social_media():
    platforms = [
        ["Facebook", "Social"],
        ["Twitter", "Social"],
        ["Instagram", "Photo"],
        ["LinkedIn", "Professional"],
        ["Snapchat", "Photo"],
        ["TikTok", "Video"],
        ["Pinterest", "Photo"],
        ["Reddit", "Forum"],
        ["YouTube", "Video"],
        ["WhatsApp", "Messaging"],
        ["Telegram", "Messaging"],
        ["Discord", "Gaming"]
    ]

    return platforms


def write_social_media_to_csv(platforms, filename):
    with open(filename, mode='w', newline='', encoding='utf-8') as file:
        writer = csv.writer(file)
        writer.writerow(['sm_name', 'sm_type'])  # Header
        writer.writerows(platforms)


if __name__ == "__main__":
    platforms = generate_social_media()
    write_social_media_to_csv(platforms, '../output/social_media.csv')
